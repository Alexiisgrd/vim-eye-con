" autoload/eyecon.vim - the functions other plugins call
"
" They only look at names, never at the disk, and remember what they found:
" they can be called for every line of a list, or from 'statusline'.
" They are described in :help eyecon-functions.

let s:save_cpo = &cpo
set cpo&vim

let s:found = {}
let s:custom = {}
let s:ready = 0
let s:brackets = ['', '']
let s:groups = {'Doc': 'String', 'Code': 'Function', 'Web': 'Type', 'Shell': 'Statement',
      \ 'Config': 'PreProc', 'Data': 'Constant', 'Media': 'Special', 'Archive': 'Identifier',
      \ 'Key': 'WarningMsg', 'Git': 'Title', 'Other': 'Comment', 'Folder': 'Directory'}

function! s:highlights() abort
  for [family, target] in items(s:groups)
    execute 'highlight default link EyeCon' . family . ' ' . target
  endfor
endfunction

function! s:opt(name, default) abort
  return get(g:, 'eyecon_' . a:name, a:default)
endfunction

" Read the options, once.
function! s:prepare() abort
  let s:ready = 1
  let s:found = {}
  let around = s:opt('brackets', '[]')
  let s:brackets = type(around) == type('') && strlen(around) == 2 ? [around[0], around[1]] : ['', '']
  let s:custom = {}
  let custom = s:opt('custom', {})
  if type(custom) == type({})
    for name in keys(custom)
      " A label, or [label, family].
      if type(custom[name]) == type('')
        let s:custom[tolower(name)] = [custom[name], '']
      elseif type(custom[name]) == type([]) && len(custom[name]) == 2
        let s:custom[tolower(name)] = [custom[name][0],
              \ has_key(s:groups, custom[name][1]) ? custom[name][1] : '']
      endif
    endfor
  endif
  call s:highlights()
  augroup eyecon
    autocmd!
    " ":highlight clear" in a color scheme removes the default links.
    autocmd ColorScheme * call s:highlights()
  augroup END
endfunction

" Take a change of the options into account, and tell the plugins that show
" icons: autocmd User EyeConChanged ...
function! eyecon#refresh(...) abort
  call s:prepare()
  if exists('#User#EyeConChanged')
    doautocmd <nomodeline> User EyeConChanged
  endif
endfunction

function! s:tail(path) abort
  return matchstr(a:path, has('win32') ? '[^/\\]*\ze[/\\]*$' : '[^/]*\ze/*$')
endfunction

