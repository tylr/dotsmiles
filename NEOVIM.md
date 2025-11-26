# Neovim Setup in Dev Container

## Changes Made

### 1. Container Dependencies
Added essential packages for Neovim plugins:
- `luarocks` - Lua package manager
- `gettext` - Required for some plugin builds

### 2. Pre-installed Plugins
The container now pre-installs all Neovim plugins during build:
- Lazy.nvim package manager
- All configured plugins (LSP, Treesitter, Neo-tree, etc.)
- This eliminates first-run errors and delays

### 3. Auto-Open Neo-tree
Neo-tree now automatically opens when you launch nvim with a directory:

```bash
nvim /workspace  # Neo-tree opens automatically
nvim .           # Neo-tree opens automatically
```

### 4. Enhanced Neo-tree Configuration
- Git status indicators
- Better file icons
- Vim-style navigation (h to close, l to open)
- Follow current file automatically
- Additional keybinding: `<leader>eg` for git status view

## Usage

### Opening Neovim

```bash
# In the container
cd /workspace
nvim .
# Tree view opens automatically on the left!
```

### Neo-tree Keybindings

| Key | Action |
|-----|--------|
| `<leader>ee` (Space ee) | Toggle tree on/off |
| `<leader>ef` (Space ef) | Reveal current file in tree |
| `<leader>eg` (Space eg) | Show git status in tree |
| `h` | Close folder/node |
| `l` or `Enter` | Open file/folder |
| `a` | Add new file/directory |
| `d` | Delete file/directory |
| `r` | Rename |
| `y` | Copy to clipboard |
| `x` | Cut to clipboard |
| `p` | Paste from clipboard |
| `R` | Refresh tree |
| `q` | Close tree |

### First Time Setup

The first time you rebuild the container, it will:
1. Install all nvim plugins automatically
2. Compile Treesitter parsers
3. Set up LSP servers (when you open files)

This means nvim will be fully functional immediately!

## Troubleshooting

If you still see plugin errors:

```bash
# Inside nvim
:Lazy sync
:TSUpdate
:checkhealth
```

## What's Included

All plugins from your config:
- **LSP**: Full language server support
- **Treesitter**: Syntax highlighting for 30+ languages
- **Neo-tree**: File explorer
- **Telescope**: Fuzzy finder
- **Git**: GitSigns, Lazygit integration
- **AI**: GitHub Copilot support
- **DAP**: Debug Adapter Protocol
- **And many more...**


