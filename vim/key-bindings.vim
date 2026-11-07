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
nnoremap <leader>cc              <Cmd>call ToggleColorColumn()<CR>
nnoremap <leader>cd              :Ex<CR>
nnoremap <leader>kb              <Cmd>call BrowseKeyHints()<CR>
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
" Python REPL related key-bindings/remappings
" -----------------------------------------------------------------------------
if exists('*PythonRepl')
    nnoremap <leader>r           <Cmd>call PythonRepl()<CR>
    nnoremap <leader>R           <Cmd>call PythonReplClear()<CR>
    xnoremap <leader>r           <Esc><Cmd>call PythonReplRun(line("'<"),
        \ line("'>"))<CR>
elseif has('terminal')
    nnoremap <leader>r           :update<Bar>vertical botright terminal
        \ python3 -i %<CR>
else
    nnoremap <leader>r           :update<Bar>!python3 -i %<CR>
endif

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
" Insert mode related key-bindings/remappings
" -----------------------------------------------------------------------------
inoremap <expr> (                PairOpen('(', ')')
inoremap <expr> [                PairOpen('[', ']')
inoremap <expr> {                PairOpen('{', '}')
inoremap <expr> )                PairOvertype(')')
inoremap <expr> ]                PairOvertype(']')
inoremap <expr> }                PairOvertype('}')
inoremap <expr> "                PairQuote('"')
inoremap <expr> '                PairQuote("'")
inoremap <expr> <BS>             PairBackspace()

" -----------------------------------------------------------------------------
" Disable arrow keys in normal and visual mode
" -----------------------------------------------------------------------------
for s:key in ['<Up>', '<Down>', '<Left>', '<Right>']
    execute 'nnoremap' s:key '<Nop>'
    execute 'vnoremap' s:key '<Nop>'
endfor
