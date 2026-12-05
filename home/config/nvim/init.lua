vim.g.mapleader = " "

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

local function abbrev(lhs, rhs)
  vim.cmd(("cnoreabbrev <expr> %s getcmdtype() ==# ':' && getcmdline() ==# '%s' ? '%s' : '%s'"):format(lhs, lhs, rhs, lhs))
end
abbrev("ff", "Telescope find_files")
abbrev("fg", "Telescope live_grep")
abbrev("df", "DiffviewOpen")
abbrev("dh", "DiffviewFileHistory")
abbrev("dq", "DiffviewClose")
abbrev("tt", "TermFloat")
abbrev("tb", "TermBottom")
vim.api.nvim_create_user_command("Ed", function(opts)
  local dir = opts.args ~= "" and vim.fn.fnamemodify(vim.fn.expand(opts.args), ":p") or vim.fn.getcwd()
  if vim.fn.isdirectory(dir) == 0 then
    vim.notify("Not a directory: " .. dir, vim.log.levels.ERROR)
    return
  end
  vim.cmd.cd(vim.fn.fnameescape(dir))
  vim.cmd("Neotree focus dir=" .. vim.fn.fnameescape(dir))
end, { nargs = "?", complete = "dir" })
abbrev("ed", "Ed")

local guide = {
  " :e   open file",
  " :ed  open dir",
  " :w   save",
  " :q   quit",
  " :qa  quit all",
  " :df  open diff",
  " :dh  commit history",
  " :dq  close diff",
  " :ff  find files",
  " :fg  search text",
  " :tt  float terminal",
  " :tb  bottom terminal",
  " dd   delete line",
  " yy   copy line",
  " p    paste",
  " u    undo",
}
local guide_ns = vim.api.nvim_create_namespace("guide")
local guide_win
local function show_guide()
  if guide_win and vim.api.nvim_win_is_valid(guide_win) then
    return
  end
  local width = 0
  for _, line in ipairs(guide) do
    width = math.max(width, vim.fn.strdisplaywidth(line) + 1)
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, guide)
  guide_win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    row = 1,
    col = vim.o.columns - width - 3,
    width = width,
    height = #guide,
    style = "minimal",
    border = "rounded",
    focusable = false,
  })
  vim.on_key(function(_, typed)
    if typed ~= "\27" then
      return
    end
    vim.on_key(nil, guide_ns)
    vim.schedule(function()
      if vim.api.nvim_win_is_valid(guide_win) then
        vim.api.nvim_win_close(guide_win, true)
      end
    end)
    return ""
  end, guide_ns)
end
vim.api.nvim_create_user_command("Guide", show_guide, {})
abbrev("guide", "Guide")
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function() vim.schedule(show_guide) end,
})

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
