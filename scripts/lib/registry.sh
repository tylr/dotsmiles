#!/usr/bin/env bash
# Shared helpers for managing the desktop VM registry file.

ensure_registry_file() {
  local registry_path="$1"
  local dir
  dir="$(dirname "$registry_path")"
  mkdir -p "$dir"
  if [[ ! -f "$registry_path" ]]; then
    printf '{"vms":[]}\n' >"$registry_path"
  fi
}

registry_upsert() {
  if [[ "$#" -lt 9 ]]; then
    printf 'registry_upsert requires at least 9 arguments (registry_path, project, vm_name, bundle_path, ssh_port, username, created_at, last_update, build_id, [guest_ip])\n' >&2
    return 1
  fi

  local registry_path="$1"
  local project="$2"
  local vm_name="$3"
  local bundle_path="$4"
  local ssh_port="$5"
  local username="$6"
  local created_at="$7"
  local last_update="$8"
  local build_id="$9"
  local guest_ip="${10:-}"

  ensure_registry_file "$registry_path"

  local entry_json
  entry_json="$(jq -n \
    --arg project "$project" \
    --arg vm_name "$vm_name" \
    --arg bundle "$bundle_path" \
    --arg ssh_port "$ssh_port" \
    --arg username "$username" \
    --arg created "$created_at" \
    --arg last "$last_update" \
    --arg build_id "$build_id" \
    --arg guest_ip "$guest_ip" '
    {
      project: $project,
      name: $project,
      vm_name: $vm_name,
      bundle_path: $bundle,
      ssh_port: (if ($ssh_port|length) > 0 then ($ssh_port|tonumber) else null end),
      username: $username,
      created_at: $created,
      last_update: $last,
      build_id: $build_id,
      guest_ip: (if ($guest_ip|length) > 0 then $guest_ip else null end)
    }'
  )"

  local tmp_file
  tmp_file="$(mktemp "${TMPDIR:-/tmp}/desktop-registry.XXXXXX.json")"
  jq \
    --arg project "$project" \
    --argjson entry "$entry_json" '
      .vms = (.vms // []) |
      .vms = [ .vms[] | select((.project != $project) and (.name != $project)) ] |
      .vms += [ $entry ]
    ' "$registry_path" >"$tmp_file"
  mv "$tmp_file" "$registry_path"
}




