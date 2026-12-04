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
  hl("DiffAdd", { bg = "#1c2a20" })
  hl("DiffDelete", { fg = "#4a2c2c", bg = "#261c1c" })
  hl("DiffChange", { bg = "#1e232b" })
  hl("DiffText", { bg = "#2c3645" })
  hl("DiffviewDiffAddAsDelete", { bg = "#261c1c" })
  hl("DiffviewDiffDelete", { fg = "#3a3a3a", bg = "NONE" })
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

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", "https://github.com/folke/lazy.nvim.git", lazypath })
end
o.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
  install = { colorscheme = { "default" } },
  rocks = { enabled = false },
  ui = { icons = { cmd = "", config = "", event = "", ft = "", init = "", keys = "", plugin = "", runtime = "", require = "", source = "", start = "", task = "", lazy = "" } },
})
