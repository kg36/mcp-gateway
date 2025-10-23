#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
cd "$ROOT_DIR"

usage() {
  cat <<'EOF'
Usage: ./scripts/stop.sh [port]
  port  Optional host port that was used for ./scripts/start.sh (default: 9090)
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
  HOST_PORT="$FIRST_ARG"
else
  HOST_PORT="$DEFAULT_PORT"
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker CLI not found; install Docker Desktop or compatible engine." >&2
  exit 1
fi

export HOST_PORT

echo "Stopping GitHub MCP Gateway (port ${HOST_PORT})..."
docker compose down --remove-orphans
echo "Gateway stopped."
