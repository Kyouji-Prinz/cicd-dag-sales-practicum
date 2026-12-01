FROM python:3.11-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends git bash \
    && rm -rf /var/lib/apt/lists/*

# User non-root sesuai prinsip least privilege
RUN useradd -m -s /bin/bash ghrunner \
    && mkdir -p /opt/data-cluster/releases \
    && chown -R ghrunner:ghrunner /opt/data-cluster \
    && chmod 750 /opt/data-cluster

WORKDIR /app
COPY --chown=ghrunner:ghrunner . /app

# Pastikan script berformat LF dan executable
RUN sed -i 's/\r$//' /app/scripts/deploy.sh /app/scripts/rollback.sh \
    && chmod +x /app/scripts/deploy.sh /app/scripts/rollback.sh

USER ghrunner

CMD ["tail", "-f", "/dev/null"]
