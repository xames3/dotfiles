" =============================================================================
" Custom key-bindings/remappings
" =============================================================================
"
" Author: Akshay Mestry <xa@mes3.dev>
" Created on: 13 December, 2017
" Last updated on: 06 November 2026
"
" This file contains my custom key-bindings/remappings that I use for my code
" development.
"
" -----------------------------------------------------------------------------
" Space as the leader key
" -----------------------------------------------------------------------------
let mapleader = " "

" -----------------------------------------------------------------------------
" General key-bindings/remappings
" -----------------------------------------------------------------------------
nnoremap <leader>cc              <Cmd>let &cc = empty(&cc) ? '80' : ''<CR>
nnoremap <leader>cd              :Ex<CR>
nnoremap <leader>nt              :tabnew<CR>
nnoremap <leader>ve              :rightbelow vsplit<Space>
nnoremap <leader>vt              :vertical botright terminal<CR>
nnoremap <leader>st              :%s//g<Left><Left>
nnoremap <leader>tn              :tabnext<CR>
nnoremap <leader>tp              :tabprevious<CR>
nnoremap <silent> <Esc>          :nohlsearch<CR>

" -----------------------------------------------------------------------------
" Terminal related key-bindings/remappings
" -----------------------------------------------------------------------------
" NOTE. Terminal-Job mode sends every key to the shell, hence no Vim motions or
" scrolling. Terminal-Normal mode (`<C-\><C-n>`) gives them back; `i`/`a` return
" to Terminal-Job mode. A double `<Esc>` is used so that a single `<Esc>` (and
" the cursor keys, which start with it) still reaches programs in the terminal.
tnoremap <Esc><Esc>              <C-\><C-n>
tnoremap <ScrollWheelUp>         <C-\><C-n><ScrollWheelUp>

" -----------------------------------------------------------------------------
" Command mode abbreviations
" -----------------------------------------------------------------------------
" NOTE. Only expanded when it's the whole command, so patterns like `:%s/Q/x/`
" are left alone. This also covers `:W!` and `:Q!`.
cnoreabbrev <expr> Q             Alias('Q', 'q')
cnoreabbrev <expr> W             Alias('W', 'w')
cnoreabbrev <expr> Wq            Alias('Wq', 'wq')
cnoreabbrev <expr> WQ            Alias('WQ', 'wq')

" -----------------------------------------------------------------------------
" Finding files, buffers and text related key-bindings/remappings
" -----------------------------------------------------------------------------
" NOTE. These only start a command with Vim's own commands (no plugins), the
" rest is typed. `<Tab>` completes (and cycles through) the names, `*` stands
" for any characters. The cursor is left between the `*`, so just type a part
" of a name:
"
"   fb  list the buffers, then `:buffer` with a part of a name (or its number)
"   ff  open a file anywhere in the git repository (or the current directory)
"   fg  search text in all files of the git repository (hidden ones too),
"       `:cnext` goes to the next
"   fh  list the recently opened files, then type the number of one
"   fr  open a file anywhere below the current directory
nnoremap <leader>fb              :ls<CR>:buffer<Space>
nnoremap <leader>ff              :edit <C-r>=fnameescape(RootDir())<CR>/**/**<Left>
nnoremap <leader>fg              :Grep<Space>
nnoremap <leader>fh              :browse oldfiles<CR>
nnoremap <leader>fr              :find **<Left>

" -----------------------------------------------------------------------------
" Insert mode abbreviations
" -----------------------------------------------------------------------------
inoreabbrev <expr> xright       "→"
inoreabbrev <expr> xleft        "←"
inoreabbrev <expr> xup          "↑"
inoreabbrev <expr> xdown        "↓"
inoreabbrev <expr> xtimes       "×"

inoreabbrev <expr> fileinfo strftime(
\ "Author: Akshay Mestry <xa@mes3.dev>\n"
\ . "Created on: %d %B, %Y\n"
\ . "Last updated on: %d %B %Y"
\ )

