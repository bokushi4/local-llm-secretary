#!/usr/bin/env bash
set -e

# バックグラウンドでollama serve起動
ollama serve &
OLLAMA_PID=$!

# サーバ起動待ち
until curl -s http://localhost:11434/api/tags > /dev/null; do
  sleep 2
done

echo "🚀 Ollama ready"

# MODELSが未設定ならデフォルト指定
INIT_MODELS=${INIT_MODELS:-qwen3:8b}

IFS=',' read -ra MODELS <<< "$INIT_MODELS"

for MODEL in "${MODELS[@]}"; do
  if ! ollama list | grep -q "$MODEL"; then
    echo "📥 Pulling $MODEL"
    ollama pull "$MODEL"
  else
    echo "🧠 $MODEL already exists"
  fi
done

# フォアグラウンドでollamaを待機（これ重要）
wait $OLLAMA_PID