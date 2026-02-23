#!/usr/bin/env bash

echo "🛑 Stopping Docker services (host Ollama keeps running)..."
docker compose down
echo "Done."
