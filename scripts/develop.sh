#!/usr/bin/env bash
# Build and run a development container with full tooling
set -euo pipefail

if [[ $# -lt 2 ]]; then
  printf 'usage: %s <workspace_root> <project>\n' "$(basename "$0")" >&2
  exit 1
fi

WORKSPACE_ROOT="$(cd "$1" && pwd)"
PROJECT="$2"
shift 2
CONTAINER_NAME="dev-${PROJECT}"
IMAGE_NAME="dev-env:${PROJECT}"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Development Environment Setup for ${PROJECT}${NC}"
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

# Create project workspace directory if it doesn't exist
PROJECT_WORKSPACE="${HOME}/Development/${PROJECT}"
mkdir -p "${PROJECT_WORKSPACE}"
echo -e "${GREEN}✓ Workspace directory: ${PROJECT_WORKSPACE}${NC}"

# Check if container is already running
if ${CONTAINER_RUNTIME} ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo -e "${YELLOW}⚠ Container ${CONTAINER_NAME} is already running${NC}"
  echo -e "${BLUE}Attaching to existing container...${NC}"
  exec ${CONTAINER_RUNTIME} exec -it "${CONTAINER_NAME}" zsh
fi

# Check if container exists but is stopped
if ${CONTAINER_RUNTIME} ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo -e "${YELLOW}⚠ Container ${CONTAINER_NAME} exists but is stopped${NC}"
  echo -e "${BLUE}Removing old container to avoid mount conflicts...${NC}"
  ${CONTAINER_RUNTIME} rm "${CONTAINER_NAME}"
  echo -e "${GREEN}✓ Old container removed${NC}"
fi

# Build the image
echo -e "${BLUE}🔨 Building development image...${NC}"
${CONTAINER_RUNTIME} build \
  -t "${IMAGE_NAME}" \
  -f "${WORKSPACE_ROOT}/containers/develop.container" \
  "${WORKSPACE_ROOT}"

echo -e "${GREEN}✓ Image built successfully${NC}"

# Prepare SSH agent forwarding
SSH_MOUNT_ARGS=""
if [[ "$(uname)" == "Darwin" ]]; then
  # macOS: Use Docker Desktop's magic SSH socket path
  echo -e "${GREEN}✓ macOS detected, using Docker Desktop SSH forwarding${NC}"
  SSH_MOUNT_ARGS="-v /run/host-services/ssh-auth.sock:/ssh-agent -e SSH_AUTH_SOCK=/ssh-agent"
elif [ -n "${SSH_AUTH_SOCK:-}" ]; then
  # Linux: Mount the actual socket
  echo -e "${GREEN}✓ SSH agent detected, enabling key forwarding${NC}"
  SSH_MOUNT_ARGS="-v ${SSH_AUTH_SOCK}:/ssh-agent -e SSH_AUTH_SOCK=/ssh-agent"
fi

# Run the container
echo -e "${BLUE}🎯 Starting development container...${NC}"
${CONTAINER_RUNTIME} run -d \
  --name "${CONTAINER_NAME}" \
  --hostname "dev-${PROJECT}" \
  -v "${PROJECT_WORKSPACE}:/workspace:z" \
  ${SSH_MOUNT_ARGS} \
  -e "PROJECT=${PROJECT}" \
  -e "TERM=xterm-256color" \
  "${IMAGE_NAME}" \
  sleep infinity

echo -e "${GREEN}✓ Container ${CONTAINER_NAME} started${NC}"
echo -e "${BLUE}📂 Workspace mounted from: ${PROJECT_WORKSPACE}${NC}"
echo -e "${BLUE}🔑 SSH keys: ${SSH_MOUNT_ARGS:+forwarded}${SSH_MOUNT_ARGS:-not available}${NC}"
echo ""
echo -e "${GREEN}✨ Entering development environment...${NC}"
echo ""

# Enter the container
exec ${CONTAINER_RUNTIME} exec -it "${CONTAINER_NAME}" zsh
