#!/usr/bin/env bash
# Ensure host prerequisites for the Ansible-driven workflows.
set -euo pipefail

if [[ "${1:-}" == "" ]]; then
  printf 'usage: %s <ansible_dir>\n' "$(basename "$0")" >&2
  exit 1
fi

ANSIBLE_DIR="$(cd "$1" && pwd)"
REPO_ROOT="$(cd "${ANSIBLE_DIR}/.." && pwd)"

require_brew() {
  if ! command -v brew >/dev/null 2>&1; then
    cat <<'EOF' >&2
error: Homebrew is required.
Install via:
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
EOF
    exit 1
  fi
}

ensure_formula() {
  local formula="$1"
  if brew list --formula "$formula" >/dev/null 2>&1; then
    brew upgrade "$formula" || true
  else
    brew install "$formula"
  fi
}

ensure_cask() {
  local cask="$1"
  if brew list --cask "$cask" >/dev/null 2>&1; then
    brew upgrade --cask "$cask" || true
  else
    brew install --cask "$cask"
  fi
}

printf '[install] Verifying prerequisites...\n'
require_brew

printf '[install] Updating Homebrew...\n'
brew update

printf '[install] Ensuring core formulas...\n'
ensure_formula ansible
ensure_formula ansible-lint
ensure_formula rsync
ensure_formula xorriso
ensure_formula jq

printf '[install] Checking Parallels CLI tooling...\n'
if ! command -v prlctl >/dev/null 2>&1; then
  printf '  - prlctl not detected. Install Parallels Desktop and enable "Install command line tools" from Parallels Desktop > Preferences.\n'
else
  prlctl --version
fi

printf '\n[install] Summary:\n'
ansible --version | head -n1 || printf '  ansible not detected!\n'
ansible-lint --version 2>/dev/null | head -n1 || printf '  ansible-lint not detected!\n'

cat <<EOF

Workspace root: ${REPO_ROOT}
Ansible dir   : ${ANSIBLE_DIR}

Mac prerequisites satisfied. Proceed with \`just develop\` or \`just desktop\`.
EOF

