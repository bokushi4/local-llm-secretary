FROM ollama/ollama:latest

# 初期モデルを環境変数から指定
ENV INIT_MODEL=qwen3:8b

COPY init.sh /init.sh
RUN chmod +x /init.sh

ENTRYPOINT ["/init.sh"]
