FROM ubuntu:noble

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    bash coreutils findutils mawk \
    curl ca-certificates jq \
    xz-utils gzip python3 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY bin/ ./bin/
COPY boards.txt analyse.sh ./
COPY raw/ ./raw/

RUN chmod +x /app/bin/*.sh /app/analyse.sh

CMD ["bash", "-c", "./bin/collect.sh && ./bin/normalise.sh && ./analyse.sh"]
