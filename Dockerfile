FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    LAGK_HOME=/data/home \
    LAGK_ENV_FILE=/data/home/gateway.env \
    TASK_GATEWAY_PORT=8787 \
    TASK_GATEWAY_BIND=0.0.0.0

RUN apt-get update \
 && apt-get install -y --no-install-recommends git ripgrep ca-certificates \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY . /app
RUN pip install --no-cache-dir . \
 && chmod +x /app/docker-entrypoint.sh

VOLUME ["/data/home", "/workspaces"]
EXPOSE 8787

ENTRYPOINT ["/app/docker-entrypoint.sh"]
