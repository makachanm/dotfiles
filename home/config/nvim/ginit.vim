if exists('g:GuiLoaded')
  GuiTabline 0
  GuiPopupmenu 0
  GuiScrollBar 0
  GuiFont! Nordwand Mono:h13
  hi Normal guifg=#e6e6e6 guibg=#121212
  GuiAdaptiveColor 1
  augroup NvimQtColors
    autocmd!
    autocmd ColorScheme * hi Normal guifg=#e6e6e6 guibg=#121212 | GuiAdaptiveColor 1
  augroup END
endif
