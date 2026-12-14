#!/usr/bin/env bash
set -Eeuo pipefail

export MODEL_ROOT="${MODEL_ROOT:-/models}"
export MODEL_OUTPUT_PATH="${MODEL_OUTPUT_PATH:-/outputs}"

export SUPERVISOR_PORT="${PORT:-${SUPERVISOR_PORT:-30000}}"
export SUPERVISOR_HOST="${SUPERVISOR_HOST:-0.0.0.0}"

# The supervisor validates this before listening. Set API_KEY in AI Deploy
# (Commands or app environment) to a long random value.
export API_KEY="${API_KEY:-}"

exec python3 /usr/local/bin/supervisor.py
