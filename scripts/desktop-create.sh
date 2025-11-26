#!/usr/bin/env bash
# Create a Parallels VM for the given project using the latest desktop ISO.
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
MANIFEST_PATH="${STATE_DIR}/manifest.json"
REGISTRY_PATH="${STATE_DIR}/vms.json"
VMS_DIR="${STATE_DIR}/vms"

for cmd in prlctl nc ssh-keyscan jq; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    printf 'error: required command "%s" not found in PATH.\n' "${cmd}" >&2
    exit 1
  fi
done

if [[ ! -f "${MANIFEST_PATH}" ]]; then
  printf 'error: no desktop build manifest found. Run `just desktop build` first.\n' >&2
  exit 1
fi

AUTOINSTALL_ISO="$(jq -er '.autoinstall.path // empty' "${MANIFEST_PATH}")"
BUILD_ID="$(jq -r '.build_id' "${MANIFEST_PATH}")"
PRIVATE_KEY_PATH="$(jq -r '.local_private_key_path // empty' "${MANIFEST_PATH}")"

if [[ -z "${AUTOINSTALL_ISO}" || ! -f "${AUTOINSTALL_ISO}" ]]; then
  printf 'error: autoinstall ISO not found. Run `just desktop build` first.\n' >&2
  exit 1
fi

mkdir -p "${VMS_DIR}"

VM_NAME="desktop-${PROJECT}"
BUNDLE_PATH="${VMS_DIR}/${VM_NAME}.pvm"

if prlctl list --all --output name | grep -qx "${VM_NAME}"; then
  printf 'error: a VM named %s already exists.\n' "${VM_NAME}" >&2
  exit 1
fi

if [[ -f "${REGISTRY_PATH}" ]]; then
  if jq -e --arg project "${PROJECT}" '.vms[]? | select((.project==$project) or (.name==$project))' "${REGISTRY_PATH}" >/dev/null 2>&1; then
    printf 'error: registry already contains project %s.\n' "${PROJECT}" >&2
    exit 1
  fi
fi

find_available_port() {
  local port=${DESKTOP_PORT_BASE:-22220}
  local used_ports_str=""
  if [[ -f "${REGISTRY_PATH}" ]]; then
    while IFS= read -r used; do
      [[ -z "${used}" ]] && continue
      used_ports_str+=" ${used} "
    done < <(jq -r '.vms[]? | select(.ssh_port != null) | .ssh_port' "${REGISTRY_PATH}")
  fi
  while nc -z 127.0.0.1 "${port}" >/dev/null 2>&1 || [[ "${used_ports_str}" == *" ${port} "* ]]; do
    port=$((port + 1))
  done
  printf '%s\n' "${port}"
}

SSH_PORT="$(find_available_port)"
CREATED_AT="$(date -u +%Y%m%d%H%M%SZ)"

printf 'Creating Parallels VM %s (bundle %s)...\n' "${VM_NAME}" "${BUNDLE_PATH}"
prlctl create "${VM_NAME}" --distribution ubuntu --dst "${VMS_DIR}" >/dev/null
registry_upsert "${REGISTRY_PATH}" "${PROJECT}" "${VM_NAME}" "${BUNDLE_PATH}" "${SSH_PORT}" "tyler" "${CREATED_AT}" "${CREATED_AT}" "${BUILD_ID}" ""

printf 'Configuring hardware defaults...\n'
prlctl set "${VM_NAME}" --cpus "${DESKTOP_CPUS:-4}" --memsize "${DESKTOP_MEMORY_MB:-8192}" >/dev/null
prlctl set "${VM_NAME}" --device-set cdrom0 --image "${AUTOINSTALL_ISO}" --connect >/dev/null
prlctl set "${VM_NAME}" --device-set net0 --type shared >/dev/null
prlctl set "${VM_NAME}" --on-window-close keep-running >/dev/null || true

# Set up shared folder for workspace
WORKSPACE_HOST_PATH="${HOME}/Development/${PROJECT}"
mkdir -p "${WORKSPACE_HOST_PATH}"
printf 'Setting up shared folder: %s -> /home/tyler/workspace...\n' "${WORKSPACE_HOST_PATH}"
prlctl set "${VM_NAME}" --shf-host --name workspace --path "${WORKSPACE_HOST_PATH}" --mode rw >/dev/null || true

