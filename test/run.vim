" Run the tests from the root of the repository:
"
"   test/run.sh [path/to/vim]
"
" The exit code is 0 when every test passes.

set nocompatible encoding=utf-8 hidden
let s:root = expand('<sfile>:p:h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
filetype plugin on
syntax on
runtime plugin/eyecon.vim

let s:results = []

function! s:set(name, value) abort
  let g:['eyecon_' . a:name] = a:value
  call eyecon#refresh()
endfunction

function! s:reset() abort
  for name in filter(keys(g:), 'v:val =~# "^eyecon_"')
    unlet g:[name]
  endfor
  call eyecon#refresh()
endfunction

function! Test_files() abort
  for [name, icon] in [['init.lua', '[lua]'], ['README.md', '[md]'], ['setup.cfg', '[cfg]'],
        \ ['server.pem', '[key]'], ['id_rsa', '[key]'], ['/a/b.c/main.py', '[py]'], ['A.JPG', '[img]'],
        \ ['Makefile', '[make]'], ['Dockerfile.dev', '[dock]'], ['LICENSE-MIT', '[lic]'], ['LICENSE', '[lic]'],
        \ ['.env.local', '[env]'], ['prod.env', '[env]'], ['a.tar.gz', '[tar]'], ['a.gz', '[zip]'],
        \ ['package.json', '[npm]'], ['x.json', '[json]'], ['.gitignore', '[git]'], ['.vimrc', '[vim]'],
        \ ['.foorc', '[cfg]'], ['x.abc', '[abc]'], ['x.toolong', '[file]'], ['x.1', '[file]'],
        \ ['noext', '[file]'], ['lua', '[file]'], ['', '[file]'], ['Makefile.bak', '[bak]'],
        \ ["\u00e9t\u00e9.md", '[md]'], ['a b.rs', '[rs]']]
    call assert_equal(icon, eyecon#file(name), name)
  endfor
  call assert_equal({'text': '[lua]', 'label': 'lua', 'family': 'Code', 'group': 'EyeConCode'},
        \ eyecon#info('init.lua'))
  call assert_equal('EyeConKey', eyecon#group('a.key'))
  " What is returned can be changed without harm.
  let info = eyecon#info('x.md')
  let info.text = 'broken'
  call assert_equal('[md]', eyecon#file('x.md'))
endfunction

function! Test_folders() abort
  call assert_equal(['+', '-'], [eyecon#folder('src', 0), eyecon#folder('src', 1)])
  call s:set('folders', 1)
  call assert_equal(['+ [src]', '- [test]', '+'],
        \ [eyecon#folder('/a/src/', 0), eyecon#folder('Test', 1), eyecon#folder('other', 0)])
  call s:set('closed', '>')
  call s:set('custom', {'Other/': 'mine'})
  call assert_equal('> [mine]', eyecon#folder('other', 0))
  call s:reset()
endfunction

function! Test_buffers() abort
  enew
  call assert_equal('[file]', eyecon#buffer('%'))
  silent file script
  setlocal filetype=python
  call assert_equal(['[py]', 'EyeConCode'], [eyecon#buffer('%'), eyecon#buffer_info('%').group])
  setlocal filetype=nosuchtype
  call assert_equal('[file]', eyecon#buffer('%'))
  silent file x.md
  call assert_equal('[md]', eyecon#statusline())
  " Not :help itself: Vim 8.0.0 may fail to search the tags of small files.
  new
  setlocal buftype=help
  call assert_equal('[help]', eyecon#buffer('%'))
  close!
  copen
  call assert_equal('[list]', eyecon#buffer('%'))
  cclose
endfunction

function! Test_options() abort
  let s:changed = 0
  augroup test
    autocmd User EyeConChanged let s:changed += 1
  augroup END
  call s:set('brackets', '()')
  call assert_equal(['(md)', '(md)  '], [eyecon#file('a.md'), eyecon#pad(eyecon#file('a.md'))])
  call s:set('brackets', 'none')
  call assert_equal(['md', 'md  '], [eyecon#file('a.md'), eyecon#pad(eyecon#file('a.md'))])
  call s:reset()
  call assert_equal('[md]  ', eyecon#pad('[md]'))
  call s:set('custom', {'.lua': 'moon', 'Makefile': 'mk', '.zzz': ['zz', 'Key'], '.bad': 3, '.b': ['x', 'Nope']})
  call assert_equal(['[moon]', '[mk]', '[zz]', '[bad]'],
        \ map(['a.lua', 'makefile', 'a.zzz', 'a.bad'], 'eyecon#file(v:val)'))
  call assert_equal(['EyeConCode', 'EyeConKey', 'EyeConOther'],
        \ map(['a.lua', 'a.zzz', 'a.b'], 'eyecon#group(v:val)'))
  call s:set('unknown', '')
  call assert_equal('', eyecon#file('noext'))
  call s:reset()
  call assert_equal(6, s:changed)
  autocmd! test
  for option in g:tuner_registry['vim-eye-con'].options
    call assert_equal('eyecon#refresh', option.on_change)
    call assert_true(has_key(option, 'default') && has_key(option, 'description'))
  endfor
endfunction

function! Test_table() abort
  let found = extend(copy(eyecon#icons#files()), eyecon#icons#folders())
  for [key, icon] in items(found)
    call assert_match('^[\x21-\x7e]\{1,4}$', icon[0], key)
    call assert_equal(tolower(key), key)
    call assert_equal(1, hlexists('EyeCon' . icon[1]), icon[1])
  endfor
  " A key is written once in the table.
  let keys = []
  for line in readfile(s:root . '/autoload/eyecon/icons.vim')
    if line =~# '^let s:types'
      break
    endif
    for row in split(line, "'")
      if row =~# '^[^: ]\+: '
        let keys += split(row)[1:]
      endif
    endfor
  endfor
  call assert_true(len(keys) > 400)
  call assert_equal([], filter(copy(keys), 'count(keys, v:val) > 1'))
endfunction

function! Test_menu() abort
  let rows = eyecon#menu#rows()
  call assert_equal(['+', '-'], [rows[0].icon, rows[1].icon])
  call assert_equal(['[lua]'], map(eyecon#menu#filter(rows, 'code .lua'), 'v:val.icon'))
  call assert_equal([], eyecon#menu#filter(rows, 'nothing like this'))
  call s:set('custom', {'.lua': 'moon', '.zzz': 'zz'})
  call assert_equal(1, len(eyecon#menu#filter(eyecon#menu#rows(), 'moon')))
  call assert_equal(1, len(eyecon#menu#filter(eyecon#menu#rows(), '.zzz')))
  call s:reset()
  new
  let before = [winnr('$'), winnr(), bufnr('%'), &laststatus, &ruler, winrestcmd(), bufnr('$')]
  call feedkeys(":EyeCon\<CR>lua\<Down>\<PageDown>\<Up>\<BS>zzzz\<Esc>", 'tx')
  call assert_equal(1, tabpagenr('$'))
  call assert_equal(before[0:5], [winnr('$'), winnr(), bufnr('%'), &laststatus, &ruler, winrestcmd()])
  close
endfunction

function! Test_command() abort
  call assert_match('\[lua\] x\.lua', execute('EyeCon x.lua'))
  call assert_match('+ src/', execute('EyeCon src/'))
endfunction

function! Test_colorscheme() abort
  call eyecon#file('a.md')
  for scheme in ['desert', 'default']
    execute 'colorscheme' scheme
    call assert_match('links to Function', execute('highlight EyeConCode'), scheme)
  endfor
endfunction

function! Test_speed() abort
  let start = reltime()
  for i in range(3000)
    call eyecon#file('file' . i . '.lua')
  endfor
  call assert_true(reltimefloat(reltime(start)) < 2.0)
endfunction

" The French texts: README.fr.md, the help (same tags as in English), and the
" descriptions of the options shown by vim-tuner.
function! Test_french() abort
  let tags = {}
  for ext in ['txt', 'frx']
    let tags[ext] = []
    let file = glob(s:root . '/doc/*.' . ext)
    for line in readfile(file)
      call assert_true(strdisplaywidth(line) <= 80, file . ': ' . line)
      call assert_notmatch('[^\x01-\x7e]', line, file)
      call substitute(line, '\%(^\|\s\)\*\zs[^* \t|]\+\ze\*\%(\s\|$\)', '\=add(tags[ext], submatch(0))', 'g')
    endfor
  endfor
  call assert_equal(uniq(sort(tags.txt)), uniq(sort(tags.frx)))
  call assert_true(filereadable(s:root . '/README.fr.md'))
  for spec in values(get(g:, 'tuner_registry', {}))
    for item in [spec] + get(spec, 'options', [])
      call assert_true(get(item, 'description_fr', '') !=# '', string(item))
      call assert_notmatch('[^\x01-\x7e]', get(item, 'description_fr', ''))
    endfor
  endfor
endfunction

function! Test_ascii() abort
  for file in split(glob(s:root . '/{plugin,autoload,autoload/*,doc,test}/*.{vim,txt,sh}'), "\n")
        \ + [s:root . '/README.md']
    call assert_equal([], filter(readfile(file), 'v:val =~# "[^\\x01-\\x7e]"'), file)
  endfor
endfunction

let s:failed = 0
for s:name in ['Test_files', 'Test_folders', 'Test_buffers', 'Test_options', 'Test_table',
      \ 'Test_menu', 'Test_command', 'Test_colorscheme', 'Test_speed', 'Test_french', 'Test_ascii']
  let v:errors = []
  try
    call call(s:name, [])
  catch
    call add(v:errors, v:exception . ' @ ' . v:throwpoint)
  endtry
  if empty(v:errors)
    call add(s:results, 'ok   ' . s:name)
  else
    let s:failed += 1
    call add(s:results, 'FAIL ' . s:name)
    call extend(s:results, map(copy(v:errors), '"     " . v:val'))
  endif
endfor
call add(s:results, printf('%s -- Vim %d.%d', s:failed ? 'FAILED' : 'PASSED',
      \ v:version / 100, v:version % 100))
if $EYECON_TEST_OUT !=# ''
  call writefile(s:results, $EYECON_TEST_OUT)
endif
if s:failed
  cquit!
endif
qall!
