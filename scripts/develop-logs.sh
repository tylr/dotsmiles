#!/usr/bin/env bash
# Show logs for a development container
set -euo pipefail

if [[ $# -lt 2 ]]; then
  printf 'usage: %s <workspace_root> <project>\n' "$(basename "$0")" >&2
  exit 1
fi

PROJECT="$2"
CONTAINER_NAME="dev-${PROJECT}"

# Check if Podman or Docker is available
if command -v podman >/dev/null 2>&1; then
  CONTAINER_RUNTIME="podman"
elif command -v docker >/dev/null 2>&1; then
  CONTAINER_RUNTIME="docker"
else
  printf 'error: neither podman nor docker found.\n' >&2
  exit 1
fi

echo "📋 Logs for ${CONTAINER_NAME}:"
echo ""
${CONTAINER_RUNTIME} logs "${CONTAINER_NAME}" "$@"


