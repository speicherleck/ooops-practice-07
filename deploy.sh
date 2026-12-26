#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="${IMAGE_NAME:-nginx-server}"
CONTAINER_NAME="${CONTAINER_NAME:-nginx-cont}"

docker build -t "$IMAGE_NAME" "$PROJECT_DIR/nginx"

if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
  docker rm -f "$CONTAINER_NAME" >/dev/null
fi

docker run -d \
  --name "$CONTAINER_NAME" \
  --restart unless-stopped \
  -p 54321:80 \
  "$IMAGE_NAME"

docker ps --filter "name=^${CONTAINER_NAME}$"
