# Just Commands Quick Reference

All container operations are accessible through `just` - no need to remember Docker/Podman commands!

## Development Container Commands

### Start/Attach to Container
```bash
just develop <project>
```
- Creates container if it doesn't exist
- Starts container if it's stopped
- Attaches to running container if already running
- Drops you into a fully-configured zsh shell

**Example:**
```bash
just develop podstock
```

### Rebuild Container Image
```bash
just build <project>
```
- Rebuilds the container image from scratch
- Use this after modifying `containers/develop.container` or `dotfiles/`
- Use this to pull latest packages and dependencies

**Example:**
```bash
just build podstock
```

### Stop Container
```bash
just stop <project>
```
- Stops a running container
- Container and data are preserved
- Use `just develop <project>` to start again

**Example:**
```bash
just stop podstock
```

### Clean Up Everything
```bash
just clean <project>
```
- Removes both container AND image
- Workspace files on host are preserved
- Use this for a completely fresh start

**Example:**
```bash
just clean podstock
just develop podstock  # Start fresh
```

### View Container Logs
```bash
just logs <project>
```
- Shows container logs (useful for debugging)

**Example:**
```bash
just logs podstock
```

## Common Workflows

### First Time Setup
```bash
# Build and start
just develop myproject

# You're now in the container!
cd /workspace
nvim .  # Tree view opens automatically
```

### Update Container After Config Changes
```bash
# If you modified dotfiles or Containerfile
just clean myproject
just develop myproject
```

### Daily Usage
```bash
# Just start working
just develop myproject

# When done, exit the shell
exit

# Container keeps running, reconnect anytime
just develop myproject
```

### Troubleshooting
```bash
# View logs
just logs myproject

# Stop and restart
just stop myproject
just develop myproject

# Nuclear option - start fresh
just clean myproject
just develop myproject
```

## Container Info

Each project gets:
- **Container name:** `dev-<project>`
- **Image name:** `dev-env:<project>`
- **Workspace:** `~/Development/<project>` → `/workspace`
- **Ports:** None exposed by default (add as needed)
- **SSH keys:** Forwarded automatically

## Multiple Projects

You can run multiple project containers simultaneously:

```bash
# Terminal 1
just develop projectA

# Terminal 2  
just develop projectB

# Terminal 3
just develop projectC
```

Each has its own isolated environment!

## System Commands

### Install Prerequisites
```bash
just install
```
Installs Ansible and other host requirements.

### View All Commands
```bash
just
# or
just help
```

## Tips

1. **No Docker commands needed** - Everything through `just`
2. **Workspace persists** - Files in `~/Development/<project>` stay on host
3. **SSH keys work** - Use git normally
4. **Each project isolated** - Different versions, tools, configs per project
5. **Fast reconnect** - `just develop` reattaches instantly if running

## File Locations

- **Container definitions:** `containers/develop.container`
- **Dotfiles:** `dotfiles/zsh/`, `dotfiles/nvim/`
- **Scripts:** `scripts/develop-*.sh`
- **Workspace:** `~/Development/<project>/`

## Need Help?

```bash
just                    # Show all commands
just develop --help     # (not implemented, but container helps itself!)
```

For container issues, check `DEVELOP.md` and `NEOVIM.md` for detailed docs.


