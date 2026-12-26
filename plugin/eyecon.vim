" eyecon.vim - icons in ASCII for files and folders: [lua] [md] [cfg] + -
" Run :EyeCon to see them all. Other plugins call the eyecon#...() functions.
" Requires: Vim 8.0 or later.
" License:  MIT (see LICENSE)

if exists('g:loaded_eyecon') || &compatible || v:version < 800
  finish
endif
let g:loaded_eyecon = 1

let s:save_cpo = &cpo
set cpo&vim

command! -nargs=? -complete=file EyeCon call eyecon#command(<q-args>)
nnoremap <silent> <Plug>(eyecon) :<C-u>call eyecon#command('')<CR>

" Options shown in vim-tuner (:Tuner). vim-tuner is not needed: this only
" fills a dictionary.
if !exists('g:tuner_registry')
  let g:tuner_registry = {}
endif
let g:tuner_registry['vim-eye-con'] = {
      \ 'description': 'Icons in ASCII for files and folders: [lua] [md] [cfg] + - (:EyeCon).',
      \ 'options': [
      \   {'name': 'eyecon_brackets', 'type': 'choice', 'default': '[]',
      \    'choices': ['[]', '()', '<>', '{}', 'none'], 'on_change': 'eyecon#refresh',
      \    'description': 'What is around the name of a file type.'},
      \   {'name': 'eyecon_closed', 'type': 'string', 'default': '+', 'on_change': 'eyecon#refresh',
      \    'description': 'Icon of a closed folder.'},
      \   {'name': 'eyecon_open', 'type': 'string', 'default': '-', 'on_change': 'eyecon#refresh',
      \    'description': 'Icon of an open folder.'},
      \   {'name': 'eyecon_folders', 'type': 'bool', 'default': 0, 'on_change': 'eyecon#refresh',
      \    'description': 'Show the kind of the known folders too: + [test], + [git].'},
      \   {'name': 'eyecon_unknown', 'type': 'string', 'default': 'file', 'on_change': 'eyecon#refresh',
      \    'description': 'Name for the files of no known type. Empty: no icon.'},
      \   {'name': 'eyecon_custom', 'type': 'expr', 'default': {}, 'on_change': 'eyecon#refresh',
      \    'description': 'Your icons, by extension or name: {''.lua'': ''moon'', ''Makefile'': ''mk''}.'},
      \ ]}

let &cpo = s:save_cpo
unlet s:save_cpo
