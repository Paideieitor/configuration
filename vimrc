source $VIMRUNTIME/defaults.vim

colorscheme redish

" Move between windows
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Highlight all matching strings in the file
set hlsearch
" Remove highlights by pressing the Escape key
" BUG: The <Esc> key gets mapped here, but after keyboard input on a file it
" gets changed to <t_ýk>. This fix waits until insert mode is entered.
" "My" guess is that this is a Wayland related bug.
augroup EscFix
    autocmd!
    autocmd InsertEnter * call execute('nnoremap <silent> <Esc> :nohlsearch<CR><Esc>')
augroup END

augroup ExRelativeNumbers
    autocmd!
    autocmd FileType netrw setlocal relativenumber
augroup END
augroup ExAutoOpen
    autocmd!
    autocmd VimEnter * if argc() == 0 || (argc() == 1 && isdirectory(argv(0))) | Ex | endif
augroup END

" Keep a backup of a modified file (saved as ~<file_name>)
set backup
set backupdir=/tmp/
" Keep track of undo actions after closing a file
if has('persistent_undo')
    set undofile
    set undodir=/tmp/
endif

" Enable syntax highlighting
syntax on
" Add system headers to the search path
set path+=/usr/include
set path+=/usr/local/include

" New windows split to the right
set splitright
" Show the line number of the line the cursor is in
set number
" Show the number of lines from the line the cursor is in
set relativenumber

" Replace tabs by spaces
set tabstop=4
set shiftwidth=4
set expandtab

" Use system clipboard for copying and pasting
set clipboard=unnamedplus

" Custom status line
set laststatus=2
set statusline=%F%m%r%=%l:%c " <Full path><Modified flag><Read-only flag><Move to opposite><Current line>:<Current column>

augroup FormatingOptions
    autocmd!
    autocmd FileType * setlocal formatoptions-=r formatoptions-=o
augroup END

" --- LSP (Language Server Protocol) ---
if executable('clang')
    " pacman -S clang
    au User lsp_setup call lsp#register_server({
        \ 'name': 'clang',
        \ 'cmd': {server_info->['clangd',
        \ '--background-index',
        \ '--clang-tidy',
        \ '--completion-style=detailed',
        \ '--header-insertion=never']},
        \ 'allowlist': ['c', 'cpp'],
        \ })
endif

if executable('pylsp')
    " pip install python-lsp-server
    au User lsp_setup call lsp#register_server({
        \ 'name': 'pylsp',
        \ 'cmd': {server_info->['pylsp']},
        \ 'allowlist': ['python'],
        \ })
endif

function! s:on_lsp_buffer_enabled() abort
    setlocal omnifunc=lsp#complete
    " setlocal signcolumn=yes
    " if exists('+tagfunc') | setlocal tagfunc=lsp#tagfunc | endif
    nmap <buffer> gd <plug>(lsp-definition)
    " nmap <buffer> gs <plug>(lsp-document-symbol-search)
    " nmap <buffer> gS <plug>(lsp-workspace-symbol-search)
    nmap <buffer> gr <plug>(lsp-references)
    " nmap <buffer> gi <plug>(lsp-implementation)
    " nmap <buffer> gt <plug>(lsp-type-definition)
    " nmap <buffer> <leader>rn <plug>(lsp-rename)
    " nmap <buffer> [g <plug>(lsp-previous-diagnostic)
    " nmap <buffer> ]g <plug>(lsp-next-diagnostic)
    nmap <buffer> K <plug>(lsp-hover)
    " nnoremap <buffer> <expr><c-f> lsp#scroll(+4)
    " nnoremap <buffer> <expr><c-d> lsp#scroll(-4)

    " let g:lsp_format_sync_timeout = 1000
    " autocmd! BufWritePre *.rs,*.go call execute('LspDocumentFormatSync')

    " refer to doc to add more commands
endfunction

" Disable LSP-related mappings when no LSP is loaded
augroup lsp_install
    au!
    " call s:on_lsp_buffer_enabled only for languages that has the server registered.
    autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
augroup END

" Disable Warning and Error popups
let g:lsp_diagnostics_enabled = 0
