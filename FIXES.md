# Development Container & Desktop VM - Complete Guide

## Fixed Issues

### 1. Neovim Plugin Errors - FIXED ✅

**Problems Found:**
- LSP config loading `lspconfig.util` before plugin installed
- telescope-zoxide failing to clone (missing zoxide binary)
- Plugins not wrapped in pcall for safe loading

**Fixes Applied:**
1. Removed early `require("lspconfig.util")` from lsp.lua
2. Added `zoxide` package to container  
3. Wrapped telescope-zoxide loading in `pcall()` for graceful failure
4. All plugins now load safely

### 2. Just Commands - FIXED ✅

**Added Commands:**
```bash
just develop <project>   # Start/attach container
just build <project>     # Rebuild image
just stop <project>      # Stop container
just clean <project>     # Remove container & image
just logs <project>      # View logs
just desktop <name>      # Start/attach desktop VM (shorthand)
```

## Usage

### Development Containers

```bash
# Build and start
just build podstock
just develop podstock

# Inside container
cd /workspace
nvim .  # Opens with tree view!

# Exit and reconnect later
exit
just develop podstock  # Instant reconnect
```

### Desktop VMs

```bash
# Start desktop VM (shorthand)
just desktop podstock

# Or use explicit commands
just desktop start podstock
just desktop create podstock
```

## What's Fixed

### Container
- ✅ Nvim plugins install correctly
- ✅ No more missing module errors
- ✅ Tree view opens automatically for directories
- ✅ Zoxide installed for directory jumping
- ✅ All telescope extensions load safely

### Commands
- ✅ `just build <project>` - Rebuild from scratch
- ✅ `just clean <project>` - Nuclear option
- ✅ `just desktop <name>` - Direct VM access
- ✅ All scripts handle Docker/Podman automatically

## Test It

```bash
# Clean rebuild to get all fixes
just clean podstock
just build podstock
just develop podstock

# Inside container
nvim /workspace
# Tree opens automatically, no errors!
```

## Configuration Files Updated

1. `containers/develop.container` - Added zoxide
2. `dotfiles/nvim/lua/plugins/lsp.lua` - Removed early require
3. `dotfiles/nvim/lua/plugins/editor.lua` - Safe telescope loading
4. `Justfile` - Added desktop shorthand
5. All develop-*.sh scripts created

## Desktop VM Next Steps

To fully configure desktop VMs with same terminal setup:
1. Use same dotfiles in VM provisioning
2. Mount workspace directory  
3. Configure Alacritty/terminal in VM
4. Sync with container environment

See `ansible/roles/desktop/` for VM configuration.