" [label, family] of the file {name}, in lower case.
function! s:find(name) abort
  let icons = eyecon#icons#files()
  " a.tar.gz: the whole name, then .tar.gz, then .gz
  let keys = [a:name]
  let dot = stridx(a:name, '.', 1)
  while dot >= 0
    call add(keys, strpart(a:name, dot))
    let dot = stridx(a:name, '.', dot + 1)
  endwhile
  let builtin = []
  for key in keys
    if has_key(icons, key)
      let builtin = icons[key]
      break
    endif
  endfor
  if empty(builtin) || builtin[0] ==# 'bak'
    for [pattern, label, family] in eyecon#icons#starts()
      if a:name =~# pattern && empty(builtin)
        let builtin = [label, family]
      endif
    endfor
  endif
  for key in keys
    if has_key(s:custom, key)
      let [label, family] = s:custom[key]
      return [label, family !=# '' ? family : empty(builtin) ? 'Other' : builtin[1]]
    endif
  endfor
  if !empty(builtin)
    return builtin
  endif
  " A short extension is its own icon.
  let extension = matchstr(a:name, '.\.\zs[a-z][a-z0-9_+-]\{0,3}$')
  if extension !=# ''
    return [extension, 'Other']
  endif
  return a:name =~# '^\.' ? ['cfg', 'Config'] : [s:opt('unknown', 'file'), 'Other']
endfunction

function! s:info(name) abort
  if !s:ready
    call s:prepare()
  endif
  let key = 'f:' . a:name
  if !has_key(s:found, key)
    if len(s:found) > 5000
      let s:found = {}
    endif
    let [label, family] = s:find(tolower(a:name))
    let s:found[key] = {'text': label ==# '' ? '' : s:brackets[0] . label . s:brackets[1],
          \ 'label': label, 'family': family, 'group': 'EyeCon' . family}
  endif
  return s:found[key]
endfunction

" {'text', 'label', 'family', 'group'} for a file. {path} may be a name.
function! eyecon#info(path) abort
  return copy(s:info(s:tail(a:path)))
endfunction

" The icon of a file: '[lua]'.
function! eyecon#file(path) abort
  return s:info(s:tail(a:path)).text
endfunction

" The highlight group of the icon of a file: 'EyeConCode'.
function! eyecon#group(path) abort
  return s:info(s:tail(a:path)).group
endfunction

" The icon of a folder: '+' closed, '-' open, with its kind when
" g:eyecon_folders is set: '+ [test]'.
function! eyecon#folder(path, open) abort
  if !s:ready
    call s:prepare()
  endif
  let icon = a:open ? s:opt('open', '-') : s:opt('closed', '+')
  if !s:opt('folders', 0)
    return icon
  endif
  let name = tolower(s:tail(a:path))
  let label = has_key(s:custom, name . '/') ? s:custom[name . '/'][0]
        \ : get(eyecon#icons#folders(), name, [''])[0]
  return label ==# '' ? icon : icon . ' ' . s:brackets[0] . label . s:brackets[1]
endfunction

" {'text', 'label', 'family', 'group'} for a buffer. When the name says
" nothing (a script without extension), its 'filetype' does.
function! eyecon#buffer_info(buffer) abort
  let nr = bufnr(a:buffer)
  let special = getbufvar(nr, '&buftype')
  let type = getbufvar(nr, '&filetype')
  if special ==# 'help' || special ==# 'quickfix' || special ==# 'terminal'
    return s:special(special ==# 'help' ? 'help' : special ==# 'quickfix' ? 'list' : 'term')
  endif
  let info = s:info(s:tail(bufname(nr)))
  if info.family ==# 'Other' && type !=# '' && !has_key(s:custom, tolower(s:tail(bufname(nr))))
    let key = eyecon#icons#type(type)
    if has_key(eyecon#icons#files(), key) || has_key(s:custom, key)
      return copy(s:info(key[0] ==# '.' ? 'x' . key : key))
    endif
  endif
  return copy(info)
endfunction

function! s:special(label) abort
  if !s:ready
    call s:prepare()
  endif
  return {'text': s:brackets[0] . a:label . s:brackets[1], 'label': a:label,
        \ 'family': 'Other', 'group': 'EyeConOther'}
endfunction

" The icon of a buffer: eyecon#buffer('%').
function! eyecon#buffer(buffer) abort
  return eyecon#buffer_info(a:buffer).text
endfunction

" For 'statusline': set statusline=%{eyecon#statusline()}\ %f
function! eyecon#statusline() abort
  return eyecon#buffer('%')
endfunction

" {icon} padded with spaces to the widest icon, for the columns of a list.
function! eyecon#pad(icon) abort
  if !s:ready
    call s:prepare()
  endif
  let width = 4 + strlen(join(s:brackets, ''))
  return a:icon . repeat(' ', width - strdisplaywidth(a:icon))
endfunction

" :EyeCon shows all the icons, :EyeCon {file} the icon of a file.
function! eyecon#command(name) abort
  if a:name ==# ''
    return eyecon#menu#open()
  endif
  if a:name =~# '[/\\]$'
    echohl EyeConFolder
    echo eyecon#folder(a:name, 0)
  else
    let info = a:name ==# '%' ? eyecon#buffer_info('%') : eyecon#info(expand(a:name))
    execute 'echohl ' . info.group
    echo info.text
  endif
  echohl None
  echon ' ' . (a:name ==# '%' ? expand('%:t') : a:name)
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
