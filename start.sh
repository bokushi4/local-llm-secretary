#!/usr/bin/env bash

set -euo pipefail

INIT_MODELS="${INIT_MODELS:-qwen3:8b}"
OLLAMA_URL="${OLLAMA_URL:-http://127.0.0.1:11434}"
SLEEP_SEC="${SLEEP_SEC:-1}"
TIMEOUT_SEC="${TIMEOUT_SEC:-120}"

echo "▶ Ensuring Ollama server is running on host..."

if ! curl -fsS "$OLLAMA_URL/api/tags" >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    brew services start ollama >/dev/null 2>&1 || true
  fi
fi

deadline=$(( $(date +%s) + TIMEOUT_SEC ))
until curl -fsS "$OLLAMA_URL/api/tags" >/dev/null 2>&1; do
  if [ "$(date +%s)" -ge "$deadline" ]; then
    echo "❌ Ollama not ready at $OLLAMA_URL"
    echo "   Try: ollama serve   (or start Ollama.app)"
    exit 1
  fi
  sleep "$SLEEP_SEC"
done

echo "✅ Ollama is ready."

IFS=',' read -ra MODELS <<< "$INIT_MODELS"
for MODEL in "${MODELS[@]}"; do
  MODEL="$(echo "$MODEL" | xargs)"
  [ -z "$MODEL" ] && continue
  if ! ollama list | awk '{print $1}' | grep -qx "$MODEL"; then
    echo "📥 Pulling $MODEL"
    ollama pull "$MODEL"
  else
    echo "🧠 $MODEL already exists"
  fi
done

echo "▶ Starting Docker services..."
docker compose up -d --build

echo ""
echo "🎉 Ready!"
echo "WebUI:  http://localhost:3000"
echo "Agent:  http://localhost:8000"
echo "Ollama: $OLLAMA_URL"
