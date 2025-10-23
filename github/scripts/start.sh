#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
cd "$ROOT_DIR"

usage() {
  cat <<'EOF'
Usage: ./scripts/start.sh [port] <github_pat>
  port        Optional host port for the MCP gateway (default: 9090)
  github_pat  GitHub personal access token passed to the MCP server
EOF
}

ENV_FILE="$ROOT_DIR/.env"
if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi

FIRST_ARG=${1:-}
if [[ "$FIRST_ARG" == "-h" || "$FIRST_ARG" == "--help" ]]; then
  usage
  exit 0
fi

DEFAULT_PORT=${HOST_PORT:-9090}

if [[ -n "$FIRST_ARG" && "$FIRST_ARG" =~ ^[0-9]+$ ]]; then
  PORT="$FIRST_ARG"
  shift
else
  PORT="$DEFAULT_PORT"
fi

PAT=${1:-${GITHUB_PAT:-}}

if [[ -z "${PAT}" ]]; then
  echo "error: GitHub PAT is required (pass as second argument or set GITHUB_PAT)." >&2
  echo >&2
  usage
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker CLI not found; install Docker Desktop or compatible engine." >&2
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "error: unable to reach Docker daemon; ensure Docker is running." >&2
  exit 1
fi

export HOST_PORT="$PORT"
export GITHUB_PAT="$PAT"

BINARY_PATH="$ROOT_DIR/bin/github-mcp-server"
if [[ ! -x "$BINARY_PATH" ]]; then
  echo "GitHub MCP binary missing; fetching latest release..."
  "$SCRIPT_DIR/fetch-github-mcp-binary.sh"
fi

echo "Starting GitHub MCP Gateway on port ${HOST_PORT}..."
docker compose up -d --remove-orphans
echo "Gateway started in detached mode. Use ./scripts/stop.sh to shut it down."
