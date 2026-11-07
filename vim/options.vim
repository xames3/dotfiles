" =============================================================================
" General Vim options
" =============================================================================
"
" Author: Akshay Mestry <xa@mes3.dev>
" Created on: 13 December 2017
" Last updated on: 06 November 2026
"
" This file contains options/configurations for modifying the general
" behaviour of my (overall) Vim text editor.

set encoding=utf-8                      " Set UTF-8 encoding by default
scriptencoding utf-8                    " This file has multibyte characters

" -----------------------------------------------------------------------------
" Set configurations
" -----------------------------------------------------------------------------
set autoindent                          " Enables basic auto-indentation
set autoread                            " Auto reload the file if changed
set backspace=indent,eol,start          " Enables backspacing over everything
set expandtab                           " Use spaces instead of tabs
set fillchars=vert:│                    " Thin line for vertical split divider
set hidden                              " Switch buffers without having to save
set hlsearch                            " Highlight search results
set ignorecase                          " Ignore case when searching
set incsearch                           " Highlight search results as you type
set list                                " Enable list mode
set listchars=trail:$,tab:██            " Show trailing spaces and tabs
set mouse=n                             " Allows dragging with mouse
set nobackup                            " Disable creation of persistent backup
set nocompatible                        " Disable vim compatibility
set noswapfile                          " Disable creation of `.swp` files
set nowrap                              " Disable line wrapping
set nowritebackup                       " Disable temporary backups
set nrformats-=octal                    " Don't read 007 as octal on <C-a>/<C-x>
set number                              " Enables line numbering
set path+=**                            " Search down into subfolders
set relativenumber                      " Show relative line number
set scrolloff=5                         " Keep 5 lines of context around cursor
set shiftwidth=4                        " Shift (in/dedent) by X spaces
set showmatch                           " Show matching (), [], or {}
set smartcase                           " Override ignorecase if search has caps
set softtabstop=4                       " Spaces inserted by <Tab>/<BS>
set spelllang=en_gb                     " Set British English as language
set splitbelow                          " Open horizontal splits below
set splitright                          " Open vertical splits to the right
set tabstop=4                           " Number of spaces a <Tab> counts for
set termwinscroll=100000                " Lines of scrollback kept in terminals
set textwidth=80                        " Automatically wrap lines
set ttimeout                            " Time out on key codes (e.g. `<Esc>`)
set ttimeoutlen=50                      " Wait only 50ms for rest of a key code
set wildignore+=*/.git/*,*/venv/*,*/__pycache__/*,*.pyc
set wildmenu                            " Display all matching files
set wildmode=longest:full,full          " Complete the common part, then cycle
silent! set belloff=all                 " No bell (not known to older Vims)
silent! set fillchars+=eob:\            " No `~` on empty lines after the end
silent! set wildoptions=pum             " Show the matches in a popup menu

" True colours, but not in macOS's Terminal.app, which doesn't support them and
" would draw the wrong colours (the `cterm` values of the colorscheme are used)
if has('termguicolors') && $TERM_PROGRAM !=# 'Apple_Terminal'
    set termguicolors
endif

" Homebrew path for Bash (only if it exists, Vim falls back to `$SHELL`)
if executable('/opt/homebrew/bin/bash')
    set shell=/opt/homebrew/bin/bash
endif

" Search recursively (with `rg` if there is one), skipping what is not worth
" searching, for `:grep` and `:Grep`
" NOTE. `rg` skips hidden files by default, which is most of a dotfiles repo.
if executable('rg')
    let &grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git'"
    set grepformat=%f:%l:%c:%m
else
    let &grepprg = 'grep -rnIH --exclude-dir=.git --exclude-dir=venv '
        \ . '--exclude-dir=__pycache__'
endif

" -----------------------------------------------------------------------------
" NetRW configurations
" -----------------------------------------------------------------------------
" NOTE. This is a string of space-separated options, `+=` on a string does
" numeric addition (and results in `0`), so it has to be set in one go.
let g:netrw_banner=0                    " Hide the banner (in netrw mode)
let g:netrw_liststyle=3                 " Show tree view (in netrw mode)
let g:netrw_bufsettings='noma nomod nu nobl nowrap ro'

" -----------------------------------------------------------------------------
" Statusline configurations
" -----------------------------------------------------------------------------
set laststatus=2                        " Show status line always
set statusline=                         " Show an empty statusline
set statusline +=%F                     " Show complete filename
set statusline +=\ %m%r                 " Show modified/readonly flag(s)
set statusline +=\ %=                   " Align everything to right
set statusline +=\ Line:\ %l/%L         " Show line X of Y
set statusline +=\ Col:\ %c             " Show current column

" -----------------------------------------------------------------------------
" Syntax, theme, and colour configurations
" -----------------------------------------------------------------------------
syntax on                               " Enable syntax highlighting
colorscheme lottie                      " Colour theme + syntax highlighting
let &t_EI = "\e[1 q"                    " Blink in Normal mode
let &t_SI = "\e[5 q"                    " Blink in Insert mode

" -----------------------------------------------------------------------------
" Functions to add (some) functionality
" -----------------------------------------------------------------------------
" Auto-update `Last updated on` date on save, only in files that have my
" `Author:` line in their header (so other people's files are left alone)
function! s:UpdateLastUpdated() abort
    if !&modified
        return
    endif
    let l:last = min([30, line('$')])
    if match(getline(1, l:last), 'Author: Akshay Mestry') < 0
        return
    endif
    let l:date = strftime('%d %B %Y')
    for l:lnum in range(1, l:last)
        let l:line = getline(l:lnum)
        let l:new = substitute(l:line,
            \ '\v^(\s*[^A-Za-z0-9]*\s*Last updated on:).*$', '\1 ' . l:date, '')
        if l:new !=# l:line
            call setline(l:lnum, l:new)
        endif
    endfor
endfunction

" Remove git commit message template line (only if it's there, so amends,
" rebases, and merges are left alone)
function! s:RemoveTemplateLine() abort
    let l:lnum = search('^<type>(<optional-scope>)', 'nw')
    if !l:lnum
        return
    endif
    call setline(l:lnum, '')
    call cursor(l:lnum, 1)
    startinsert
endfunction

" Auto-delete all trailing whitespace(s), without moving the cursor or
" touching the last search pattern. Not in Markdown (it uses them for hard line
" breaks), nor in diffs and mails (a blank context line is a single space)
function! s:TrimWhitespace() abort
    if &filetype =~# '^\%(markdown\|diff\|gitsendemail\|mail\)$' || &binary
        return
    endif
    let l:view = winsaveview()
    silent! keeppatterns %s/\s\+$//e
    call winrestview(l:view)
endfunction

" Automatically `lcd` the window into the directory that the current file is
" in (only that window, the working directory of the others is left alone)
function! s:AutoChdir() abort
    let l:dir = expand('%:p:h')
    if &buftype ==# '' && expand('%') !~# '^\w\+://' && isdirectory(l:dir)
        execute 'lcd' fnameescape(l:dir)
    endif
endfunction

" Expand the command-line abbreviation `from` into `to`, but only when it is the
" whole command typed at the `:` prompt (so `:W` becomes `:w`, while a `W` in a
" search pattern or in an argument is left as typed).
function! Alias(from, to) abort
    return getcmdtype() ==# ':' && getcmdline() ==# a:from ? a:to : a:from
endfunction

" Highlight (window-local) matches in the windows that show a file, not in the
" terminals, help, quickfix, ... (the matches are made again when a window shows
" another buffer)
function! s:AddMatches() abort
    if exists('w:custom_matches')
        for l:id in w:custom_matches
            silent! call matchdelete(l:id)
        endfor
        unlet w:custom_matches
    endif
    if &buftype !=# ''
        return
    endif
    let w:custom_matches = [
        \ matchadd('LongLineColor', '\%>80v.\+'),
        \ matchadd('AuthorDetails',
        \     '\cxa@mes3\.dev\|@\?xames3\|akshay\|mestry'),
        \ matchadd('CodeAnnotations',
        \     '\<\(TODO\|FIXME\|BUG\|HACK\|XXX\|WTF\)\>'),
        \ ]
endfunction

" Root directory of the git repository the current directory is in (or the
" current directory itself, if it is not in one)
function! RootDir() abort
    let l:root = systemlist('git rev-parse --show-toplevel')
    return v:shell_error || empty(l:root) ? getcwd() : l:root[0]
endfunction

" Search all the files below the root directory, the matches go to the quickfix
" list (`:cnext`, `:cprevious`, `:copen`). Quote a pattern that has spaces.
function! s:Grep(args) abort
    execute 'silent grep!' a:args fnameescape(RootDir())
    redraw!
endfunction
command! -nargs=+ Grep call s:Grep(<q-args>)

" -----------------------------------------------------------------------------
" Filetype-specific configurations and Autocmds
" -----------------------------------------------------------------------------
filetype plugin indent on

" Filetype specific configurations
augroup FileTypeSpecificConfigurations
    autocmd!
    " Wrap while typing only in prose, not in code (`textwidth` is for `gq`)
    autocmd FileType *          setlocal formatoptions-=t
    autocmd FileType gitcommit,mail,markdown,rst,text
        \ setlocal formatoptions+=t
    autocmd FileType c          setlocal textwidth=78 colorcolumn=78
        \ formatoptions+=t
    autocmd FileType netrw      setlocal bufhidden=delete
    autocmd FileType python     setlocal colorcolumn=72,80 formatoptions-=t
    autocmd FileType python     setlocal foldmethod=indent foldlevel=99
    autocmd FileType rst        setlocal textwidth=80 spell colorcolumn=80
    autocmd FileType vim        setlocal textwidth=0
augroup END

" Auto-update `Last updated on` date on save
augroup UpdateLastModified
    autocmd!
    autocmd BufWritePre * call s:UpdateLastUpdated()
augroup END

" Auto-delete all trailing whitespace(s) on save
augroup TrimWhitespace
    autocmd!
    autocmd BufWritePre * call s:TrimWhitespace()
augroup END

" Automatically `lcd` into the directory that the current file is in
augroup AutoChdir
    autocmd!
    autocmd BufEnter * call s:AutoChdir()
augroup END

" Apply custom highlights to every window
augroup CustomMatches
    autocmd!
    autocmd VimEnter,WinNew,WinEnter,BufWinEnter * call s:AddMatches()
augroup END

" Automatically remove git commit template line
augroup CommitMsgCleanup
    autocmd!
    autocmd FileType gitcommit
        \ autocmd BufWinEnter <buffer> call s:RemoveTemplateLine()
augroup END

" Open the quickfix window when `:grep` or `:make` found something
augroup QuickFixWindow
    autocmd!
    autocmd QuickFixCmdPost [^l]* cwindow
augroup END
