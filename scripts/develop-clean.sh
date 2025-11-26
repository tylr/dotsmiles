#!/usr/bin/env bash
# Remove development container and image
set -euo pipefail

if [[ $# -lt 2 ]]; then
  printf 'usage: %s <workspace_root> <project>\n' "$(basename "$0")" >&2
  exit 1
fi

PROJECT="$2"
CONTAINER_NAME="dev-${PROJECT}"
IMAGE_NAME="dev-env:${PROJECT}"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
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

echo -e "${RED}🧹 Cleaning up ${PROJECT} development environment${NC}"
echo ""

# Stop and remove container
if ${CONTAINER_RUNTIME} ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo -e "${BLUE}Removing container: ${CONTAINER_NAME}${NC}"
  ${CONTAINER_RUNTIME} rm -f "${CONTAINER_NAME}"
  echo -e "${GREEN}✓ Container removed${NC}"
else
  echo -e "${YELLOW}⚠ Container does not exist${NC}"
fi

# Remove image
if ${CONTAINER_RUNTIME} images --format '{{.Repository}}:{{.Tag}}' | grep -q "^${IMAGE_NAME}$"; then
  echo -e "${BLUE}Removing image: ${IMAGE_NAME}${NC}"
  ${CONTAINER_RUNTIME} rmi "${IMAGE_NAME}"
  echo -e "${GREEN}✓ Image removed${NC}"
else
  echo -e "${YELLOW}⚠ Image does not exist${NC}"
fi

echo ""
echo -e "${GREEN}✅ Cleanup complete${NC}"
echo -e "Run: ${BLUE}just develop ${PROJECT}${NC} to create a fresh container"


