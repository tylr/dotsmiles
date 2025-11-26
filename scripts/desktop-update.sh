#!/usr/bin/env bash
# Update all managed Ubuntu Desktop VMs via Ansible.
set -euo pipefail

if [[ $# -lt 1 ]]; then
  printf 'usage: %s <ansible_dir> [extra-ansible-args...]\n' "$(basename "$0")" >&2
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
shift
WORKSPACE_ROOT="$(cd "${ANSIBLE_DIR}/.." && pwd)"
STATE_DIR="${WORKSPACE_ROOT}/dist/desktop"
REGISTRY_PATH="${STATE_DIR}/vms.json"
MANIFEST_PATH="${STATE_DIR}/manifest.json"
PLAYBOOK="${ANSIBLE_DIR}/playbooks/desktop-update.yml"

if [[ ! -f "${REGISTRY_PATH}" ]]; then
  printf 'error: no desktop VMs registered yet; run `just desktop create <name>` first.\n' >&2
  exit 1
fi

ensure_registry_file "${REGISTRY_PATH}"

if ! command -v jq >/dev/null 2>&1; then
  printf 'error: jq not found; run `just install` to install prerequisites.\n' >&2
  exit 1
fi

detect_private_key() {
  local key_path="${DESKTOP_SSH_KEY_PATH:-}"
  if [[ -z "${key_path}" && -f "${MANIFEST_PATH}" ]]; then
    key_path="$(jq -r '.local_private_key_path // empty' "${MANIFEST_PATH}")"
  fi

  if [[ -z "${key_path}" ]]; then
    for candidate in "${HOME}/.ssh/id_ed25519" "${HOME}/.ssh/id_rsa" "${HOME}/.ssh/id_ecdsa"; do
      if [[ -f "${candidate}" ]]; then
        key_path="${candidate}"
        break
      fi
    done
  fi

  if [[ -n "${key_path}" && -f "${key_path}" ]]; then
    printf '%s' "${key_path}"
  fi
}

PRIVATE_KEY="$(detect_private_key || true)"

VM_ROWS=()
while IFS= read -r line; do
  [[ -z "${line}" ]] && continue
  VM_ROWS+=("${line}")
done < <(jq -r '.vms[]? | [(.project // .name), .name, .vm_name, (.guest_ip // ""), (.ssh_port // ""), (.username // "tyler"), (.bundle_path // ""), (.build_id // "")] | @tsv' "${REGISTRY_PATH}")

if [[ ${#VM_ROWS[@]} -eq 0 ]]; then
  printf 'warning: VM registry is empty; nothing to update.\n' >&2
  exit 0
fi

timestamp="$(date -u +%Y%m%d%H%M%SZ)"
snapshot_prefix="pre-update-${timestamp}"

wait_for_port() {
  local host="$1" port="$2" retries=120
  while (( retries > 0 )); do
    if nc -z "${host}" "${port}" >/dev/null 2>&1; then
      return 0
    fi
    sleep 5
    (( retries-- ))
  done
  return 1
}

for row in "${VM_ROWS[@]}"; do
  IFS=$'\t' read -r project name vm_name guest_ip ssh_port username bundle build_id <<<"${row}"
  local_host="127.0.0.1"
  target_host="${guest_ip}"
  target_port="22"
  if [[ -z "${target_host}" ]]; then
    if [[ -z "${ssh_port}" ]]; then
      printf 'warning: VM %s is missing connection information; skipping\n' "${name}" >&2
      continue
    fi
    target_host="${local_host}"
    target_port="${ssh_port}"
  fi

  if ! command -v prlctl >/dev/null 2>&1; then
    printf 'error: prlctl command not found; install Parallels CLI tools.\n' >&2
    exit 1
  fi

  status="$(prlctl status "${vm_name}" 2>/dev/null | awk '{print $4}')"
  if [[ "${status}" != "running" ]]; then
    printf 'Starting VM %s (%s)...\n' "${name}" "${vm_name}"
    prlctl start "${vm_name}" >/dev/null
  fi

  printf 'Waiting for SSH on %s (%s:%s)...\n' "${name}" "${target_host}" "${target_port}"
  if ! wait_for_port "${target_host}" "${target_port}"; then
    printf 'error: timed out waiting for SSH on %s (%s:%s)\n' "${name}" "${target_host}" "${target_port}" >&2
    exit 1
  fi

  ssh-keyscan -p "${target_port}" "${target_host}" >> "${HOME}/.ssh/known_hosts" 2>/dev/null || true

  snapshot_name="${snapshot_prefix}"
  printf 'Taking snapshot %s for VM %s...\n' "${snapshot_name}" "${name}"
  prlctl snapshot "${vm_name}" --name "${snapshot_name}" --description "Automatic snapshot before just desktop update (${timestamp})" >/dev/null
done

inventory_file="$(mktemp -t desktop-update-inventory.XXXXXX)"
trap 'rm -f "${inventory_file}"' EXIT

{
  echo "[desktop_vms]"
  jq -r --arg key "${PRIVATE_KEY:-}" '
    .vms[]? |
      select((.guest_ip != null and (.guest_ip|length) > 0) or (.ssh_port != null)) |
      .ansible_host = (if (.guest_ip != null and (.guest_ip|length) > 0) then .guest_ip else "127.0.0.1" end) |
      .ansible_port = (if (.guest_ip != null and (.guest_ip|length) > 0) then 22 else (.ssh_port // 22) end) |
      [
        .name,
        "ansible_host=" + .ansible_host,
        "ansible_port=" + (.ansible_port|tostring),
        "ansible_user=" + (.username // "tyler"),
        "ansible_password=tyler",
        "ansible_become_password=tyler",
        "desktop_vm_name=" + (.vm_name // ""),
        "desktop_project=" + (.project // .name),
        "desktop_bundle_path=" + (.bundle_path // "")
      ] + (if $key != "" then ["ansible_ssh_private_key_file=" + $key] else [] end)
      | @tsv
  ' "${REGISTRY_PATH}" | sed -e 's/\t/ /g'
} > "${inventory_file}"

ANSIBLE_CONFIG="${ANSIBLE_DIR}/ansible.cfg" \
ANSIBLE_NOCOWS=1 \
WORKSPACE_ROOT="${WORKSPACE_ROOT}" \
ansible-playbook "${PLAYBOOK}" \
  -i "${inventory_file}" \
  "$@"

registry_tmp="$(mktemp "${TMPDIR:-/tmp}/desktop-registry-update.XXXXXX.json")"
jq --arg timestamp "${timestamp}" --arg snapshot "${snapshot_prefix}" '
  .vms = (.vms // []) |
  (.vms |= map(.last_update = $timestamp | .last_snapshot = $snapshot))
' "${REGISTRY_PATH}" > "${registry_tmp}"
mv "${registry_tmp}" "${REGISTRY_PATH}"

printf 'Desktop VMs updated successfully at %s.\n' "${timestamp}"

