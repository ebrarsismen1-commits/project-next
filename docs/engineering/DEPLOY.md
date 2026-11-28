# API deploy package (T-5)

**Status:** built and tested locally only. There is no external deployment until the Founder picks hosting (RELEASE_READINESS F-4, ADR-0008).

## What is in the package

| File | Purpose |
|---|---|
| `services/api/Dockerfile` | Two-stage image on `python:3.14-slim`: the locked dependencies (`uv sync --frozen --no-dev`), source and migrations. It runs as a non-root `app` user, with `PN_ENVIRONMENT=production` by default and a liveness `HEALTHCHECK` on `/api/v1/health` |
| `services/api/.dockerignore` | Keeps `.env*`, `.venv`, tests and caches out of the image |
| `services/api/scripts/docker-entrypoint.sh` | Validates the settings, runs `alembic upgrade head` (unless `PN_MIGRATE_ON_START=false`), then starts uvicorn |
| `infra/local/docker-compose.api.yml` | Runs the image against the local Postgres in staging mode |

## Guarantees in code (`core/config.py`; `tests/unit/test_production_settings.py`)

In `staging` and `production`:
- **Settings:**
  - The DEV sign-in stub can't be enabled; the server refuses to start.
  - Secrets come only from the process environment. No `.env` file is read, and none is copied into the image.
  - The JWT secret must be 32+ characters and must not look like a local or test value.
  - The database may not be `localhost` or `127.0.0.1`.
- **App:**
  - There are no `/docs`, `/redoc` or `/openapi.json`.
  - `/auth/dev` is not mounted.
  - Apple and Google sign-in are mounted only when enabled with their audiences (ADR-0006).

## Environment

| Variable | Required | Notes |
|---|---|---|
| `PN_ENVIRONMENT` | yes | `staging` or `production` |
| `PN_DATABASE_URL` | yes | `postgresql+psycopg://<owner>:<password>@<host>:5432/<db>`. The owner runs migrations; request sessions `SET ROLE pn_app` (least privilege) |
| `PN_JWT_SECRET` | yes | Generated, for example `openssl rand -hex 32`. Kept in the host's secret store |
| `PN_MIGRATE_ON_START` | no | Default `true`. With more than one replica, run migrations once as a release step and set it to `false` on the replicas: Alembic does not lock against concurrent runs |
| `PORT`, `WEB_CONCURRENCY`, `FORWARDED_ALLOW_IPS` | no | Defaults `8000`, `2`, `127.0.0.1`. Set `FORWARDED_ALLOW_IPS` to the load balancer's address range |
| `PN_AUTH_APPLE_ENABLED` / `PN_AUTH_APPLE_AUDIENCES` | after F-1 | Audiences as a JSON list: the bundle ID and Services ID |
| `PN_AUTH_GOOGLE_ENABLED` / `PN_AUTH_GOOGLE_AUDIENCES` | after F-5 | The OAuth client IDs |
| `PN_PURGE_LEDGER_KEY` | yes (deployed) | 32+ characters, its own secret (D-077). HMAC key for the purge ledger |
| `PN_PURGE_LEDGER_FILE` | yes (production) | Path outside the DB and its backups (a separate volume or bucket). Every purge appends to it; the entrypoint re-applies it before serving |
| `PN_ARENA_TICK_SECONDS` | no | Default `60`. Run the scheduler in one replica only |

## Health

- `GET /api/v1/health` is liveness: it uses no database. The container `HEALTHCHECK` uses it.
- `GET /api/v1/health/ready` is readiness: it runs `select 1` and returns `503 database_unavailable` when the database is unreachable. Point the load balancer at this one.

## Local run

```
PN_JWT_SECRET=$(openssl rand -hex 32) PN_PURGE_LEDGER_KEY=$(openssl rand -hex 32) docker compose -f infra/local/docker-compose.yml -f infra/local/docker-compose.api.yml up --build
curl http://127.0.0.1:8080/api/v1/health/ready
```

Building the image downloads the `python:3.14-slim` base image and the locked wheels from PyPI.

## Before the first real deploy

- **Sign-in verification:** add `pyjwt[crypto]` so Apple and Google RS256 signatures can be verified. Until then an enabled provider fails closed.
- **Hosting:** TLS at the load balancer, a private network to Postgres and an EU/TR region, as ADR-0008 requires.
- **Backups and restore:** see [BACKUP_AND_RESTORE.md](BACKUP_AND_RESTORE.md).
