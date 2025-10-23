#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
BIN_DIR="$ROOT_DIR/bin"
IMAGE="ghcr.io/github/github-mcp-server:v0.1.0"

mkdir -p "$BIN_DIR"
TMP_CID=$(docker create "$IMAGE")
trap 'docker rm -f "$TMP_CID" >/dev/null 2>&1 || true' EXIT

docker cp "$TMP_CID":/server/github-mcp-server "$BIN_DIR/github-mcp-server"
chmod +x "$BIN_DIR/github-mcp-server"

echo "✔ Copied github-mcp-server binary to $BIN_DIR/github-mcp-server"
