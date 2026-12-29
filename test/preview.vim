" Run from the repository root with vim -Nu NONE -n -es -S test/preview.vim
set nocompatible
set runtimepath^=.
let s:dir = tempname()
let g:noteworthy_cache_dir = s:dir
let g:noteworthy_libraries = {'test': s:dir . '/my notes'}
let g:noteworthy_default_library = 'test'
runtime plugin/noteworthy.vim

try
  call mkdir(s:dir . '/my notes', 'p')
  call writefile(['existing'], s:dir . '/my notes/first_note.md')
  call setline(1, 'original text')
  let s:origin = win_getid()

  Pnote First Note
  call assert_equal(s:origin, win_getid())
  call assert_equal(2, winnr('$'))
  wincmd P
  call assert_true(&previewwindow)
  call assert_equal('first_note.md', expand('%:t'))
  call assert_equal('existing', getline(1))
  call win_gotoid(s:origin)

  1Pnote nested/Second Note
  call assert_equal(s:origin, win_getid())
  call assert_equal(['original text'], getline(1, '$'))
  call assert_equal(2, winnr('$'))
  wincmd P
  call assert_equal('second_note.md', expand('%:t'))
  call assert_equal('# Second Note', getline(1))
  call assert_equal(['```', 'original text', '```'], getline(2, 4))
  let s:contents = getline(1, '$')
  call win_gotoid(s:origin)

  Pnote nested/Second Note
  call assert_equal(s:origin, win_getid())
  wincmd P
  call assert_equal(s:contents, getline(1, '$'))
finally
  call delete(s:dir, 'rf')
endtry

if !empty(v:errors)
  for s:error in v:errors
    echomsg s:error
  endfor
  cquit
endif
qa!
