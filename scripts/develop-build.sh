#!/usr/bin/env bash
# Rebuild development container image
set -euo pipefail

if [[ $# -lt 2 ]]; then
  printf 'usage: %s <workspace_root> <project>\n' "$(basename "$0")" >&2
  exit 1
fi

WORKSPACE_ROOT="$(cd "$1" && pwd)"
PROJECT="$2"
IMAGE_NAME="dev-env:${PROJECT}"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔨 Building development image for ${PROJECT}${NC}"
echo ""

# Check if Podman or Docker is available
if command -v podman >/dev/null 2>&1; then
  CONTAINER_RUNTIME="podman"
elif command -v docker >/dev/null 2>&1; then
  CONTAINER_RUNTIME="docker"
else
  printf 'error: neither podman nor docker found. Please install one of them.\n' >&2
  exit 1
fi

echo -e "${GREEN}✓ Using ${CONTAINER_RUNTIME} as container runtime${NC}"

# Build the image
echo -e "${BLUE}📦 Building image: ${IMAGE_NAME}${NC}"
${CONTAINER_RUNTIME} build \
  -t "${IMAGE_NAME}" \
  -f "${WORKSPACE_ROOT}/containers/develop.container" \
  "${WORKSPACE_ROOT}"

if [ $? -eq 0 ]; then
  echo ""
  echo -e "${GREEN}✅ Image built successfully!${NC}"
  echo -e "${BLUE}Image: ${IMAGE_NAME}${NC}"
  echo ""
  echo -e "Run: ${GREEN}just develop ${PROJECT}${NC} to start the container"
else
  echo ""
  echo -e "${YELLOW}❌ Build failed${NC}"
  exit 1
fi


