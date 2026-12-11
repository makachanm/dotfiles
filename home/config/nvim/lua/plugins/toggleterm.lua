return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm", "TermExec", "TermBottom", "Herdr" },
  opts = {
    shade_terminals = false,
    direction = "horizontal",
    size = 15,
    start_in_insert = true,
    persist_mode = false,
  },
  config = function(_, opts)
    require("toggleterm").setup(opts)

    local ui = require("toggleterm.ui")
    local terms = require("toggleterm.terminal")
    local orig_open_split = ui.open_split
    ui.open_split = function(size, term)
      local orig_find = ui.find_open_windows
      ui.find_open_windows = function(comparator)
        local _, wins = orig_find(comparator)
        local same_dir = {}
        local cur_tab = vim.api.nvim_get_current_tabpage()
        for _, w in ipairs(wins) do
          local t = terms.get(w.term_id, true)
          if t and t.direction == term.direction and vim.api.nvim_win_get_tabpage(w.window) == cur_tab then
            table.insert(same_dir, w)
          end
        end
        return #same_dir > 0, same_dir
      end
      local ok, err = pcall(orig_open_split, size, term)
      ui.find_open_windows = orig_find
      if not ok then
        error(err)
      end
    end

    vim.api.nvim_create_autocmd("TermOpen", {
      pattern = "term://*#toggleterm#*",
      callback = function(ev)
        vim.keymap.set("n", "<LeftRelease>", function()
          if vim.bo.filetype == "toggleterm" and vim.api.nvim_get_mode().mode == "nt" then
            vim.cmd("startinsert")
          end
        end, { buffer = ev.buf, silent = true })
      end,
    })

    vim.api.nvim_create_user_command("TermBottom", function()
      require("toggleterm").toggle(2, 15, nil, "horizontal")
    end, {})

    local Terminal = require("toggleterm.terminal").Terminal
    local herdr_bin = vim.fn.exepath("herdr")
    if herdr_bin == "" then
      herdr_bin = vim.fn.expand("~/.local/bin/herdr")
    end
    local herdr = Terminal:new({
      cmd = herdr_bin,
      direction = "vertical",
      hidden = true,
      close_on_exit = true,
    })
    vim.api.nvim_create_user_command("Herdr", function()
      herdr:toggle(math.max(60, math.floor(vim.o.columns * 0.4)), "vertical")
    end, {})
  end,
}
