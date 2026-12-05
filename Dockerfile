# syntax=docker/dockerfile:1
ARG PY_VERSION=3.12

FROM python:${PY_VERSION}-slim-bookworm AS builder
COPY --from=ghcr.io/astral-sh/uv:0.13.13@sha256:b22461f453ec935bce4a4c3f81f6a0b108868936a28d19ba268187a561bb27af /uv /bin/uv
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

FROM python:${PY_VERSION}-slim-bookworm
LABEL org.opencontainers.image.source="https://github.com/nodadyoushutup/aegra" \
      org.opencontainers.image.description="Aegra (self-hosted LangGraph Platform alternative), multi-arch build pinned to upstream releases" \
      org.opencontainers.image.licenses="Apache-2.0"
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PATH="/app/.venv/bin:${PATH}"
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && addgroup --system app \
    && adduser --system --ingroup app app
WORKDIR /app
COPY --from=builder /app/.venv /app/.venv
COPY aegra.json ./aegra.json
EXPOSE 2026
USER app
CMD ["aegra", "serve"]
