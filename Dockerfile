FROM ghcr.io/secona/spruce:latest

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
