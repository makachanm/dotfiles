local o = vim.opt

o.fileencodings = { "ucs-bom", "utf-8", "cp949", "latin1" }
o.swapfile = false
o.mouse = "a"

o.expandtab = true
o.shiftwidth = 4
o.softtabstop = -1
o.autoindent = true

o.number = true
o.cursorline = true
o.cursorlineopt = "number"
o.laststatus = 2
o.showmode = false
o.wrap = true
o.linebreak = true
o.breakindent = true
o.showbreak = "↪ "
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.belloff = "all"
o.shortmess:append("I")
o.ttimeoutlen = 20
o.signcolumn = "yes"

o.termguicolors = true
o.background = "dark"

local function highlights()
  local hl = function(name, val) vim.api.nvim_set_hl(0, name, val) end
  hl("Normal", { bg = "NONE" })
  hl("LineNr", { fg = "#555555" })
  hl("CursorLineNr", { fg = "#ffffff", bold = true })
  hl("SpecialKey", { fg = "#444444" })
  hl("NonText", { fg = "#444444" })
  hl("Whitespace", { fg = "#444444" })
  hl("StatusLine", { fg = "#e6e6e6", bg = "#242424" })
  hl("StatusLineNC", { fg = "#787878", bg = "#101010" })
  hl("WinSeparator", { fg = "#3c3c3c", bg = "NONE" })
  hl("Visual", { bg = "#444444" })
  hl("Search", { fg = "#000000", bg = "#90b0d0" })
  hl("SignColumn", { bg = "NONE" })
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = highlights })
vim.cmd.colorscheme("default")

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args) pcall(vim.treesitter.start, args.buf) end,
})

local modes = {
  n = "NORMAL", i = "INSERT", R = "REPLACE", v = "VISUAL",
  V = "V-LINE", ["\22"] = "V-BLOCK", c = "COMMAND", t = "TERMINAL",
}
function _G.status_mode()
  local m = vim.api.nvim_get_mode().mode
  return modes[m] or m
end
o.statusline = " %{v:lua.status_mode()} | %{expand('%:~:.')}%( %m%r%)%=%l:%c %p%% "

vim.keymap.set("x", "<LeftRelease>", '"+ygv', { silent = true })

local function save_as()
  local dir = vim.fn.getcwd() .. "/"
  local name
  if vim.fn.executable("zenity") == 1 and vim.env.WAYLAND_DISPLAY then
    name = vim.trim(vim.fn.system("zenity --file-selection --save --title='Save As' --filename=" .. vim.fn.shellescape(dir) .. " 2>/dev/null"))
    vim.cmd("redraw!")
  else
    name = vim.fn.input("Save as: ", dir, "file")
  end
  if name == "" or vim.fn.isdirectory(name) == 1 then
    return
  end
  vim.fn.mkdir(vim.fn.fnamemodify(name, ":h"), "p")
  vim.cmd("saveas! " .. vim.fn.fnameescape(name))
end

local function save()
  if vim.fn.bufname("%") == "" then
    save_as()
  else
    vim.cmd("update")
  end
end

vim.api.nvim_create_user_command("SaveAs", save_as, {})
vim.keymap.set("n", "<C-s>", save, { silent = true })
vim.keymap.set("i", "<C-s>", function() vim.cmd("stopinsert") save() end, { silent = true })
vim.cmd([[cnoreabbrev <expr> w getcmdtype() ==# ':' && getcmdline() ==# 'w' && empty(bufname('%')) ? 'SaveAs' : 'w']])

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", "https://github.com/folke/lazy.nvim.git", lazypath })
end
o.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = function(buf)
        local gs = require("gitsigns")
        local map = function(lhs, rhs) vim.keymap.set("n", lhs, rhs, { buffer = buf }) end
        map("]c", function() gs.nav_hunk("next") end)
        map("[c", function() gs.nav_hunk("prev") end)
        map("<leader>hp", gs.preview_hunk)
        map("<leader>hs", gs.stage_hunk)
        map("<leader>hr", gs.reset_hunk)
        map("<leader>hb", gs.blame_line)
      end,
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "bash", "c", "cpp", "css", "go", "html", "javascript", "json", "lua",
        "markdown", "markdown_inline", "nix", "python", "rust", "toml",
        "typescript", "typst", "vim", "vimdoc", "yaml",
      })
    end,
  },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    opts = {
      use_icons = false,
      icons = { folder_closed = "+", folder_open = "-" },
      signs = { fold_closed = ">", fold_open = "v", done = "x" },
      hooks = {
        diff_buf_win_enter = function(_, winid)
          vim.wo[winid].wrap = false
          vim.wo[winid].scrollbind = true
          vim.wo[winid].cursorbind = true
        end,
      },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
    lazy = false,
    keys = { { "<C-b>", "<cmd>Neotree toggle<cr>" } },
    opts = {
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        filtered_items = { visible = true },
      },
      default_component_configs = {
        icon = { folder_closed = "+", folder_open = "-", folder_empty = " ", default = " " },
        git_status = {
          symbols = {
            added = "A", modified = "M", deleted = "D", renamed = "R",
            untracked = "?", ignored = "!", unstaged = "", staged = "S", conflict = "C",
          },
        },
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function() vim.cmd("Neotree show") end,
      })
    end,
  },
}, {
  lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
  install = { colorscheme = { "default" } },
  rocks = { enabled = false },
  ui = { icons = { cmd = "", config = "", event = "", ft = "", init = "", keys = "", plugin = "", runtime = "", require = "", source = "", start = "", task = "", lazy = "" } },
})
