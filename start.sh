#!/usr/bin/env bash
set -euo pipefail

# Start Ollama server in background
# Run with default options (some Ollama versions don't accept --host/--port)
/bin/ollama serve &
OLLAMA_PID=$!

# Wait for Ollama API to become ready
echo "Waiting for Ollama..."
for i in $(seq 1 30); do
  if curl -sS --max-time 2 http://127.0.0.1:11434/v1/models >/dev/null 2>&1; then
    echo "Ollama is ready"
    break
  fi
  sleep 1
done

# Attempt to pull preferred model (best-effort)
echo "Pulling preferred model (best-effort)..."
ollama pull kimi-k2.5:cloud || true

# Ensure OpenClaw config dir exists
mkdir -p /root/.openclaw

# Start OpenClaw gateway (foreground)
# Use openclaw from PATH (global npm install typically places it in /usr/local/bin)
exec openclaw gateway run --port 18789 --dev --allow-unconfigured --bind lan --token "${OPENCLAW_GATEWAY_TOKEN}"

