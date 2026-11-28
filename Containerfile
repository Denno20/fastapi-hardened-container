# syntax=docker/dockerfile:1

# === Build stage ===
FROM dhi.io/python:3.14-debian-dev AS builder

ENV LANG=C.UTF-8
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV UV_COMPILE_BYTECODE=1
ENV UV_LINK_MODE=copy
ENV UV_PROJECT_ENVIRONMENT=/app/venv
ENV PATH="/app/venv/bin:$PATH"

WORKDIR /app

# Upgrade system packages
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Copy uv from DHI
COPY --from=dhi.io/uv:0.13-debian /uv /uvx /bin/

# Copy dependency manifests
COPY pyproject.toml uv.lock* ./

# Install dependencies
RUN uv sync --no-dev

# === Final stage ===
FROM dhi.io/python:3.14-debian

ENV LANG=C.UTF-8
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PATH="/app/venv/bin:$PATH"

WORKDIR /app

# Copy virtual environment
COPY --from=builder /app/venv /app/venv

# Copy application source
COPY ./src/ /app/src/

EXPOSE 8000

ENTRYPOINT ["uvicorn", "src.api.app:app", "--host", "0.0.0.0", "--port", "8000"]
