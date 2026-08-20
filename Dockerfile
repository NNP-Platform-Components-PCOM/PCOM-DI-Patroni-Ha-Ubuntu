# syntax=docker/dockerfile:1.7
#
# PCOM - DI - Patroni-HA-Ubuntu
# -----------------------------
# PostgreSQL with Patroni HA and the pgvector extension, for the NNP Data
# Ingestion components.
#
# Build:
#   docker build -t pcom-di-patroni-ha-ubuntu:v17-4.0.4-v3 .

ARG PG_VERSION=17
ARG DISTRO=bookworm
FROM postgres:${PG_VERSION}-${DISTRO}

ARG BUILD_DATE
ARG VCS_REF
ARG VERSION="v17-4.0.4-v3"
ARG PATRONI_VERSION=4.0.4
ENV PATRONI_VERSION=${PATRONI_VERSION}

LABEL org.opencontainers.image.title="pcom-di-patroni-ha-ubuntu" \
      org.opencontainers.image.description="PostgreSQL + Patroni HA + pgvector for NNP Data Ingestion." \
      org.opencontainers.image.vendor="Nubo Native Platform" \
      org.opencontainers.image.source="https://github.com/NNP-Platform-Components-PCOM/PCOM-DI-Patroni-Ha-Ubuntu" \
      org.opencontainers.image.url="https://github.com/NNP-Platform-Components-PCOM/PCOM-DI-Patroni-Ha-Ubuntu" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${VCS_REF}" \
      org.opencontainers.image.created="${BUILD_DATE}"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        python3-pip \
        python3-dev \
        python3-psycopg2 \
        build-essential \
        git \
        postgresql-server-dev-$(echo "$PG_MAJOR" | grep -oE '^[0-9]+') \
    && pip install --no-cache-dir --break-system-packages \
        "patroni[psycopg2,etcd3,all]==${PATRONI_VERSION}" \
    && ln -sf /usr/local/bin/patroni /usr/bin/patroni \
    && mkdir -p /var/lib/postgresql/patroni/main \
    && chown -R postgres:postgres /var/lib/postgresql/patroni \
    && chmod 700 /var/lib/postgresql/patroni/main \
    && git clone --branch v0.8.0 --depth 1 https://github.com/pgvector/pgvector.git /tmp/pgvector \
    && cd /tmp/pgvector \
    && make \
    && make install \
    && cd / \
    && rm -rf /tmp/pgvector \
    && apt-get clean

USER postgres
ENTRYPOINT ["/bin/sh"]
