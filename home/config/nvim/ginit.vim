if exists('g:GuiLoaded')
  GuiTabline 0
  GuiPopupmenu 0
  GuiScrollBar 0
  GuiFont! Monoplex KR:h13
  hi Normal guifg=#e6e6e6 guibg=#121212
  GuiAdaptiveColor 1
  call GuiClipboard()
  lua vim.keymap.set({ 'n', 'i', 'v', 's', 't' }, '<C-S-v>', function() vim.api.nvim_paste(vim.fn.getreg('+'), true, -1) end, { silent = true, desc = 'Paste from system clipboard' })
  lua vim.keymap.set('c', '<C-S-v>', '<C-r>+')
  augroup NvimQtColors
    autocmd!
    autocmd ColorScheme * hi Normal guifg=#e6e6e6 guibg=#121212 | GuiAdaptiveColor 1
  augroup END
endif
