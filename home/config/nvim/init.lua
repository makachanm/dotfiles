vim.g.mapleader = " "

local o = vim.opt

o.fileencodings = { "ucs-bom", "utf-8", "cp949", "latin1" }
o.swapfile = false
o.mouse = "a"

o.expandtab = true
o.tabstop = 3
o.shiftwidth = 3
o.softtabstop = -1
o.autoindent = true

o.number = true
o.cursorline = true
o.cursorlineopt = "number"
o.laststatus = 3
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

if vim.g.neovide then
  vim.g.neovide_pixel_geometry = "RGBH"
  vim.g.neovide_text_gamma = 0.8
  vim.g.neovide_text_contrast = 0.1
  vim.g.neovide_cursor_animation_length = 0
  vim.g.neovide_cursor_short_animation_length = 0
  vim.g.neovide_cursor_trail_size = 0
  vim.g.neovide_cursor_animate_in_insert_mode = false
  vim.g.neovide_cursor_animate_command_line = false
end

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
  hl("Folded", { fg = "#787878", bg = "#181818" })
  hl("Visual", { bg = "#444444" })
  hl("Search", { fg = "#000000", bg = "#90b0d0" })
  hl("SignColumn", { bg = "NONE" })
  hl("DiffAdd", { bg = "#1c2a20" })
  hl("DiffDelete", { fg = "#d47070", bg = "#2a1616" })
  hl("DiffChange", { bg = "#1e232b" })
  hl("DiffText", { bg = "#2c3645" })
  hl("GitSignsDeleteVirtLn", { fg = "#e07878", bg = "#2e1616" })
  hl("GitSignsDeleteVirtLnInLine", { fg = "#ffb8b8", bg = "#521e1e", bold = true })
  hl("GitSignsAddPreview", { bg = "#1c2a20" })
  hl("GitSignsAddLnInline", { bg = "#27472c", bold = true })
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = highlights })
vim.cmd.colorscheme("default")

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
    vim.bo[args.buf].tabstop = 3
    vim.bo[args.buf].shiftwidth = 3
    vim.bo[args.buf].softtabstop = -1
  end,
})

local function abbrev(lhs, rhs)
  vim.cmd(("cnoreabbrev <expr> %s getcmdtype() ==# ':' && getcmdline() ==# '%s' ? '%s' : '%s'"):format(lhs, lhs, rhs, lhs))
end
abbrev("ff", "Telescope find_files")
abbrev("fg", "Telescope live_grep")
abbrev("tt", "TermBottom")
abbrev("hd", "Herdr")
abbrev("lg", "LazyGit")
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
abbrev("bd", "Bd")
abbrev("gd", "Gd")

local guide = {
  " Esc  hide",
  " :ff  files",
  " :fg  grep",
  " :gd  git diff",
  " :lg  LazyGit",
  " :tt  btm term",
  " :hd  herdr",
  "",
  " :w   save file",
  " :e   open file",
  " :ed  open dir",
  " :q   quit",
  " :qa  quit all",
  " dd   delete line",
  " yy   yank line",
  " p    paste",
  " u    undo",
  " C-r  redo",
}
local guide_win
local function show_guide()
  if guide_win and vim.api.nvim_win_is_valid(guide_win) then
    return
  end
  local width = 0
  for _, line in ipairs(guide) do
    width = math.max(width, vim.fn.strdisplaywidth(line) + 1)
  end
  if vim.o.columns < width + 6 or vim.o.lines < 8 then
    return
  end
  local height = math.min(#guide, math.max(1, vim.o.lines - 4))
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, guide)
  guide_win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    row = 1,
    col = vim.o.columns - width - 3,
    width = width,
    height = height,
    style = "minimal",
    border = "rounded",
    focusable = false,
  })
end
vim.keymap.set("n", "<Esc>", function()
  if guide_win and vim.api.nvim_win_is_valid(guide_win) then
    vim.api.nvim_win_close(guide_win, true)
    guide_win = nil
    return
  end
  vim.cmd.nohlsearch()
end, { silent = true })
vim.api.nvim_create_user_command("Guide", show_guide, {})
abbrev("guide", "Guide")
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      return
    end
    for _, arg in ipairs(vim.fn.argv()) do
      if arg ~= "" and vim.fn.isdirectory(arg) == 0 then
        return
      end
    end
    vim.defer_fn(show_guide, 100)
  end,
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
