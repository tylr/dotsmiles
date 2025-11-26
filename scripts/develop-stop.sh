#!/usr/bin/env bash
# Stop a development container
set -euo pipefail

if [[ $# -lt 2 ]]; then
  printf 'usage: %s <workspace_root> <project>\n' "$(basename "$0")" >&2
  exit 1
fi

PROJECT="$2"
CONTAINER_NAME="dev-${PROJECT}"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if Podman or Docker is available
if command -v podman >/dev/null 2>&1; then
  CONTAINER_RUNTIME="podman"
elif command -v docker >/dev/null 2>&1; then
  CONTAINER_RUNTIME="docker"
else
  printf 'error: neither podman nor docker found.\n' >&2
  exit 1
fi

echo -e "${BLUE}🛑 Stopping container: ${CONTAINER_NAME}${NC}"

if ${CONTAINER_RUNTIME} ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  ${CONTAINER_RUNTIME} stop "${CONTAINER_NAME}"
  echo -e "${GREEN}✓ Container stopped${NC}"
else
  echo -e "${YELLOW}⚠ Container is not running${NC}"
fi


