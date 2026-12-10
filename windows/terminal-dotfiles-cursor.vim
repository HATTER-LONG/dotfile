" Win32 Vim passes cursor sequences through in 256-color or true-color mode.
if &term !=# 'win32' || !has('vcon') || has('gui_running')
  finish
endif
" In Win32 indexed-color mode, CursorLine can render default text black on black.
if exists('+termguicolors')
  set termguicolors
elseif str2nr(&t_Co) < 256
  set t_Co=256
endif
let &t_SI = "\e[6 q"
let &t_SR = "\e[4 q"
let &t_EI = "\e[2 q"
let &t_ti ..= &t_EI
let &t_te ..= "\e[0 q"
