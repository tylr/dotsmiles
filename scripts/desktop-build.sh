#!/usr/bin/env bash
# Build or refresh the global Ubuntu Desktop ISO artefacts via Ansible.
set -euo pipefail

if [[ $# -lt 1 ]]; then
  printf 'usage: %s <ansible_dir> [extra-ansible-args...]\n' "$(basename "$0")" >&2
  exit 1
fi

ANSIBLE_DIR="$(cd "$1" && pwd)"
shift
PLAYBOOK="${ANSIBLE_DIR}/playbooks/desktop.yml"
WORKSPACE_ROOT="$(cd "${ANSIBLE_DIR}/.." && pwd)"

if ! command -v ansible-playbook >/dev/null 2>&1; then
  printf 'error: ansible-playbook not found; run `just install` first.\n' >&2
  exit 1
fi

detect_public_keys() {
  local -a keys=()

  if [[ -n "${DESKTOP_SSH_PUBLIC_KEY:-}" ]]; then
    while IFS= read -r line; do
      [[ -n "${line}" ]] && keys+=("${line}")
    done <<<"${DESKTOP_SSH_PUBLIC_KEY}"
  fi

  local private_path="${DESKTOP_SSH_PRIVATE_KEY_PATH:-}"
  local public_path="${DESKTOP_SSH_KEY_PATH:-}"

  if [[ -n "${public_path}" && "${public_path}" != *.pub ]]; then
    private_path="${public_path}"
    public_path="${public_path}.pub"
  elif [[ -n "${public_path}" && "${public_path}" == *.pub ]]; then
    private_path="${public_path%.pub}"
  fi

  if [[ -z "${private_path}" ]]; then
    for candidate in "${HOME}/.ssh/id_ed25519" "${HOME}/.ssh/id_rsa" "${HOME}/.ssh/id_ecdsa"; do
      if [[ -f "${candidate}" ]]; then
        private_path="${candidate}"
        public_path="${candidate}.pub"
        break
      fi
    done
  fi

  if [[ -n "${public_path}" && -f "${public_path}" ]]; then
    keys+=("$(<"${public_path}")")
  fi

  if [[ -n "${private_path}" && -f "${private_path}" ]]; then
    DESKTOP_SSH_PRIVATE_KEY_PATH="${private_path}"
  fi
  if [[ -n "${public_path}" && -f "${public_path}" ]]; then
    DESKTOP_SSH_PUBLIC_KEY_PATH="${public_path}"
  fi

  printf '%s\n' "${keys[@]+"${keys[@]}"}"
}

build_id="$(date -u +%Y%m%d%H%M%SZ)"
authorized_keys="$(detect_public_keys || true)"

escape_yaml() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

extra_vars_file="$(mktemp "${TMPDIR:-/tmp}/desktop-build-vars.XXXXXX.yml")"
trap 'rm -f "${extra_vars_file}"' EXIT

{
  printf 'desktop_build_id: "%s"\n' "$(escape_yaml "${build_id}")"
  if [[ -n "${authorized_keys}" ]]; then
    echo 'desktop_authorized_keys:'
    while IFS= read -r key; do
      [[ -z "${key}" ]] && continue
      printf '  - "%s"\n' "$(escape_yaml "${key}")"
    done <<< "${authorized_keys}"
  else
    echo 'desktop_authorized_keys: []'
  fi
  if [[ -n "${DESKTOP_SSH_PRIVATE_KEY_PATH:-}" ]]; then
    printf 'desktop_local_private_key: "%s"\n' "$(escape_yaml "${DESKTOP_SSH_PRIVATE_KEY_PATH}")"
  fi
  if [[ -n "${DESKTOP_SSH_PUBLIC_KEY_PATH:-}" ]]; then
    printf 'desktop_local_public_key: "%s"\n' "$(escape_yaml "${DESKTOP_SSH_PUBLIC_KEY_PATH}")"
  fi
} > "${extra_vars_file}"

mkdir -p "${WORKSPACE_ROOT}/dist"

ANSIBLE_CONFIG="${ANSIBLE_DIR}/ansible.cfg" \
ANSIBLE_NOCOWS=1 \
WORKSPACE_ROOT="${WORKSPACE_ROOT}" \
ansible-playbook "${PLAYBOOK}" \
  --extra-vars="@${extra_vars_file}" \
  "$@"

