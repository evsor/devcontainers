ARG BASE_IMAGE=devcontainers/base

FROM ${BASE_IMAGE}

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 python3-pip python3-venv python-is-python3 \
    && apt-get autoremove -y \
    && apt-get clean -y \
    && rm -rf /var/cache/* /var/lib/apt/lists/*

# Install uv — fast Python package and project manager
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

USER user

ENV PATH=/home/user/.local/bin:$PATH
