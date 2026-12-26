" autoload/eyecon/icons.vim - the icons that come with the plugin
"
" For each family, 'label: keys'. A key that starts with a dot is an
" extension, or the full name of a hidden file; the others are full names.
" Everything is in lower case. Labels have four characters at most.

let s:save_cpo = &cpo
set cpo&vim

let s:files = {}
let s:files.Doc = [
      \ 'md: .md .markdown .mdown .mkd .mdx .rmd .qmd', 'txt: .txt .text', 'rst: .rst',
      \ 'adoc: .adoc .asciidoc', 'org: .org', 'tex: .tex .sty .cls .bib .ltx', 'pdf: .pdf .ps .eps',
      \ 'doc: .doc .docx .odt .rtf .pages .epub', 'xls: .xls .xlsx .ods .numbers',
      \ 'ppt: .ppt .pptx .odp .key-presentation', 'man: .man .mdoc',
      \ 'lic: license licence copying unlicense', 'read: readme',
      \ 'log: .log changelog changes history news', 'todo: todo .todo', 'auth: authors contributors maintainers']
let s:files.Code = [
      \ 'c: .c', 'h: .h .hh .hpp .hxx .inl', 'c++: .cpp .cc .cxx .c++ .ino', 'c#: .cs .csx',
      \ 'objc: .m .mm', 'rs: .rs', 'go: .go', 'zig: .zig', 'd: .d', 'nim: .nim .nims', 'v: .v',
      \ 'asm: .asm .s', 'java: .java .jsp', 'kt: .kt .kts', 'scal: .scala .sc', 'grov: .groovy .gradle',
      \ 'clj: .clj .cljs .cljc .edn', 'swft: .swift', 'dart: .dart',
      \ 'py: .py .pyi .pyw .pyx', 'ipy: .ipynb', 'rb: .rb .gemspec .rake rakefile gemfile',
      \ 'pl: .pl .pm .t', 'php: .php .phtml', 'lua: .lua .luau .rockspec', 'vim: .vim .vimrc .gvimrc vimrc gvimrc _vimrc .nvimrc',
      \ 'r: .r .rprofile', 'jl: .jl', 'ex: .ex .exs', 'erl: .erl .hrl', 'hs: .hs .lhs .cabal',
      \ 'ml: .ml .mli', 'fs: .fs .fsi .fsx', 'elm: .elm', 'lisp: .lisp .lsp .cl .el .scm .ss .rkt .fnl',
      \ 'pas: .pas .pp', 'f90: .f .f77 .f90 .f95', 'ada: .adb .ads', 'cob: .cob .cbl', 'tcl: .tcl',
      \ 'sol: .sol', 'cr: .cr', 'gd: .gd', 'glsl: .glsl .vert .frag .hlsl .wgsl .metal', 'wat: .wat .wast',
      \ 'pup: .puppet', 'nix: .nix', 'diff: .diff .patch .rej']
let s:files.Web = [
      \ 'html: .html .htm .xhtml', 'css: .css', 'sass: .scss .sass', 'less: .less', 'styl: .styl',
      \ 'js: .js .mjs .cjs', 'jsx: .jsx', 'ts: .ts .mts .cts', 'tsx: .tsx', 'vue: .vue',
      \ 'svlt: .svelte', 'astr: .astro', 'wasm: .wasm', 'gql: .graphql .gql',
      \ 'tmpl: .hbs .handlebars .mustache .twig .jinja .jinja2 .j2 .ejs .erb .liquid .pug .haml .slim .tmpl .tpl',
      \ 'npm: package.json .npmrc .npmignore', 'http: .http .rest', 'map: .map']
let s:files.Shell = [
      \ 'sh: .sh .ksh .dash .profile', 'bash: .bash .bashrc .bash_profile .bash_aliases .bash_history .bash_logout',
      \ 'zsh: .zsh .zshrc .zshenv .zprofile .zsh_history', 'fish: .fish', 'csh: .csh .tcsh .cshrc',
      \ 'ps1: .ps1 .psm1 .psd1', 'bat: .bat .cmd', 'awk: .awk', 'sed: .sed']
let s:files.Config = [
      \ 'cfg: .cfg .conf .config .cnf .ini .rc .properties .prefs .editorconfig .inputrc .tmux.conf .eslintrc .prettierrc .babelrc .curlrc .wgetrc',
      \ 'toml: .toml', 'yaml: .yaml .yml', 'env: .env .envrc', 'tf: .tf .tfvars .hcl .tfstate', 'plst: .plist',
      \ 'make: makefile gnumakefile .mk .mak .cmake cmakelists.txt justfile meson.build',
      \ 'dock: dockerfile containerfile docker-compose.yml docker-compose.yaml compose.yml compose.yaml .dockerignore .dockerfile',
      \ 'ci: jenkinsfile .gitlab-ci.yml .travis.yml', 'desk: .desktop .service .timer .socket',
      \ 'sln: .sln .csproj .vcxproj .fsproj .xcconfig .pbxproj']
let s:files.Data = [
      \ 'json: .json .jsonc .json5 .jsonl .ndjson .geojson .webmanifest', 'xml: .xml .xsd .xsl .xslt .dtd .rss .atom',
      \ 'csv: .csv .tsv', 'sql: .sql .psql .mysql', 'db: .db .sqlite .sqlite3 .mdb .rdb',
      \ 'pb: .proto', 'bin: .bin .dat .hex .o .a .obj .pyc .class', 'npy: .npy .npz .parquet .h5',
      \ 'lock: .lock package-lock.json yarn.lock pnpm-lock.yaml cargo.lock gemfile.lock poetry.lock composer.lock go.sum']
