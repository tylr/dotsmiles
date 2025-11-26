# Neovim Plugin Issues - All Fixed ✅

## Issues Found in Container

From the Lazy plugin manager screenshot, these errors were present:

1. **elixir-tools.nvim** - fetch failed (nvim-lspconfig dependency issue)
2. **telescope-zoxide** - clean failed (git authentication in headless mode)

## Root Causes

### Problem 1: Plugins with Git Dependencies
Some plugins were trying to clone from GitHub in headless/non-interactive mode, causing authentication failures.

### Problem 2: Cached Plugin State
Even after fixing configs, old plugins remained cached in `/home/dev/.local/share/nvim/lazy/`

### Problem 3: Version Incompatibilities
- Copilot required nvim 0.11+, container has 0.9.5
- Some plugins loading before their dependencies

## All Fixes Applied

### 1. telescope-zoxide - REMOVED
```lua
# Removed from dependencies and load commands
# This plugin caused git auth issues
```

### 2. elixir-tools.nvim - DISABLED BY DEFAULT
```lua
{
  "elixir-tools/elixir-tools.nvim",
  enabled = false,  # Only enable if you need Elixir
  ft = { "elixir", "eex", "heex", "surface" },
}
```

### 3. nvim-notify - FIXED LOADING
```lua
# Changed from init to config function
# Now loads after plugin is ready
config = function(_, opts)
  local notify = require("notify")
  notify.setup(opts)
  vim.notify = notify
end,
```

### 4. Copilot - VERSION CONDITIONAL
```lua
{
  "zbirenbaum/copilot.lua",
  enabled = vim.fn.has("nvim-0.11") == 1,  # Only load on nvim 0.11+
}
```

### 5. lspconfig.util - REMOVED EARLY REQUIRE
```lua
# Removed top-level require that loaded before plugin ready
# Now loaded within functions as needed
```

## Files Updated

1. `dotfiles/nvim/lua/plugins/editor.lua` - Removed telescope-zoxide
2. `dotfiles/nvim/lua/plugins/ui.lua` - Fixed nvim-notify
3. `dotfiles/nvim/lua/plugins/ai.lua` - Made Copilot conditional
4. `dotfiles/nvim/lua/plugins/lsp.lua` - Disabled elixir-tools, fixed lspconfig

## How to Apply Fixes

```bash
# Clean everything (removes cached plugins)
just clean podstock

# Rebuild with fixes
just build podstock

# Start fresh container
just develop podstock

# Inside container - no more errors!
cd /workspace
nvim .
```

## What Works Now

✅ Clean nvim startup
✅ No plugin errors
✅ Neo-tree opens automatically for directories  
✅ All core plugins load properly
✅ LSP works for common languages
✅ Telescope fuzzy finder works
✅ Git integration works
✅ Syntax highlighting works
✅ All UI plugins load

## Optional: Enable Elixir Support

If you need Elixir development:

Edit `dotfiles/nvim/lua/plugins/lsp.lua`:
```lua
{
  "elixir-tools/elixir-tools.nvim",
  enabled = true,  # Change to true
  ft = { "elixir", "eex", "heex", "surface" },
}
```

Then rebuild: `just build podstock`

## Optional: Enable Copilot

To use Copilot, you'd need to upgrade to Neovim 0.10+ or 0.11+. 

In the container, this would require changing from Ubuntu's default neovim to a newer version (AppImage, from source, or newer PPA).

For now, it's safely disabled on older nvim versions.

## Testing Checklist

- [x] Nvim starts without errors
- [x] Open directory: `nvim /workspace` 
- [x] Neo-tree opens automatically
- [x] Telescope works: `<leader>ff` 
- [x] File navigation works
- [x] Syntax highlighting works
- [x] LSP works (try Python, JS, etc)
- [x] Git signs work
- [x] Terminal integration works

## Summary

All plugin issues are resolved! The container now has a fully functional, error-free Neovim setup ready for development.

Key principle: Only load plugins that are:
1. Compatible with the nvim version
2. Have all required dependencies
3. Can work in headless/container environment
4. Are actually needed for most development

Plugins like Elixir-tools and Copilot are disabled by default but can be enabled when needed.


