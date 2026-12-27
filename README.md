# vim-eye-con

English | [French](README.fr.md)

**Icons for files and folders, in plain ASCII.** `[lua]` `[md]` `[cfg]`
`[key]`, `+` and `-`: no special font to install, nothing that breaks on an old
terminal. For every Vim from 8.0 on.

![all the icons](assets/icons.png)

- **More than 400 extensions and file names**: languages, web, shells,
  settings, data, images, archives, keys, and names such as `Makefile`,
  `Dockerfile.dev` or `id_rsa`.
- **Scripts without extension too**: in a buffer, the file type of Vim is used.
- **Your own icons** for any extension, name or folder.
- **Made for other plugins**: a few fast functions to show the icons in a file
  explorer, a list, tabs or a status line.
- **No color of its own**: each family of files is linked to a standard group,
  so the colors are those of your color scheme.
- **Works with [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)**: the
  options show up in `:Tuner`. It is not needed.
- Tested on Vim 8.0.0000 and on Vim 9.

## Screenshots

| Filtering the list | The icon in the status line |
| --- | --- |
| ![filter](assets/filter.png) | ![status line](assets/statusline.png) |

| The options in vim-tuner | Vim 8.0.0000 without any color scheme |
| --- | --- |
| ![tuner](assets/tuner.png) | ![Vim 8.0](assets/vim80.png) |

## Installation

The repository follows the standard plugin layout, so any method works.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-eye-con.git
```

Then run `:Helptags` once to build the help tags.

### Vim 8 native packages

No plugin manager needed (see `:help packages`):

```sh
mkdir -p ~/.vim/pack/plugins/start
cd ~/.vim/pack/plugins/start
git clone https://github.com/Alexiisgrd/vim-eye-con.git
vim -u NONE -c 'helptags vim-eye-con/doc' -c q
```

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'Alexiisgrd/vim-eye-con'
```

Then `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-eye-con'
```

Then `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-eye-con')
```

Then `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-eye-con')
```

Then `:call dein#install()`.

### Manually

Copy `plugin/`, `autoload/` and `doc/` into `~/.vim/` (or `vimfiles\` on
Windows), then run `:helptags ~/.vim/doc`.

## Usage

| Command | Action |
| --- | --- |
| `:EyeCon` | show all the icons; type to filter, `<Esc>` quits |
| `:EyeCon main.rs` | show the icon of a file |

The plugin gives the icons, it does not change your windows. To see the icon of
the file in the status line:

```vim
set laststatus=2
set statusline=%{eyecon#statusline()}\ %f\ %m%=%l:%c
```

## In your own plugin

```vim
" The icon when vim-eye-con is there, nothing otherwise.
let icon = get(g:, 'loaded_eyecon', 0) ? eyecon#file(name) . ' ' : ''
```

| Function | Result |
| --- | --- |
| `eyecon#file('init.lua')` | `[lua]` |
| `eyecon#group('init.lua')` | `EyeConCode`, the highlight group |
| `eyecon#info('init.lua')` | a dictionary: `text`, `label`, `family`, `group` |
| `eyecon#folder('src', 0)` | `+`, or `-` when the second argument is 1 |
| `eyecon#buffer('%')` | the icon of a buffer, from its name or its file type |
| `eyecon#pad(icon)` | the icon and the spaces that align a list |

The event `User EyeConChanged` tells that the options changed. Everything is
in `:help eyecon-functions`.

## Configuration

These are the defaults:

```vim
let g:eyecon_brackets = '[]'     " or '()', '<>', '{}', 'none'
let g:eyecon_closed = '+'        " a closed folder
let g:eyecon_open = '-'          " an open folder
let g:eyecon_folders = 0         " 1: the kind of the folders too, + [test]
let g:eyecon_unknown = 'file'    " files of no known type, '' for no icon
let g:eyecon_custom = {}         " your own icons
```

Your own icons, by extension, by name, or for a folder:

```vim
let g:eyecon_custom = {
      \ '.lua': 'moon',
      \ 'Makefile': 'mk',
      \ '.vault': ['safe', 'Key'],
      \ 'kitchen/': 'cook',
      \ }
```

## Running the tests

```sh
test/run.sh                 # with the vim in your PATH
test/run.sh /path/to/vim    # with another Vim, e.g. a Vim 8.0.0000 build
```

## License

MIT, see [LICENSE](LICENSE).
