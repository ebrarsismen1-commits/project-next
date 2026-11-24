# ADR-0005: Local development infrastructure

- **Status:** Proposed · **Date:** 2026-11-24

## Decision
- PostgreSQL 18 runs in Docker Compose (`infra/local/docker-compose.yml`) using the official `postgres:18` image, a named volume and a healthcheck. Credentials come from `infra/local/.env`, which is git-ignored. A placeholder `.env.example` is committed.
- The API runs on the host (`uv run fastapi dev`) for fast reload and debugging. Containerizing the API locally is optional.
- `make db-up`, `make db-down`, `make db-reset`, `make api` and `make test` wrap the common commands.
- No paid services. No cloud dependency for local development.

## Alternatives
| Option | Pros | Cons |
|---|---|---|
| **Docker Compose (chosen)** | Same image as CI and production; easy reset | Docker Desktop must be running; check its licence terms as the company grows |
| Homebrew `postgresql@18` | No Docker needed | Version drift from CI; global service on the machine |
| Postgres.app | Native, simple | Manual setup; not reproducible in CI |
| Hosted dev database (Neon, Supabase) | Nothing to run locally | Needs network access; free-tier limits; health-like data off-machine |

## Consequences
- The `postgres:18` image download (~150 MB) was approved by the Founder on 2026-11-24. It has not been pulled yet.
- CI uses the same image as a service container.
