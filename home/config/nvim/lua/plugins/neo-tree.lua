local function copy_selector(state)
  local node = state.tree:get_node()
  if not node then
    return
  end
  local filepath = node:get_id()
  local filename = node.name
  local modify = vim.fn.fnamemodify
  local vals = {
    ["BASENAME"] = modify(filename, ":r"),
    ["EXTENSION"] = modify(filename, ":e"),
    ["FILENAME"] = filename,
    ["PATH (CWD)"] = modify(filepath, ":."),
    ["PATH (HOME)"] = modify(filepath, ":~"),
    ["PATH"] = filepath,
    ["URI"] = vim.uri_from_fname(filepath),
  }
  local options = vim.tbl_filter(function(k) return vals[k] ~= "" end, vim.tbl_keys(vals))
  if vim.tbl_isempty(options) then
    return
  end
  table.sort(options)
  vim.ui.select(options, {
    prompt = "Copy to clipboard:",
    format_item = function(item) return ("%s: %s"):format(item, vals[item]) end,
  }, function(choice)
    if choice and vals[choice] then
      vim.fn.setreg("+", vals[choice])
      vim.notify("Copied: " .. vals[choice])
    end
  end)
end

local function parent_or_close(state)
  local node = state.tree:get_node()
  if not node then
    return
  end
  if node:has_children() and node:is_expanded() then
    state.commands.toggle_node(state)
  else
    require("neo-tree.ui.renderer").focus_node(state, node:get_parent_id())
  end
end

local function child_or_open(state)
  local node = state.tree:get_node()
  if not node then
    return
  end
  if node:has_children() then
    if not node:is_expanded() then
      state.commands.toggle_node(state)
    elseif node.type == "file" then
      state.commands.open(state)
    else
      require("neo-tree.ui.renderer").focus_node(state, node:get_child_ids()[1])
    end
  else
    state.commands.open(state)
  end
end

local last_open_source