printf 'Starting autoinstall for %s...\n' "${VM_NAME}"
prlctl start "${VM_NAME}" >/dev/null

detect_guest_ip() {
  local vm_name="$1" attempts=180
  while (( attempts > 0 )); do
    local line ip
    line="$(prlctl list "${vm_name}" --info | grep 'IP Addresses:' || true)"
    if [[ -n "${line}" ]]; then
      ip="$(printf '%s\n' "${line}" | sed -e 's/.*IP Addresses: //; s/,.*//')"
      if [[ -n "${ip}" ]]; then
        printf '%s' "${ip}"
        return 0
      fi
    fi
    sleep 5
    (( attempts-- ))
  done
  return 1
}

wait_for_port() {
  local host="$1" port="$2" retries=180
  while (( retries > 0 )); do
    if nc -z "${host}" "${port}" >/dev/null 2>&1; then
      return 0
    fi
    sleep 5
    (( retries-- ))
  done
  return 1
}

GUEST_IP=""
printf 'Waiting for guest networking...\n'
if GUEST_IP="$(detect_guest_ip "${VM_NAME}")"; then
  printf 'Discovered guest IP: %s\n' "${GUEST_IP}"
  registry_upsert "${REGISTRY_PATH}" "${PROJECT}" "${VM_NAME}" "${BUNDLE_PATH}" "${SSH_PORT}" "tyler" "${CREATED_AT}" "${CREATED_AT}" "${BUILD_ID}" "${GUEST_IP}"
else
  printf 'WARNING: unable to determine guest IP address; continuing without registry update.\n'
fi

if [[ -n "${GUEST_IP}" ]]; then
  printf 'Waiting for SSH readiness on %s:22 (this can take several minutes)...\n' "${GUEST_IP}"
  if wait_for_port "${GUEST_IP}" 22; then
    ssh-keyscan -p 22 "${GUEST_IP}" >> "${HOME}/.ssh/known_hosts" 2>/dev/null || true
    if [[ -n "${PRIVATE_KEY_PATH}" && -f "${PRIVATE_KEY_PATH}" ]]; then
      printf 'Ensuring cloud-init has completed...\n'
      ssh_opts=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -i "${PRIVATE_KEY_PATH}" "tyler@${GUEST_IP}")
      ssh "${ssh_opts[@]}" 'sudo cloud-init status --wait >/dev/null 2>&1 && echo "cloud-init complete"' || true
    fi
  else
    printf 'WARNING: timed out waiting for SSH on %s:22. Check the Parallels console.\n' "${GUEST_IP}"
  fi
else
  printf 'WARNING: skipping SSH readiness checks because guest IP is unknown.\n'
fi

printf 'Detaching autoinstall ISO and switching boot order...\n'
prlctl set "${VM_NAME}" --device-set cdrom0 --disconnect >/dev/null || true
prlctl set "${VM_NAME}" --device-bootorder hdd0 >/dev/null

snapshot_name="baseline-${BUILD_ID:-$(date -u +%Y%m%d%H%M%SZ)}"
printf 'Taking baseline snapshot %s...\n' "${snapshot_name}"
prlctl snapshot "${VM_NAME}" --name "${snapshot_name}" --description "Baseline after autoinstall build ${BUILD_ID}" >/dev/null

FINISHED_AT="$(date -u +%Y%m%d%H%M%SZ)"
registry_upsert "${REGISTRY_PATH}" "${PROJECT}" "${VM_NAME}" "${BUNDLE_PATH}" "${SSH_PORT}" "tyler" "${CREATED_AT}" "${FINISHED_AT}" "${BUILD_ID}" "${GUEST_IP:-}"

open "${BUNDLE_PATH}" >/dev/null 2>&1 || true

if [[ -n "${GUEST_IP}" ]]; then
  printf 'VM %s ready. Connect via `ssh tyler@%s` (default password: tyler) or open Parallels UI.\n' "${PROJECT}" "${GUEST_IP}"
else
  printf 'VM %s ready. Open it in Parallels to complete setup (SSH address pending).\n' "${PROJECT}"
fi

