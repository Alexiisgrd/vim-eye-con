# vim-eye-con

[English](README.md) | Français

**Des icônes pour les fichiers et les dossiers, en ASCII simple.** `[lua]`
`[md]` `[cfg]` `[key]`, `+` et `-` : aucune police à installer, rien qui casse
sur un vieux terminal. Pour tous les Vim depuis 8.0.

![toutes les icônes](assets/icons.png)

- **Plus de 400 extensions et noms de fichiers** : langages, web, shells,
  réglages, données, images, archives, clés, et des noms comme `Makefile`,
  `Dockerfile.dev` ou `id_rsa`.
- **Les scripts sans extension aussi** : dans un tampon, le type de fichier de
  Vim est utilisé.
- **Vos propres icônes** pour n'importe quelle extension, nom ou dossier.
- **Fait pour les autres plugins** : quelques fonctions rapides pour montrer
  les icônes dans un explorateur de fichiers, une liste, des onglets ou une
  barre d'état.
- **Aucune couleur à lui** : chaque famille de fichiers est liée à un groupe
  standard, les couleurs sont donc celles de votre thème.
- **Marche avec [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)** : les
  options sont dans `:Tuner`. Il n'est pas nécessaire.
- Testé sur Vim 8.0.0000 et sur Vim 9.

## Captures d'écran

| Filtrer la liste | L'icône dans la barre d'état |
| --- | --- |
| ![filtre](assets/filter.png) | ![barre d'état](assets/statusline.png) |

| Les options dans vim-tuner | Vim 8.0.0000 sans aucun thème |
| --- | --- |
| ![tuner](assets/tuner.png) | ![Vim 8.0](assets/vim80.png) |

## Installation

Le dépôt suit l'organisation habituelle des plugins : toutes les méthodes
conviennent.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-eye-con.git
```

Lancez ensuite `:Helptags` une fois pour créer les index de l'aide.

### Paquets natifs de Vim 8

Aucun gestionnaire de plugins n'est nécessaire (voir `:help packages`) :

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

Puis `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-eye-con'
```

Puis `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-eye-con')
```

Puis `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-eye-con')
```

Puis `:call dein#install()`.

### À la main

Copiez `plugin/`, `autoload/` et `doc/` dans `~/.vim/` (ou `vimfiles\` sous
Windows), puis lancez `:helptags ~/.vim/doc`.

## Utilisation

| Commande | Action |
| --- | --- |
| `:EyeCon` | montrer toutes les icônes ; tapez pour filtrer, `<Esc>` quitte |
| `:EyeCon main.rs` | montrer l'icône d'un fichier |

Le plugin donne les icônes, il ne change pas vos fenêtres. Pour voir l'icône du
fichier dans la barre d'état :

```vim
set laststatus=2
set statusline=%{eyecon#statusline()}\ %f\ %m%=%l:%c
```

## Dans votre propre plugin

```vim
" L'icône quand vim-eye-con est là, rien sinon.
let icon = get(g:, 'loaded_eyecon', 0) ? eyecon#file(name) . ' ' : ''
```

| Fonction | Résultat |
| --- | --- |
| `eyecon#file('init.lua')` | `[lua]` |
| `eyecon#group('init.lua')` | `EyeConCode`, le groupe de coloration |
| `eyecon#info('init.lua')` | un dictionnaire : `text`, `label`, `family`, `group` |
| `eyecon#folder('src', 0)` | `+`, ou `-` quand le second argument vaut 1 |
| `eyecon#buffer('%')` | l'icône d'un tampon, d'après son nom ou son type |
| `eyecon#pad(icon)` | l'icône et les espaces qui alignent une liste |

L'événement `User EyeConChanged` signale que les options ont changé. Tout est
dans `:help eyecon-functions@fr`.

## Configuration

Les valeurs par défaut :

```vim
let g:eyecon_brackets = '[]'     " ou '()', '<>', '{}', 'none'
let g:eyecon_closed = '+'        " un dossier fermé
let g:eyecon_open = '-'          " un dossier ouvert
let g:eyecon_folders = 0         " 1 : le genre des dossiers aussi, + [test]
let g:eyecon_unknown = 'file'    " fichiers de type inconnu, '' : pas d'icône
let g:eyecon_custom = {}         " vos propres icônes
```

Vos propres icônes, par extension, par nom, ou pour un dossier :

```vim
let g:eyecon_custom = {
      \ '.lua': 'moon',
      \ 'Makefile': 'mk',
      \ '.vault': ['safe', 'Key'],
      \ 'kitchen/': 'cook',
      \ }
```

## Lancer les tests

```sh
test/run.sh                 # avec le vim de votre PATH
test/run.sh /path/to/vim    # avec un autre Vim, par exemple un Vim 8.0.0000
```

## Licence

MIT, voir [LICENSE](LICENSE).
