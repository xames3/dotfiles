" =============================================================================
" Python syntax additions for the Lottie colorscheme
" =============================================================================
"
" Author: Akshay Mestry <xa@mes3.dev>
" Created on: 19 August, 2026
" Last updated on: 25 October, 2026
"
" Vim's bundled Python syntax has no group for brackets, assignment or builtin
" types, so they are added here and coloured by `colors/lottie.vim`.

" Brackets, colons and commas, the `=` of (augmented) assignment, attributes
" (`t.TypeVar`, but not the dotted path after `from`/`import`, which is matched
" first, so nothing is made of the dots in it), the `@` matrix-multiply operator
" (a decorator `@` starts the line and stays `pythonDecorator`) and builtin
" types, which are defined after `pythonBuiltin`.
syntax match   pythonDelimiter  /[()\[\]{}:,]/
syntax match   pythonAssign     /[=!<>]\@<!=[=]\@!/
syntax match   pythonAttribute  /\.\@<=\h\w*/
syntax match   pythonImportPath /\%(^\s*\%(from\|import\)\s\+\)\@<=[A-Za-z0-9_.]\+/
syntax match   pythonMatMul     /\%(^\s*\)\@<!@/
syntax keyword pythonBuiltinType
    \ bool bytearray bytes complex dict float frozenset int list object set str
    \ tuple type

" The bundled syntax force-links these to `Function` (`hi! def link`), so they
" have to be re-linked here to be coloured as constants.
hi! link pythonBoolean   Constant
hi! link pythonConstant  Constant
