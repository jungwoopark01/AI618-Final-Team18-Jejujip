#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -n "${IVS_PYTHON:-}" ]]; then
  PYTHON_BIN="$IVS_PYTHON"
elif [[ -x "$ROOT_DIR/.venv/bin/python" ]]; then
  PYTHON_BIN="$ROOT_DIR/.venv/bin/python"
else
  PYTHON_BIN="$(command -v python3 || command -v python)"
fi

HOST="${IVS_HOST:-0.0.0.0}"
PORT="${IVS_PORT:-8080}"
if [[ "${1:-}" == "--mock" ]]; then
  export IVS_USE_MOCK=1
fi

# The backend loads .env and resolves providers, devices and cache paths.
cd "$ROOT_DIR"
echo "Starting Interactive Video Studio on http://${HOST}:${PORT}"
exec "$PYTHON_BIN" -m uvicorn backend.main:app --host "$HOST" --port "$PORT"
