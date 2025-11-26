#!/usr/bin/env bash
# Start an existing Parallels desktop VM and open it in the UI.
set -euo pipefail

if [[ $# -lt 2 ]]; then
  printf 'usage: %s <ansible_dir> <project>\n' "$(basename "$0")" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ ! -f "${SCRIPT_DIR}/lib/registry.sh" ]]; then
  printf 'error: registry helper not found at %s/lib/registry.sh\n' "${SCRIPT_DIR}" >&2
  exit 1
fi
# shellcheck source=lib/registry.sh
source "${SCRIPT_DIR}/lib/registry.sh"

ANSIBLE_DIR="$(cd "$1" && pwd)"
PROJECT="$2"
WORKSPACE_ROOT="$(cd "${ANSIBLE_DIR}/.." && pwd)"
STATE_DIR="${WORKSPACE_ROOT}/dist/desktop"
REGISTRY_PATH="${STATE_DIR}/vms.json"
MANIFEST_PATH="${STATE_DIR}/manifest.json"
VM_NAME="desktop-${PROJECT}"

ensure_registry_file "${REGISTRY_PATH}"

if ! command -v jq >/dev/null 2>&1; then
  printf 'error: jq not found; run `just install` to install prerequisites.\n' >&2
  exit 1
fi

VM_INFO="$(jq -r --arg project "${PROJECT}" '
  .vms[]? | select((.project==$project) or (.name==$project)) |
  [ .vm_name, .bundle_path, (.ssh_port // ""), (.username // "tyler"), (.guest_ip // "") ] | @tsv
' "${REGISTRY_PATH}")"

if [[ -z "${VM_INFO}" ]]; then
  if prlctl list --all --output name | grep -qx "${VM_NAME}"; then
    printf 'Registry entry missing for %s; rebuilding from existing VM.\n' "${PROJECT}"
    guest_ip="$(prlctl list "${VM_NAME}" --info | grep 'IP Addresses:' | sed -e 's/.*IP Addresses: //; s/,.*//')"
    build_id="$(jq -r '.build_id // ""' "${MANIFEST_PATH}" 2>/dev/null || true)"
    [[ -z "${build_id}" ]] && build_id="manual-sync"
    now="$(date -u +%Y%m%d%H%M%SZ)"
    registry_upsert "${REGISTRY_PATH}" "${PROJECT}" "${VM_NAME}" "${STATE_DIR}/vms/${VM_NAME}.pvm" "" "tyler" "${now}" "${now}" "${build_id}" "${guest_ip:-}"
    VM_INFO="$(jq -r --arg project "${PROJECT}" '
      .vms[]? | select((.project==$project) or (.name==$project)) |
      [ .vm_name, .bundle_path, (.ssh_port // ""), (.username // "tyler"), (.guest_ip // "") ] | @tsv
    ' "${REGISTRY_PATH}")"
  fi
fi

if [[ -z "${VM_INFO}" ]]; then
  printf 'error: project %s not found in registry or Parallels. Run `just desktop create %s`.\n' "${PROJECT}" "${PROJECT}" >&2
  exit 1
fi

IFS=$'\t' read -r VM_NAME BUNDLE_PATH SSH_PORT USERNAME GUEST_IP <<<"${VM_INFO}"

if ! command -v prlctl >/dev/null 2>&1; then
  printf 'error: prlctl command not found; install Parallels Desktop CLI tools.\n' >&2
  exit 1
fi

status="$(prlctl status "${VM_NAME}" 2>/dev/null | awk '{print $4}')"
if [[ "${status}" != "running" ]]; then
  printf 'Starting VM %s...\n' "${VM_NAME}"
  prlctl start "${VM_NAME}" >/dev/null
else
  printf 'VM %s already running.\n' "${VM_NAME}"
fi

open "${BUNDLE_PATH}" >/dev/null 2>&1 || true

if [[ -n "${GUEST_IP}" ]]; then
  printf 'Connect via: ssh %s@%s\n' "${USERNAME}" "${GUEST_IP}"
elif [[ -n "${SSH_PORT}" ]]; then
  printf 'Connect via: ssh -p %s %s@127.0.0.1\n' "${SSH_PORT}" "${USERNAME}"
else
  printf 'SSH port not recorded; update registry if you need CLI access.\n'
fi

