# E1 Implementation Plan — Architecture Foundation

- **Status:** `Proposed`. **Not started.** Execution waits for the Phase 2 gate (governance instruction under D-016). Branches and commits are made by the governance session.
- **Last updated:** 2026-11-24

## Prerequisites

| Item | State |
|---|---|
| Founder approval of ED-001 to ED-009 | Pending (Phase 2 gate) |
| uv, gitleaks, pre-commit installed | Done 2026-11-24 (approved) |
| Docker Desktop running; `postgres:18` pulled | Docker started; image approved, not yet pulled |
| Android licences accepted (`flutter doctor --android-licenses`) | **Founder action** |

## Steps (each one small and testable)

| # | Step | Verification |
|---|---|---|
| 1 | Root files: `.gitignore` (incl. `.env`, `env/*.json`), `.pre-commit-config.yaml`, `Makefile`, root README section | `pre-commit run --all-files` passes; gitleaks clean |
| 2 | `infra/local/docker-compose.yml` + `.env.example` | `make db-up` → healthcheck healthy; `psql` connects |
| 3 | `services/api` skeleton: app factory, settings, request-id middleware, JSON logging, problem+json handlers, `/api/v1/health`, `/api/v1/health/ready` | pytest: health 200; ready 200 with DB up, 503 with DB down; error shape test |
| 4 | Alembic baseline with per-module schemas (empty tables) | `alembic upgrade head` / `downgrade base` / `upgrade head` in tests |
| 5 | ruff, pyright, import-linter contracts | All pass locally |
| 6 | `apps/mobile`: `flutter create --org dev.projectnext` (provisional), feature-first folders, 5-tab go_router shell, Riverpod, dio, env files | `flutter analyze` clean; widget test renders 5 tabs |
| 7 | Backend connection indicator calling `/api/v1/health`; iOS `NSAllowsLocalNetworking`; Android debug-only cleartext | Manual run on iOS simulator and Android emulator shows "connected"; screenshots recorded as evidence |
| 8 | `.github/workflows/` backend, mobile, security | Run locally where possible; pushing to GitHub needs governance/Founder approval |
| 9 | Update PHASE_STATUS handoff (via governance), ENGINEERING_DECISION_LOG statuses → `Implemented` | Evidence links for every `Verified` claim |

## E1 acceptance criteria

- Architecture decisions documented with trade-offs (this folder).
- Local development runs with no paid services.
- Health endpoints work and are covered by tests.
- Flutter app talks to the local backend on the iOS simulator and the Android emulator.
- No credentials committed (gitleaks clean).
- Test results reported from actual runs only.
