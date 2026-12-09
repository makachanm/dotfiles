local function apply_highlights()
  local hl = vim.api.nvim_set_hl
  hl(0, "SnacksDashboardHeader", { fg = "#e6e6e6", bold = true })
  hl(0, "SnacksDashboardKey", { fg = "#89b4fa", bold = true })
  hl(0, "SnacksDashboardDesc", { fg = "#b0b0b0" })
  hl(0, "SnacksDashboardIcon", { fg = "#787878" })
  hl(0, "SnacksDashboardFooter", { fg = "#787878" })
  hl(0, "SnacksDashboardSpecial", { fg = "#e6e6e6" })
  hl(0, "SnacksDashboardDir", { fg = "#787878" })
  hl(0, "SnacksDashboardFile", { fg = "#e6e6e6" })
  hl(0, "SnacksDashboardTitle", { fg = "#b0b0b0", bold = true })
end

local v = vim.version()

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    dashboard = {
      enabled = true,
      width = 46,
      preset = {
        header = table.concat({
          "VIM - Vi IMproved",
          "",
          ("version %d.%d.%d"):format(v.major, v.minor, v.patch),
        }, "\n"),
        keys = {},
      },
      formats = {
        icon = function(item)
          if item.icon == "file" then
            return { "- ", hl = "icon" }
          elseif item.icon == "directory" then
            return { "+ ", hl = "icon" }
          end
          return { item.icon or "", width = 2, hl = "icon" }
        end,
      },
      sections = {
        { section = "header", padding = 2 },
        {
          icon = "* ",
          title = "Recent Files",
          indent = 2,
          padding = 1,
          function()
            local items = Snacks.dashboard.sections.recent_files({ limit = 8, indent = 2 })()
            if #items == 0 then
              return { { icon = "- ", desc = "(none)" } }
            end
            return items
          end,
        },
      },
    },
    lazygit = {
      enabled = true,
      config = {
        os = { editPreset = "nvim-remote" },
        gui = { nerdFontsVersion = "" },
      },
    },
    picker = {
      enabled = true,
      prompt = "> ",
      icons = {
        files = { enabled = false, dir = "[D] ", dir_open = "[O] ", file = " " },
        ui = { selected = "* ", unselected = "  " },
        git = {
          commit = "* ",
          staged = "S",
          added = "+",
          deleted = "-",
          ignored = "I",
          modified = "~",
          renamed = "R",
          unmerged = "!",
          untracked = "?",
        },
      },
    },
  },
  config = function(_, opts)
    require("snacks").setup(opts)
    apply_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = apply_highlights })
    vim.api.nvim_create_user_command("LazyGit", function()
      require("snacks").lazygit()
    end, {})
    vim.api.nvim_create_user_command("Gd", function()
      Snacks.picker.git_diff({ focus = "list" })
    end, {})
    vim.api.nvim_create_user_command("Bd", function(opts)
      if vim.bo.filetype == "snacks_dashboard" and opts.args == "" then
        return
      end
      local target = opts.args ~= "" and (tonumber(opts.args) or vim.fn.bufnr(opts.args)) or 0
      Snacks.bufdelete({ buf = target, force = opts.bang })
    end, { bang = true, nargs = "?" })

    local leaving = false
    vim.api.nvim_create_autocmd("VimLeavePre", {
      callback = function() leaving = true end,
    })

    local function has_open_buffer()
      for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted and vim.bo[b].buftype == "" then
          if vim.api.nvim_buf_get_name(b) ~= "" or vim.bo[b].modified then
            return true
          end
        end
      end
      return false
    end

    local function open_dashboard_in_empty_win()
      if leaving or #vim.api.nvim_list_uis() == 0 or vim.v.dying > 0 then
        return
      end
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_config(win).relative == "" then
          local b = vim.api.nvim_win_get_buf(win)
          if vim.bo[b].filetype == "snacks_dashboard" then
            return
          end
        end
      end
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_config(win).relative == "" then
          local b = vim.api.nvim_win_get_buf(win)
          if vim.bo[b].filetype ~= "neo-tree"
            and vim.api.nvim_buf_get_name(b) == ""
            and vim.bo[b].buftype == ""
            and not vim.bo[b].modified
          then
            Snacks.dashboard({ buf = b, win = win })
            vim.api.nvim_set_current_win(win)
            return
          end
        end
      end
    end

    -- When started with a directory arg (e.g. `nvim .`), neo-tree opens the sidebar
    -- and leaves an unnamed editor window on the right; populate it with the dashboard.
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        if vim.fn.argc(-1) == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
          vim.defer_fn(open_dashboard_in_empty_win, 80)
        end
      end,
    })

    -- Return to the dashboard when all open buffer tabs are closed.
    vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
      callback = function(ev)
        if leaving or not (vim.bo[ev.buf].buflisted and vim.bo[ev.buf].buftype == "") then
          return
        end
        vim.schedule(function()
          if not leaving and not has_open_buffer() then
            open_dashboard_in_empty_win()
          end
        end)
      end,
    })
  end,
}
