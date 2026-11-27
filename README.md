# Project Next — local development

Phase 3 vertical slice: FastAPI + PostgreSQL backend (`services/api`) and Flutter iOS/Android app (`app`).
Local only. No paid services, no external accounts. Sign-in is a **DEV-ONLY stub** until ADR-0006 is approved
and the Apple/Google consoles are set up (Founder action).

## Prerequisites
Docker Desktop (running), `uv`, Flutter 3.47+, Xcode with an iOS simulator.

## Start everything

```bash
make dev          # Postgres 18 (Docker, 127.0.0.1:54329) → migrations → API on http://127.0.0.1:8000
make seed-demo    # in a second terminal: demo user "demo-founder" with activity, steps and food logs
make app-run      # Flutter app on the booted simulator (default "iPhone 18 Pro"; override with SIMULATOR=...)
```

`make app-run` passes `API_BASE_URL=http://127.0.0.1:8000/api/v1` and `DEV_AUTH=true`. Add
`--dart-define=DEV_SUBJECT=<name>` to sign in as a different (new) user and go through onboarding.

## Tests

```bash
make test         # backend: pytest against a real Postgres (own DB per run: project_next_test_<pid>)
make lint         # ruff
make app-test     # flutter analyze + widget/golden tests
```

## Layout
- `services/api` — FastAPI modular monolith (ADR-0001), Alembic migrations, tests
- `app` — Flutter app (ADR-0002), LEVEL design tokens generated from `docs/design/tokens`
- `infra/local` — Docker Compose for the local database
- `docs` — product, design, challenge, growth and engineering documents