let s:files.Media = [
      \ 'img: .png .jpg .jpeg .gif .bmp .webp .tif .tiff .ico .icns .heic .avif .raw',
      \ 'svg: .svg', 'art: .psd .ai .xcf .sketch .fig .kra .blend .stl .fbx',
      \ 'snd: .mp3 .wav .flac .ogg .oga .m4a .aac .opus .mid .midi .aiff',
      \ 'vid: .mp4 .mkv .avi .mov .webm .wmv .flv .m4v .mpg .mpeg', 'sub: .srt .vtt .ass',
      \ 'font: .ttf .otf .woff .woff2 .eot .bdf .pcf']
let s:files.Archive = [
      \ 'zip: .zip .7z .rar .xz .gz .bz2 .zst .lz4 .lzma .z', 'tar: .tar .tgz .txz .tbz .tar.gz .tar.xz .tar.bz2 .tar.zst',
      \ 'pkg: .deb .rpm .apk .dmg .pkg .msi .snap .flatpak .appimage .whl .gem .crate', 'jar: .jar .war .ear',
      \ 'iso: .iso .img .vdi .vmdk .qcow2', 'exe: .exe .dll .so .dylib .com .app .out',
      \ 'bak: .bak .old .orig .tmp .swp .swo .un~']
let s:files.Key = [
      \ 'key: .key .pem .ppk .p12 .pfx .jks .keystore .kdbx .gpg .pgp .asc .age .sig id_rsa id_dsa id_ecdsa id_ed25519 .netrc .pgpass .htpasswd',
      \ 'cert: .crt .cer .der .csr .pub', 'ssh: authorized_keys known_hosts ssh_config sshd_config']
let s:files.Git = [
      \ 'git: .gitignore .gitattributes .gitmodules .gitconfig .gitkeep .mailmap .git-blame-ignore-revs commit_editmsg merge_msg git-rebase-todo']

" Names that go on: Dockerfile.dev, LICENSE-MIT, .env.local, README.fr
let s:starts = [
      \ ['^\%(license\|licence\|copying\)[-._]', 'lic', 'Doc'],
      \ ['^\%(docker\|container\)file[-._]', 'dock', 'Config'],
      \ ['^makefile[-._]', 'make', 'Config'],
      \ ['^\.env[-._]', 'env', 'Config'],
      \ ['^readme[-._]\a\a$', 'read', 'Doc'],
      \ ]

" Vim file types whose name is not an extension listed above.
let s:types = {'python': '.py', 'ruby': '.rb', 'perl': '.pl', 'markdown': '.md', 'javascript': '.js',
      \ 'javascriptreact': '.jsx', 'typescript': '.ts', 'typescriptreact': '.tsx', 'rust': '.rs',
      \ 'haskell': '.hs', 'cs': '.cs', 'text': '.txt', 'make': 'makefile', 'cmake': '.cmake', 'dockerfile': 'dockerfile',
      \ 'gitcommit': '.gitignore', 'gitrebase': '.gitignore', 'gitconfig': '.gitconfig', 'dosini': '.ini',
      \ 'conf': '.conf', 'jproperties': '.properties', 'elixir': '.ex', 'erlang': '.erl', 'ocaml': '.ml',
      \ 'fsharp': '.fs', 'kotlin': '.kt', 'julia': '.jl', 'scheme': '.scm', 'clojure': '.clj', 'puppet': '.puppet',
      \ 'terraform': '.tf', 'plaintex': '.tex', 'nroff': '.man', 'objc': '.m', 'fortran': '.f90',
      \ 'sshconfig': 'ssh_config', 'dosbatch': '.bat', 'groovy': '.groovy', 'crontab': '.cfg', 'lisp': '.lisp'}

let s:folders = {}
let s:folders.Git = ['git: .git .github .gitlab']
let s:folders.Code = ['src: src source sources lib libs include app', 'bin: bin sbin cmd', 'scr: scripts script tools']
let s:folders.Doc = ['doc: doc docs documentation man', 'test: test tests spec specs __tests__ testdata']
let s:folders.Config = ['cfg: config conf .config etc .vscode .idea .vim .circleci']
let s:folders.Data = ['dep: node_modules vendor third_party bower_components .venv venv', 'data: data db database migrations']
let s:folders.Archive = ['out: build dist target out .cache __pycache__ tmp temp']
let s:folders.Media = ['img: assets images img icons pictures media', 'font: fonts']
let s:folders.Key = ['key: .ssh .gnupg certs keys secrets']

" {key: [label, family]} from one of the tables above.
function! s:index(table) abort
  let found = {}
  for [family, rows] in items(a:table)
    for row in rows
      let label = matchstr(row, '^[^:]*')
      for key in split(row[strlen(label) + 1 :])
        let found[key] = [label, family]
      endfor
    endfor
  endfor
  return found
endfunction

let s:file_index = s:index(s:files)
let s:folder_index = s:index(s:folders)

function! eyecon#icons#files() abort
  return s:file_index
endfunction

function! eyecon#icons#folders() abort
  return s:folder_index
endfunction

function! eyecon#icons#starts() abort
  return s:starts
endfunction

" The key for a Vim file type: '.py' for python, '.<type>' by default.
function! eyecon#icons#type(filetype) abort
  return get(s:types, a:filetype, '.' . a:filetype)
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