" -----------------------------------------------------------------------------
" Python REPL related key-bindings/remappings
" -----------------------------------------------------------------------------
" NOTE. `<Esc>` leaves the REPL again, and what it showed stays in the code
" until `<leader>R`, see `repl.vim`. A Vim that can't do that runs the file in
" a terminal, or else in the shell, instead.
if exists('*PythonRepl')
    nnoremap <leader>r           <Cmd>call PythonRepl()<CR>
    nnoremap <leader>R           <Cmd>call PythonReplClear()<CR>
elseif has('terminal')
    nnoremap <leader>r           :update<Bar>vertical botright terminal
        \ python3 -i %<CR>
else
    nnoremap <leader>r           :update<Bar>!python3 -i %<CR>
endif

" -----------------------------------------------------------------------------
" Insert mode related key-bindings/remappings
" -----------------------------------------------------------------------------
" NOTE. A closing bracket or quote that is already there is typed over, instead
" of being doubled, and <BS> in the middle of an empty pair deletes both. A pair
" is only made where it makes sense: a bracket before a word is left alone, so
" are quotes in the middle of a word (`don't`), in front of a word, after the
" first two quotes of `"""` (a docstring) and right after a closing quote, and
" `"` in Vim script (where it starts a comment). `'` is not paired in prose
" either. Python's string prefixes (`f"`, `rb'`) don't count as a word.
function! s:Overtype(close) abort
    return strpart(getline('.'), col('.') - 1, 1) ==# a:close
        \ ? "\<Right>" : a:close
endfunction

function! s:Open(open, close) abort
    let l:next = strpart(getline('.'), col('.') - 1, 1)
    return l:next =~# '^\%(\s\|[)\]}"'']\)\=$'
        \ ? a:open . a:close . "\<Left>" : a:open
endfunction

function! s:Quote(quote) abort
    let l:line = getline('.')
    let l:prev = strpart(l:line, col('.') - 2, 1)
    let l:next = strpart(l:line, col('.') - 1, 1)
    let l:before = strpart(l:line, 0, col('.') - 1)
    if l:next ==# a:quote
        return "\<Right>"
    endif
    let l:prose = &filetype =~# '^\%(markdown\|text\|rst\|gitcommit\|mail\)$'
    if (&filetype ==# 'vim' && a:quote ==# '"')
        \ || (l:prose && a:quote ==# "'")
        \ || l:next =~# '\w'
        \ || l:before =~# a:quote . a:quote . '$'
        \ || l:before =~# '\w' . a:quote . '$'
        return a:quote
    endif
    let l:prefix = &filetype ==# 'python'
        \ && l:before =~? '\%(^\|\W\)\%(br\|rb\|fr\|rf\|[bfru]\)$'
    if l:prev =~# '\w' && !l:prefix
        return a:quote
    endif
    return a:quote . a:quote . "\<Left>"
endfunction

function! s:Backspace() abort
    let l:pair = strpart(getline('.'), col('.') - 2, 2)
    return index(['()', '[]', '{}', '""', "''"], l:pair) >= 0
        \ ? "\<BS>\<Del>" : "\<BS>"
endfunction

inoremap <expr> (                <SID>Open('(', ')')
inoremap <expr> [                <SID>Open('[', ']')
inoremap <expr> {                <SID>Open('{', '}')
inoremap <expr> )                <SID>Overtype(')')
inoremap <expr> ]                <SID>Overtype(']')
inoremap <expr> }                <SID>Overtype('}')
inoremap <expr> "                <SID>Quote('"')
inoremap <expr> '                <SID>Quote("'")
inoremap <expr> <BS>             <SID>Backspace()

" -----------------------------------------------------------------------------
" Disable arrow keys in normal and visual mode
" -----------------------------------------------------------------------------
for s:key in ['<Up>', '<Down>', '<Left>', '<Right>']
    execute 'nnoremap' s:key '<Nop>'
    execute 'vnoremap' s:key '<Nop>'
endfor
