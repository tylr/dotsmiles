# Development Environment

Optimized Ubuntu-based development container with all essential tools.

## Features

- **Shell**: Zsh with Oh My Zsh and Powerlevel10k theme
- **Editor**: Neovim with full configuration
- **Cloud**: AWS CLI v2, Google Cloud SDK
- **AI**: OpenAI Codex CLI (npm-based)
- **Languages**: Node.js 22.x, Python 3
- **Tools**: git, git-lfs, ripgrep, fzf, bat, exa, jq, tmux, htop
- **Fonts**: Powerline fonts for beautiful terminal
- **SSH**: Key forwarding enabled

## Usage

### Start a Development Environment

```bash
just develop <project-name>
```

This command will:
1. Build the development container image (if needed)
2. Create/start a container named `dev-<project-name>`
3. Mount `~/Development/<project-name>` to `/workspace` in the container
4. Forward your SSH keys for git operations
5. Drop you into a fully-configured zsh shell

### Example

```bash
just develop myproject
```

This creates a container with:
- Name: `dev-myproject`
- Workspace: `~/Development/myproject` → `/workspace`
- SSH keys forwarded
- All tools pre-installed

### Managing Containers

**Attach to running container:**
```bash
just develop myproject  # Automatically attaches if already running
```

**Stop container:**
```bash
podman stop dev-myproject
# or
docker stop dev-myproject
```

**Remove container:**
```bash
podman rm dev-myproject
# or
docker rm dev-myproject
```

**Rebuild image:**
```bash
podman rmi dev-env:myproject
# or
docker rmi dev-env:myproject

# Then run develop again
just develop myproject
```

## Dotfiles

Dotfiles are synced from `dotfiles/` in this repository:

- `dotfiles/zsh/` - Zsh configuration, aliases, plugins
- `dotfiles/nvim/` - Neovim configuration

To update dotfiles in running containers, rebuild the image.

## Requirements

- Podman or Docker installed
- SSH agent running (for key forwarding)

## Customization

### Add More Tools

Edit `containers/develop.container` and rebuild:

```dockerfile
RUN apt-get install -y <your-package>
```

### Modify Zsh Config

Edit files in `dotfiles/zsh/`:
- `.zshrc` - Main config
- `.p10k.zsh` - Powerlevel10k theme
- `aliases.zsh` - Custom aliases
- `plugins.zsh` - Plugin settings

### Modify Nvim Config

Edit files in `dotfiles/nvim/`

## Troubleshooting

**Container won't start:**
```bash
# Check logs
podman logs dev-myproject
```

**SSH keys not working:**
```bash
# Ensure SSH agent is running
ssh-add -l
```

**Need to reset:**
```bash
# Remove container and image
podman rm -f dev-myproject
podman rmi dev-env:myproject

# Start fresh
just develop myproject
```

