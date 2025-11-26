#!/usr/bin/env bash
# Verify that a desktop VM has all required tools installed (matching Docker container)
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

pass() { echo -e "${GREEN}✓${NC} $1"; }
fail() { echo -e "${RED}✗${NC} $1"; FAILED=1; }
warn() { echo -e "${YELLOW}⚠${NC} $1"; }
info() { echo -e "${BLUE}→${NC} $1"; }

FAILED=0

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <vm-ip-or-hostname> [ssh-user]"
  echo "Example: $0 10.211.55.21 tyler"
  exit 1
fi

HOST="$1"
USER="${2:-tyler}"
SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=10 -o BatchMode=yes"

echo ""
echo "=============================================="
echo " Desktop VM Verification: ${USER}@${HOST}"
echo "=============================================="
echo ""

# Test SSH connectivity
info "Testing SSH connectivity..."
if ! ssh ${SSH_OPTS} "${USER}@${HOST}" "echo 'SSH OK'" >/dev/null 2>&1; then
  fail "Cannot connect via SSH to ${USER}@${HOST}"
  echo ""
  echo "Try: ssh ${USER}@${HOST}"
  exit 1
fi
pass "SSH connectivity"

# Remote command helper
remote() {
  ssh ${SSH_OPTS} "${USER}@${HOST}" "$@" 2>/dev/null
}

# Check command exists
check_cmd() {
  local cmd="$1"
  local desc="${2:-$1}"
  if remote "command -v ${cmd}" >/dev/null 2>&1; then
    pass "${desc}"
  else
    fail "${desc} (${cmd} not found)"
  fi
}

# Check file exists
check_file() {
  local path="$1"
  local desc="${2:-$1}"
  if remote "test -e ${path}"; then
    pass "${desc}"
  else
    fail "${desc} (${path} not found)"
  fi
}

# Check directory exists
check_dir() {
  local path="$1"
  local desc="${2:-$1}"
  if remote "test -d ${path}"; then
    pass "${desc}"
  else
    fail "${desc} (${path} not found)"
  fi
}

echo "--- Shell Environment ---"
check_cmd "zsh" "Zsh shell"
check_dir "/home/${USER}/.oh-my-zsh" "Oh My Zsh installed"
check_dir "/home/${USER}/.oh-my-zsh/custom/themes/powerlevel10k" "Powerlevel10k theme"
check_dir "/home/${USER}/.oh-my-zsh/custom/plugins/zsh-autosuggestions" "zsh-autosuggestions plugin"
check_dir "/home/${USER}/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting" "zsh-syntax-highlighting plugin"
check_dir "/home/${USER}/.oh-my-zsh/custom/plugins/zsh-history-substring-search" "zsh-history-substring-search plugin"
check_file "/home/${USER}/.zshrc" ".zshrc config"
check_file "/home/${USER}/.p10k.zsh" ".p10k.zsh config"

echo ""
echo "--- Core Development Tools ---"
check_cmd "git" "Git"
check_cmd "git-lfs" "Git LFS"
check_cmd "tmux" "Tmux"
check_cmd "curl" "Curl"
check_cmd "wget" "Wget"
check_cmd "rsync" "Rsync"
check_cmd "ssh" "SSH client"

echo ""
echo "--- Editors ---"
check_cmd "nvim" "Neovim"
check_dir "/home/${USER}/.config/nvim" "Neovim config"
if remote "test -d /home/${USER}/.local/share/nvim/lazy"; then
  pass "Neovim plugins (lazy.nvim)"
else
  warn "Neovim plugins not yet installed (run nvim to trigger)"
fi

echo ""
echo "--- Modern CLI Tools ---"
check_cmd "htop" "htop"
check_cmd "rg" "ripgrep (rg)"
check_cmd "fdfind" "fd-find"
check_cmd "batcat" "bat"
check_cmd "jq" "jq"
check_cmd "fzf" "fzf"
check_cmd "zoxide" "zoxide"
check_cmd "tree" "tree"
check_cmd "eza" "eza (modern ls)"

echo ""
echo "--- Programming Languages ---"
check_cmd "python3" "Python 3"
check_cmd "pip3" "pip3"
check_cmd "node" "Node.js"
check_cmd "npm" "npm"

echo ""
echo "--- Cloud CLIs ---"
check_cmd "gcloud" "Google Cloud CLI"
check_cmd "aws" "AWS CLI v2"

echo ""
echo "--- Container Tools ---"
check_cmd "docker" "Docker"

echo ""
echo "--- Terminal & Fonts ---"
check_cmd "alacritty" "Alacritty terminal"
check_file "/home/${USER}/.config/alacritty/alacritty.toml" "Alacritty config"

echo ""
echo "--- Workspace ---"
check_dir "/home/${USER}/workspace" "Workspace mount point"
if remote "mountpoint -q /home/${USER}/workspace" 2>/dev/null; then
  pass "Workspace is mounted"
else
  warn "Workspace not mounted (may need Parallels Tools or reboot)"
fi

echo ""
echo "--- Services ---"
if remote "systemctl is-active ssh" | grep -q "active"; then
  pass "SSH service running"
else
  fail "SSH service not running"
fi

if remote "systemctl is-active docker" 2>/dev/null | grep -q "active"; then
  pass "Docker service running"
else
  warn "Docker service not running (may need first start)"
fi

echo ""
echo "=============================================="
if [[ $FAILED -eq 0 ]]; then
  echo -e "${GREEN}All checks passed!${NC}"
  echo ""
  echo "Your VM matches the Docker container experience."
  echo "Connect with: ssh ${USER}@${HOST}"
  echo "Or open Alacritty in the VM GUI."
else
  echo -e "${RED}Some checks failed.${NC}"
  echo ""
  echo "Run 'just desktop update' to fix missing components."
fi
echo "=============================================="
echo ""

exit $FAILED

