#!/bin/sh
# Container entrypoint: render Caddyfile with the bearer token from env,
# then run the Telegram MCP HTTP server and Caddy side by side.

set -e

# 1. Render Caddyfile with env var interpolation.
envsubst '${MCP_BEARER_TOKEN}' < /app/Caddyfile.template > /app/Caddyfile

# 2. Hard fail loudly if the bearer token is missing.
if [ -z "${MCP_BEARER_TOKEN:-}" ]; then
    echo "[start.sh] FATAL: MCP_BEARER_TOKEN is not set. Refusing to start." >&2
    exit 1
fi
if [ -z "${TELEGRAM_API_ID:-}" ] || [ -z "${TELEGRAM_API_HASH:-}" ]; then
    echo "[start.sh] FATAL: TELEGRAM_API_ID and TELEGRAM_API_HASH must be set." >&2
    exit 1
fi

# 3. Start the Telegram MCP HTTP server in the background.
export MCP_TRANSPORT=http
export MCP_HOST=127.0.0.1
export MCP_PORT=8765
echo "[start.sh] Starting Telegram MCP on 127.0.0.1:8765 (transport=http)..."
python /app/main.py &
PYTHON_PID=$!
echo "[start.sh] Telegram MCP PID=${PYTHON_PID}"

# 4. On container shutdown, terminate the python process too.
trap "echo '[start.sh] Stopping Telegram MCP...'; kill -TERM ${PYTHON_PID} 2>/dev/null || true; wait ${PYTHON_PID} 2>/dev/null || true" EXIT TERM INT

# 5. Start Caddy in the foreground (PID 1).
echo "[start.sh] Starting Caddy on :7860 (bearer-token-gated reverse proxy)..."
exec caddy run --config /app/Caddyfile