local function get_git_hunks(path)
  local dir = vim.fs.dirname(path)
  local has_head = vim.system({ "git", "-C", dir, "rev-parse", "--verify", "HEAD" }, { text = true }):wait()
  local cmd = has_head.code == 0
    and { "git", "-C", dir, "diff", "-U0", "--no-color", "HEAD", "--", path }
    or { "git", "-C", dir, "diff", "-U0", "--no-color", "--", path }
  local res = vim.system(cmd, { text = true }):wait()
  if res.code ~= 0 or not res.stdout then
    return {}
  end
  local hunks = {}
  for line in res.stdout:gmatch("[^\r\n]+") do
    local s, c = line:match("^@@ %-%d+,?%d* %+(%d+),?(%d*) @@")
    if s then
      local start_line = math.max(1, tonumber(s))
      local count = tonumber(c) or 1
      local end_line = math.max(start_line, start_line + math.max(1, count) - 1)
      hunks[#hunks + 1] = { start_line, end_line }
    end
  end
  return hunks
end

local function enable_unified_diff(win, buf)
  local ok_unified, unified = pcall(require, "gitsigns.unified")
  local ok_cache, gs_cache = pcall(require, "gitsigns.cache")

  local function show()
    if not (vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf) then
      return
    end
    if not (ok_cache and gs_cache.cache[buf]) then
      return
    end
    if ok_unified and unified.get_view(win) then
      return
    end
    vim.api.nvim_win_call(win, function()
      pcall(require("gitsigns").diffthis, "HEAD", { unified = true })
    end)
  end

  if ok_cache and gs_cache.cache[buf] then
    show()
    return
  end

  vim.api.nvim_create_autocmd("User", {
    pattern = "GitSignsUpdate",
    callback = function(ev)
      if not vim.api.nvim_buf_is_valid(buf) then
        return true
      end
      if ev.data and ev.data.buffer == buf and ok_cache and gs_cache.cache[buf] then
        vim.schedule(show)
        return true
      end
    end,
  })
end

local function apply_diff_folds(win, buf, path)
  if not (vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf) then
    return
  end
  local hunks = get_git_hunks(path)
  if #hunks == 0 then
    vim.b[buf].diff_folded = nil
    return
  end
  local total = vim.api.nvim_buf_line_count(buf)
  local ctx = 4
  local keep = {}
  for _, h in ipairs(hunks) do
    local ks = math.max(1, h[1] - ctx)
    local ke = math.min(total, h[2] + ctx)
    if #keep > 0 and ks <= keep[#keep][2] + 1 then
      keep[#keep][2] = math.max(keep[#keep][2], ke)
    else
      keep[#keep + 1] = { ks, ke }
    end
  end

  local folds = {}
  local pos = 1
  for _, iv in ipairs(keep) do
    if iv[1] - pos >= 3 then
      folds[#folds + 1] = { pos, iv[1] - 1 }
    end
    pos = iv[2] + 1
  end
  if total - pos + 1 >= 3 then
    folds[#folds + 1] = { pos, total }
  end

  vim.api.nvim_win_call(win, function()
    vim.wo[win].foldmethod = "manual"
    vim.wo[win].foldenable = true
    vim.cmd("silent! normal! zE")
    for _, r in ipairs(folds) do
      vim.cmd(("%d,%dfold"):format(r[1], r[2]))
    end
    vim.b[buf].diff_folded = true
    vim.api.nvim_win_set_cursor(win, { math.min(total, hunks[1][1]), 0 })
    vim.cmd("normal! zvzz")
  end)
  enable_unified_diff(win, buf)
end

return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
  lazy = false,
  opts = {
    close_if_last_window = true,
    popup_border_style = "rounded",
    sources = { "filesystem", "buffers", "git_status" },
    source_selector = {
      winbar = true,
      content_layout = "center",
      sources = {
        { source = "filesystem", display_name = "File" },
        { source = "buffers", display_name = "Bufs" },
        { source = "git_status", display_name = "Git" },
      },
    },
    default_component_configs = {
      indent = {
        padding = 0,
        expander_collapsed = "+",
        expander_expanded = "-",
      },
      icon = {
        folder_closed = "[D]",
        folder_open = "[O]",
        folder_empty = "[E]",
        folder_empty_open = "[E]",
        default = " ",
      },
      modified = { symbol = "*" },
      git_status = {
        symbols = {
          added = "[+]",
          modified = "[/]",
          deleted = "[-]",
          renamed = "[R]",
          untracked = "[?]",
          ignored = "[I]",
          unstaged = "[U]",
          staged = "[S]",
          conflict = "[!]",
        },
      },
    },
    commands = {
      system_open = function(state)
        local node = state.tree:get_node()
        if node then
          vim.ui.open(node:get_id())
        end
      end,
      parent_or_close = parent_or_close,
      child_or_open = child_or_open,
      copy_selector = copy_selector,
    },
    window = {
      width = 30,
      mappings = {
        ["<Space>"] = false,
        ["<S-CR>"] = "system_open",
        ["[b"] = "prev_source",
        ["]b"] = "next_source",
        O = "system_open",
        Y = "copy_selector",
        h = "parent_or_close",
        l = "child_or_open",
      },
      fuzzy_finder_mappings = {
        ["<C-j>"] = "move_cursor_down",
        ["<C-k>"] = "move_cursor_up",
      },
    },
    filesystem = {
      follow_current_file = { enabled = true },
      use_libuv_file_watcher = true,
      hijack_netrw_behavior = "open_default",
      filtered_items = { visible = true },
    },
    event_handlers = {
      {
        event = "neo_tree_buffer_enter",
        handler = function()
          vim.opt_local.signcolumn = "auto"
          vim.opt_local.foldcolumn = "0"
        end,
      },
      {
        event = "file_open_requested",
        handler = function(args)
          last_open_source = args and args.state and args.state.name or nil
        end,
      },
      {
        event = "file_opened",
        handler = function(path)
          local source = last_open_source
          last_open_source = nil
          local win = vim.api.nvim_get_current_win()
          local buf = vim.api.nvim_get_current_buf()
          vim.schedule(function()
            if not (vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf) then
              return
            end
            if source == "git_status" then
              apply_diff_folds(win, buf, path)
            elseif vim.b[buf].diff_folded then
              vim.b[buf].diff_folded = nil
              pcall(function() require("gitsigns.unified").close(win) end)
              vim.api.nvim_win_call(win, function()
                vim.cmd("silent! normal! zE")
                vim.wo[win].foldenable = false
              end)
            end
          end)
        end,
      },
    },
  },
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        vim.schedule(function()
          if vim.fn.isdirectory(vim.api.nvim_buf_get_name(0)) == 0 then
            vim.cmd("Neotree show")
          end
        end)
      end,
    })
  end,
}
