#!/usr/bin/env bash

set -e

MODEL=${1:-qwen3:8b}

echo "🚀 Starting local LLM stack..."
docker compose up -d

echo "⏳ Waiting for Ollama to be ready..."

# Ollamaヘルスチェック
until curl -s http://localhost:11434/api/tags > /dev/null; do
  sleep 2
  echo "  ...still waiting"
done

echo "✅ Ollama is up"

# モデル確認
if ! docker exec ollama ollama list | grep -q "$MODEL"; then
  echo "📥 Pulling model: $MODEL"
  docker exec -it ollama ollama pull $MODEL
else
  echo "🧠 Model $MODEL already exists"
fi

echo ""
echo "🎉 All systems ready!"
echo "WebUI:    http://localhost:3000"
echo "Agent:    http://localhost:8000"
echo "Ollama:   http://localhost:11434"
