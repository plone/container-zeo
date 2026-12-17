# syntax=docker/dockerfile:1
# Build arguments are normally set by docker-bake.hcl, one set per Plone release.
ARG PYTHON_VERSION=3.13
FROM python:${PYTHON_VERSION}-slim-trixie AS base

FROM base AS builder

ARG ZEO_VERSION=6.3

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

ENV UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_PYTHON_DOWNLOADS=never

RUN --mount=type=cache,target=/root/.cache <<EOT
    set -e
    python -m venv /app
    uv pip install --python=/app/bin/python "zeo==${ZEO_VERSION}"
EOT

FROM base

ARG PLONE_VERSION
ARG ZEO_VERSION=6.3

LABEL maintainer="Plone Community <dev@plone.org>" \
      org.opencontainers.image.title="plone-zeo" \
      org.opencontainers.image.description="ZEO (ZODB) server for Plone ${PLONE_VERSION}" \
      org.opencontainers.image.vendor="Plone Foundation" \
      org.opencontainers.image.licenses="GPL-2.0-only" \
      org.opencontainers.image.source="https://github.com/plone/container-zeo" \
      org.plone.plone-version="${PLONE_VERSION}" \
      org.plone.zeo-version="${ZEO_VERSION}"

COPY --from=builder /app /app

RUN <<EOT
    set -e
    useradd --system -m -d /app -U -u 500 plone
    mkdir -p /data /app/var
    chown -R plone:plone /app /data
EOT

WORKDIR /app
USER plone

COPY start-zeo.sh /app/start-zeo.sh
COPY etc /app/etc

EXPOSE 8100
VOLUME /data

CMD ["/app/start-zeo.sh"]
