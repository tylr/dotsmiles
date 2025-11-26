#!/usr/bin/env bash
# Verify host prerequisites for the desktop workflow.
set -euo pipefail

if [[ $# -lt 1 ]]; then
  printf 'usage: %s <ansible_dir>\n' "$(basename "$0")" >&2
  exit 1
fi

ANSIBLE_DIR="$(cd "$1" && pwd)"
WORKSPACE_ROOT="$(cd "${ANSIBLE_DIR}/.." && pwd)"
STATE_DIR="${WORKSPACE_ROOT}/dist/desktop"
MANIFEST_PATH="${STATE_DIR}/manifest.json"
REGISTRY_PATH="${STATE_DIR}/vms.json"

ok=()
warn=()
fail=()

check_cmd() {
  local cmd="$1"
  if command -v "${cmd}" >/dev/null 2>&1; then
    ok+=("command ${cmd}")
  else
    fail+=("missing command ${cmd}")
  fi
}

check_cmd ansible-playbook
check_cmd prlctl
check_cmd xorriso
check_cmd jq
check_cmd nc
check_cmd ssh

if command -v prlctl >/dev/null 2>&1; then
  if prlctl status >/dev/null 2>&1; then
    ok+=("Parallels Desktop service reachable")
  else
    warn+=("unable to query Parallels service; ensure Parallels Desktop is running")
  fi
fi

if [[ -f "${MANIFEST_PATH}" ]]; then
  ok+=("desktop build manifest present")
else
  warn+=("desktop build manifest missing; run `just desktop build`")
fi

if [[ -f "${REGISTRY_PATH}" ]]; then
  vm_count="$(jq -r '.vms | length // 0' "${REGISTRY_PATH}")"
  ok+=("VM registry found (${vm_count} entries)")
else
  warn+=("VM registry not created yet; run 'just desktop create <name>'")
fi

ssh_key_detected="no"
for key in "${DESKTOP_SSH_KEY_PATH:-}" "${HOME}/.ssh/id_ed25519" "${HOME}/.ssh/id_rsa"; do
  if [[ -n "${key}" && -f "${key}" ]]; then
    ssh_key_detected="yes (${key})"
    break
  fi
done
if [[ "${ssh_key_detected}" == no ]]; then
  warn+=("no SSH private key detected; generate one or set DESKTOP_SSH_KEY_PATH")
else
  ok+=("SSH private key detected ${ssh_key_detected}")
fi

printf 'Desktop doctor results:\n'
for entry in "${ok[@]}"; do
  printf '  [OK]   %s\n' "${entry}"
done
if (( ${#warn[@]} > 0 )); then
  for entry in "${warn[@]}"; do
    printf '  [WARN] %s\n' "${entry}"
  done
fi
if (( ${#fail[@]} > 0 )); then
  for entry in "${fail[@]}"; do
    printf '  [FAIL] %s\n' "${entry}"
  done
fi

if [[ ${#fail[@]} -gt 0 ]]; then
  exit 1
fi

