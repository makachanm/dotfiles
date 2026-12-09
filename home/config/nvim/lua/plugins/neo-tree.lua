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
