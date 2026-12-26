" autoload/eyecon/menu.vim - the list of the icons, in the middle of the screen
"
" Vim 8.0 has no floating window: the list is a box drawn in a temporary tab
" page, over a dimmed copy of the current window. Closing it wipes that tab
" page and restores everything.

let s:save_cpo = &cpo
set cpo&vim

let s:families = ['Folder', 'Code', 'Web', 'Shell', 'Doc', 'Config', 'Data', 'Media',
      \ 'Archive', 'Key', 'Git', 'Other']

" One {'icon', 'family', 'group', 'names'} for each icon, by family.
function! eyecon#menu#rows() abort
  let rows = [
        \ {'icon': eyecon#folder('', 0), 'family': 'Folder', 'group': 'EyeConFolder', 'names': 'closed folder'},
        \ {'icon': eyecon#folder('', 1), 'family': 'Folder', 'group': 'EyeConFolder', 'names': 'open folder'}]
  let icons = {}
  let custom = get(g:, 'eyecon_custom', {})
  let names = keys(eyecon#icons#files())
  if type(custom) == type({})
    let names += filter(map(keys(custom), 'tolower(v:val)'), 'v:val !~# "/$" && index(names, v:val) < 0')
  endif
  for name in sort(names)
    " The icon in use, not the one that comes with the plugin.
    let info = eyecon#info(name)
    let key = index(s:families, info.family) + 10 . info.label . ' ' . info.family
    if !has_key(icons, key)
      let icons[key] = {'icon': info.text, 'family': info.family, 'group': info.group, 'names': []}
    endif
    call add(icons[key].names, name)
  endfor
  for key in sort(keys(icons))
    let row = icons[key]
    let row.names = join(row.names)
    call add(rows, row)
  endfor
  let unknown = eyecon#info('x')
  return add(rows, {'icon': unknown.text, 'family': 'Other', 'group': 'EyeConOther', 'names': 'any other file'})
endfunction

" The rows that hold every word of {query}.
function! eyecon#menu#filter(rows, query) abort
  let rows = copy(a:rows)
  for word in split(tolower(a:query))
    call filter(rows, 'stridx(tolower(v:val.icon . " " . v:val.family . " " . v:val.names), word) >= 0')
  endfor
  return rows
endfunction

function! s:highlights() abort
  highlight default link EyeConMenuBackground Comment
  highlight default link EyeConMenuBorder     Normal
  highlight default link EyeConMenuTitle      Title
  highlight default link EyeConMenuPrompt     Question
  highlight default link EyeConMenuFamily     Comment
  highlight default EyeConMenuCursor term=reverse cterm=reverse gui=reverse
endfunction

function! eyecon#menu#open() abort
  if getcmdwintype() !=# ''
    return
  endif
  call s:highlights()
  let all = eyecon#menu#rows()
  let background = map(getline(line('w0'), line('w0') + &lines),
        \ 'substitute(v:val, "\t", repeat(" ", &tabstop), "g")')
  let query = ''
  let top = 0
  let origin = win_getid()
  let layout = winrestcmd()
  let saved = [&showtabline, &laststatus, &ruler, &showcmd, &t_ve]
  noautocmd keepalt tabnew
  let buffer = bufnr('%')
  try
    set showtabline=0 laststatus=0 noruler noshowcmd
    if !has('gui_running')
      let &t_ve = ''
    endif
    setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted undolevels=-1
    setlocal nowrap nonumber norelativenumber nolist nospell nofoldenable
    setlocal nocursorline nocursorcolumn foldcolumn=0 colorcolumn= signcolumn=no
    while 1
      let rows = eyecon#menu#filter(all, query)
      let height = max([1, min([16, &lines - &cmdheight - 6])])
      let top = max([0, min([top, len(rows) - height])])
      call s:draw(background, rows, query, top, height)
      try
        let char = getchar()
      catch /^Vim:Interrupt$/
        return
      endtry
      let key = type(char) == type(0) ? nr2char(char) : char
      if index(["\<Esc>", "\<C-c>", "\<CR>"], key) >= 0
        return
      elseif index(["\<Down>", "\<C-j>", "\<C-n>"], key) >= 0
        let top += 1
      elseif index(["\<Up>", "\<C-k>", "\<C-p>"], key) >= 0
        let top -= 1
      elseif index(["\<PageDown>", "\<C-f>", "\<C-d>"], key) >= 0
        let top += height
      elseif index(["\<PageUp>", "\<C-b>"], key) >= 0
        let top -= height
      elseif index(["\<BS>", "\<C-h>", "\<Del>"], key) >= 0
        let query = substitute(query, '.$', '', '')
        let top = 0
      elseif key ==# "\<C-u>"
        let query = ''
      elseif type(char) == type(0) && char >= 32 && char < 127
        let query .= key
        let top = 0
      endif
    endwhile
  finally
    execute 'noautocmd silent! bwipeout! ' . buffer
    noautocmd call win_gotoid(origin)
    let [&showtabline, &laststatus, &ruler, &showcmd, &t_ve] = saved
    silent! execute layout
    redraw
    echo ''
  endtry
endfunction

" {text} cut or padded to {width} columns. The box holds ASCII, but an icon
" of the user may not.
function! s:fit(text, width) abort
  let text = a:text
  while strdisplaywidth(text) > a:width
    let text = substitute(text, '.$', '', '')
  endwhile
  return text . repeat(' ', a:width - strdisplaywidth(text))
endfunction

function! s:border(left, right, width) abort
  let right = strlen(a:left . a:right) > a:width - 4 ? '' : a:right
  return s:fit('+-' . a:left . repeat('-', a:width - 4 - strlen(a:left . right)) . right . '-+', a:width)
endfunction

function! s:draw(background, rows, query, top, height) abort
  let width = min([&columns, max([60, min([100, &columns * 3 / 4])])])
  let inner = width - 4
  let screen = &lines - &cmdheight
  let title = ' EyeCon '
  let box = [s:border(title, '', width),
        \ '| > ' . s:fit(a:query, inner - 2) . ' |', s:border('', '', width)]
  " [group, line of the box, byte column, length]
  let colors = [['EyeConMenuTitle', 0, 2, strlen(title)], ['EyeConMenuPrompt', 1, 2, 1],
        \ ['EyeConMenuCursor', 1, 4 + strlen(a:query), 1]]
  let shown = a:rows[a:top : a:top + a:height - 1]
  let size = max([6] + map(copy(a:rows), 'strdisplaywidth(v:val.icon)'))
  for i in range(a:height)
    let text = i == 0 && empty(shown) ? '-- no match --' : ''
    if i < len(shown)
      let row = shown[i]
      let icon = s:fit(row.icon, size) . '  '
      call add(colors, [row.group, len(box), 2, strlen(row.icon)])
      call add(colors, ['EyeConMenuFamily', len(box), 2 + strlen(icon), strlen(row.family)])
      let names = row.names
      let room = inner - size - 12
      if strdisplaywidth(names) > room
        let names = substitute(s:fit(names, room - 3), '\s\+\S*$', '', '') . ' ..'
      endif
      let text = icon . printf('%-10s', row.family) . names
    endif
    call add(box, '| ' . s:fit(text, inner) . ' |')
  endfor
  let count_ = empty(a:rows) ? ' 0 '
        \ : printf(' %d-%d/%d ', a:top + 1, a:top + len(shown), len(a:rows))
  call add(box, s:border(count_, ' type to filter  <Up> <Down>  <Esc> quit ', width))

  let first = max([0, (screen - len(box)) / 2])
  let left = max([0, (&columns - width) / 2])
  let lines = a:background[0 : screen - 1]
  call extend(lines, repeat([''], screen - len(lines)))
  call clearmatches()
  let dim = []
  let starts = []
  for row in range(screen)
    let i = row - first
    if i >= 0 && i < len(box)
      let head = matchstr(lines[row], '^.*\%<' . (left + 2) . 'v')
      let head = s:fit(head, left)
      let tail = matchstr(lines[row], '\%>' . (left + width) . 'v.*$')
      let lines[row] = head . box[i] . tail
      let col = strlen(head) + 1
      call add(starts, col)
      call add(dim, [row + 1, 1, col - 1])
      call add(dim, [row + 1, col + strlen(box[i]), 9999])
      call matchaddpos('EyeConMenuBorder', [[row + 1, col, strlen(box[i])]], 11)
    else
      call add(dim, [row + 1])
    endif
  endfor
  for i in range(0, len(dim) - 1, 8)
    call matchaddpos('EyeConMenuBackground', filter(dim[i : i + 7],
          \ 'len(v:val) == 1 || v:val[2] > 0'), 10)
  endfor
  for [group, line, col, size] in colors
    if line < len(starts) && size > 0
      call matchaddpos(group, [[first + line + 1, starts[line] + col, size]], 12)
    endif
  endfor
  call setline(1, lines)
  call cursor(min([first + 2, line('$')]), 1)
  redraw
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
