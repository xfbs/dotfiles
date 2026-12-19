" bluespec classic: haskell syntax plus the bluespec keywords.
if exists("b:current_syntax")
  finish
endif

runtime! syntax/haskell.vim
unlet! b:current_syntax

syn keyword bsKeyword package interface module rules rule when action endaction
      \ actionvalue verilog primitive valueOf provisos
hi def link bsKeyword Keyword

let b:current_syntax = "bsclassic"
