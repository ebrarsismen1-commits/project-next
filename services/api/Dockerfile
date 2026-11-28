# T-5 server deploy package (RELEASE_READINESS). Build and run locally only until the Founder picks hosting (F-4).
#   docker build -t project-next-api services/api
#   see docs/engineering/DEPLOY.md for the run command and the environment it needs.
# Secrets come only from the environment at run time: nothing secret is copied into the image (.dockerignore).

FROM python:3.14-slim AS build
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=never
RUN pip install --no-cache-dir uv==0.13.9
WORKDIR /app
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --frozen --no-dev --no-install-project
COPY src ./src
RUN uv sync --frozen --no-dev

FROM python:3.14-slim
RUN groupadd --system app && useradd --system --gid app --home-dir /app app
WORKDIR /app
COPY --from=build --chown=app:app /app/.venv ./.venv
COPY --chown=app:app src ./src
COPY --chown=app:app alembic ./alembic
COPY --chown=app:app alembic.ini ./
COPY --chown=app:app scripts/docker-entrypoint.sh ./scripts/docker-entrypoint.sh
ENV PATH="/app/.venv/bin:$PATH" PYTHONUNBUFFERED=1 PN_ENVIRONMENT=production PORT=8000
USER app
EXPOSE 8000
# Liveness only (no database); readiness is /api/v1/health/ready.
HEALTHCHECK --interval=30s --timeout=3s --start-period=20s --retries=3 \
  CMD python -c "import os,urllib.request; urllib.request.urlopen(f'http://127.0.0.1:{os.environ.get(\"PORT\",\"8000\")}/api/v1/health', timeout=2)"
ENTRYPOINT ["/app/scripts/docker-entrypoint.sh"]
