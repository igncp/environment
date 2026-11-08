# @TODO
# vim-misc START

cat >>~/.vimrc <<"EOF"
" easymotion
  nmap , <Plug>(easymotion-overwin-f)

" tagbar
  nmap <leader>v :TagbarToggle<cr>
  let g:tagbar_type_make = {'kinds':['m:macros', 't:targets']}
  let g:tagbar_type_markdown = {'ctagstype':'markdown','kinds':['h:Heading_L1','i:Heading_L2','k:Heading_L3']}

" vim-sneak
  hi! link Sneak Search
EOF

# vim-misc END
