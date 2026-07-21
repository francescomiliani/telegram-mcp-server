# Hugging Face Spaces Dockerfile for chigwell/telegram-mcp.
#
# Wraps the upstream stdio MCP server in a streamable HTTP transport
# (`MCP_TRANSPORT=http`, native to chigwell/telegram-mcp) and front-ends
# it with a Caddy reverse proxy that requires an Authorization: Bearer
# <MCP_BEARER_TOKEN> header. Without that header, requests get 401.

FROM python:3.13-slim

# System deps: ca-certificates for HTTPS, gettext-base for envsubst,
# curl (transient) to fetch the Caddy static binary.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        gettext-base \
    && curl -fsSL https://github.com/caddyserver/caddy/releases/download/v2.8.4/caddy_2.8.4_linux_amd64.tar.gz \
        | tar -xz -C /usr/local/bin caddy \
    && chmod +x /usr/local/bin/caddy \
    && apt-get purge -y --auto-remove curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python dependencies first (better layer caching).
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

# Copy application code.
COPY main.py sanitize.py ./
COPY telegram_mcp ./telegram_mcp
COPY Caddyfile.template start.sh ./
RUN chmod +x start.sh

# Run as non-root.
RUN useradd --create-home --shell /bin/bash appuser \
    && chown -R appuser:appuser /app
USER appuser

# Defaults — all sensitive values must be overridden by HF Secrets at runtime.
ENV TELEGRAM_API_ID="" \
    TELEGRAM_API_HASH="" \
    TELEGRAM_SESSION_STRING="" \
    TELEGRAM_EXPOSED_TOOLS="read-only" \
    MCP_BEARER_TOKEN="" \
    MCP_TRANSPORT="http" \
    MCP_HOST="127.0.0.1" \
    MCP_PORT="8765"

EXPOSE 7860

CMD ["./start.sh"]
