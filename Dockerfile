FROM node:22-bookworm-slim AS frontend
WORKDIR /app
COPY web/ ./web/
RUN corepack enable && pnpm --dir web install --frozen-lockfile && pnpm --dir web build

FROM python:3.12-slim-bookworm
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
WORKDIR /app
COPY . .
COPY --from=frontend /app/web/dist/client ./web/dist/client
ENV UV_PROJECT_ENVIRONMENT=/app/.venv PYTHONUNBUFFERED=1 POLARS_MAX_THREADS=2 OPENBLAS_NUM_THREADS=1
RUN uv sync --no-dev --frozen
EXPOSE 10000
CMD ["sh", "-c", "exec uv run --no-sync rinng live --host 0.0.0.0 --port ${PORT:-10000}"]
