# ADR-0003: Python runtime, dependency management and data access

- **Status:** Proposed · **Date:** 2026-11-24

## Decision
- **Python 3.14**, pinned via `.python-version`. 3.15 was released recently and library support is still catching up.
- **uv** for environments, dependency resolution and the lockfile (`uv.lock` committed).
- **SQLAlchemy 2.1.x** (async ORM) with the **psycopg 3** driver. psycopg 3 works for both async (app) and sync (Alembic) use, so only one driver is needed. If 2.1 is not confirmed as final on PyPI at lock time, pin to the latest 2.0.x and record that here.
- **Alembic** for migrations, configured for per-module Postgres schemas.
- **pydantic-settings** for configuration. **ruff** (lint + format), **pyright** (types), **import-linter** (boundaries).

## Alternatives
| Option | Why not chosen |
|---|---|
| Poetry | Slower; does not manage Python versions |
| pip + venv + pip-tools | Works, but more tools to keep in sync |
| asyncpg driver | Faster raw throughput, but Alembic still needs a separate sync driver |
| Synchronous SQLAlchemy | Simpler, but blocks the event loop under FastAPI's async model |
| SQLModel | Thin layer over SQLAlchemy and Pydantic; adds an abstraction we don't need |

## Consequences
- uv is installed with Homebrew (approved 2026-11-24). CI installs uv through its official GitHub Action.
