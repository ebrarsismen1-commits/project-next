# Architecture — Project Next

- **Maintainer:** Engineering workstream
- **Status:** `Proposed` (Phase 0 draft for the Phase 2 gate). Binding constraints restated from approved decisions: Flutter (D-003), FastAPI (D-004), PostgreSQL (D-005), iOS + Android (D-002), five tabs (D-006), privacy by default (D-008), no competitive calorie restriction (D-011, D-017), Crews and Cross-Sport Challenges in scope (D-018), HealthKit + Health Connect in v1 (D-019), no legacy BI code, data or Firebase architecture (D-020), freemium (D-021).
- **Last updated:** 2026-11-24

## 1. System overview

```
Flutter app (iOS, Android)
  │  HTTPS, JSON, REST /api/v1   (ADR-0004)
  ▼
FastAPI modular monolith (Python 3.14)          (ADR-0001, ADR-0003)
  ├─ core         config, db sessions, errors, auth primitives, logging, request-id
  ├─ identity     accounts, credentials, sessions/tokens, account deletion
  ├─ social       profiles, friendships, crews, invitations, blocking
  ├─ track        activity categories, workouts, metrics, source/verification metadata
  ├─ fuel         foods, servings/units, meals, nutrition logs, personal targets
  ├─ arena        challenges, participation, scoring, leaderboards  ← Challenge Engine (C workstream)
  ├─ progression  XP ledger, badges
  └─ moderation   reports, moderation actions
  │
  ▼
PostgreSQL 18 — one database, one schema per module (identity.*, fuel.*, …)
```

Only one deployable backend. No message broker, cache or search engine in v1 unless a measured need appears (Postgres full-text search and trigram indexes are the default for food search; see FOOD_DATA_SOURCES.md).

## 2. Module boundary rules

1. Each module has `api` (routers + request/response schemas), `service` (business rules), `repository` (data access) and `models` (SQLAlchemy).
2. A module never imports another module's `models` or `repository`. Cross-module calls go through the other module's public `service` interface.
3. Each module owns its Postgres schema. Cross-schema foreign keys are allowed only to `identity.users(id)`, and only with explicit `ON DELETE` behaviour defined by the data lifecycle (PRIVACY_BY_DEFAULT.md §5).
4. Rules 2–3 are enforced in CI with `import-linter` contracts.
5. `arena` reads activity data from `track` only through a narrow, read-only scoring interface. `fuel` exposes **no** interface to `arena` (D-017: nutrition never counts toward competitive scores). `fuel` may emit logging-consistency events (no nutrient values) to `progression` for personal, non-competitive XP, within the caps set by CHALLENGE_RULES R-XP-*.

Rationale and alternatives: [ADR/0001-modular-monolith.md](ADR/0001-modular-monolith.md).

## 3. Mobile architecture

- **Structure:** feature-first. `lib/core/` (networking, config, theming, routing, error mapping) and `lib/features/{home,arena,track,fuel,profile}/{data,domain,presentation}`.
- **State management:** Riverpod 3.x. **Navigation:** go_router with a 5-tab shell. **HTTP:** dio with auth, request-id and error-mapping interceptors. See [ADR/0002-mobile-state-management.md](ADR/0002-mobile-state-management.md).
- **Environments:** `--dart-define-from-file` (`env/dev.json`, `env/staging.json`, `env/prod.json`; only `*.example.json` committed). Native flavors are added only if separate bundle IDs per environment are needed.
- **Bundle ID:** `dev.projectnext.app` as a **provisional** identifier (Founder answer, 2026-11-24). Final ID is fixed before App Store Connect registration and depends on OQ-009 (brand name). It is defined in one place per platform.
- **Local networking:** iOS uses `NSAllowsLocalNetworking` only (no blanket ATS exception). Android allows cleartext only in the debug network security config. Backend host per target: iOS simulator `localhost`, Android emulator `10.0.2.2`, physical devices LAN IP.
- **Local storage:** tokens in platform secure storage (Keychain / Android Keystore-backed). Health and nutrition data are not cached unencrypted outside the app sandbox (PRIVACY_BY_DEFAULT.md §4).

## 4. Backend conventions

| Area | Convention |
|---|---|
| Versioning | URL prefix `/api/v1`. Additive changes only within a version; breaking changes → `/api/v2` with an overlap period for old app builds |
| Errors | RFC 9457 `application/problem+json` with `type`, `title`, `status`, `detail`, plus `code` (stable machine string) and `request_id` |
| IDs | UUIDv7 (time-ordered) primary keys exposed in the API; no sequential IDs exposed |
| Time | Stored as `timestamptz` UTC; API uses ISO-8601 with offset. Day-based aggregates (nutrition, streaks) use the user's stored IANA time zone |
| Pagination | Cursor-based (`?cursor=…&limit=…`), opaque cursors |
| Idempotency | `Idempotency-Key` header accepted on create endpoints that award points or log entries (designed now, enforced from E3/E4) |
| Contracts | FastAPI-generated `openapi.json` committed; CI fails when it changes without a contract diff review |
| Config | `pydantic-settings`; `.env` is git-ignored, `.env.example` committed with placeholders only |
| Logging | Structured JSON logs with `request_id`; health/nutrition values and tokens are never logged |
| Health checks | `GET /api/v1/health` (liveness, no dependencies) and `GET /api/v1/health/ready` (checks DB) |

Details: [ADR/0004-api-versioning-and-errors.md](ADR/0004-api-versioning-and-errors.md).

### 4.1 Product rules enforced by the backend (Proposed, D-027 / D-043)

- `is_minor` (16–17) is derived from `birth_year_month` and checked server-side. Minors can't set calorie/macro targets and don't get discovery by strangers.
- Personal calorie/macro targets: adults only, optional, with a lower bound set after the C + health-safety review (RK-026). The API exposes no deficit or "remaining" fields.
- No Crew free-text chat in v1: there is no messages table and no message endpoint. Crew interactions are structured only.
- Account deletion: re-auth, export offer, deactivation, 30-day recovery window, then a scheduled hard-delete job (PRIVACY_BY_DEFAULT.md §5).
- Mobile permissions: Health read-only and camera (barcode) only. No Health write, no motion (PRIVACY_BY_DEFAULT.md §9).

## 5. Repository layout (single repo, D-016)

```
project-next/
├─ apps/mobile/            Flutter app            (created at Phase 2 gate)
├─ services/api/           FastAPI + Alembic      (created at Phase 2 gate)
├─ infra/local/            docker-compose.yml, .env.example
├─ docs/                   shared docs + per-workstream folders (existing)
├─ .github/workflows/      backend.yml, mobile.yml, security.yml
├─ Makefile                db-up, db-down, api, test, lint
└─ .pre-commit-config.yaml gitleaks, ruff, dart format
```

## 6. Local development and deployment

- **Local:** Docker Compose runs `postgres:18`. The API runs on the host via `uv run`. Flutter runs on the iOS simulator and Android emulator. No paid services. See [ADR/0005-local-development-infrastructure.md](ADR/0005-local-development-infrastructure.md).
- **Deployment (decided in E4, not now):** the API ships as a container image. Candidates to evaluate then: a PaaS (e.g. Fly.io, Render) or a small VPS, plus managed PostgreSQL with point-in-time recovery. Data residency must be checked against KVKK/GDPR before choosing a region (PRIVACY_BY_DEFAULT.md §7). Any spending needs Founder approval.

## 7. Git workflow and CI

- Branching and commits follow D-016: the governance session owns branches and commits. Engineering proposes changes in the working tree only.
- Proposed conventions once code exists: Conventional Commits, short-lived branches, squash merge, protected `main`.
- **CI (GitHub Actions):**
  - backend: ruff, pyright, import-linter, pytest against a Postgres service container, OpenAPI diff check
  - mobile: `flutter analyze`, `flutter test`
  - security: gitleaks on every push
  - iOS build: only on tags or manual runs, because macOS runner minutes cost more on private repositories

## 8. Testing strategy

| Layer | Tooling | Rule |
|---|---|---|
| Backend unit | pytest | Services tested without HTTP |
| Backend integration | pytest + httpx against a real Postgres | Each test runs in a transaction that is rolled back; no SQLite substitute |
| Migrations | Alembic upgrade → downgrade → upgrade in CI | Every migration is reversible or documented as not reversible |
| Contract | OpenAPI snapshot diff | Breaking changes need an ADR |
| Mobile | `flutter test` (unit + widget); `integration_test` from E3 | Real-device runs recorded in PHASE_STATUS before release |
| Security | gitleaks; dependency audit (`uv` / `pip-audit`, `dart pub outdated`) | Run in CI |

Test results are reported from actual runs only.

## 9. Infrastructure cost assumptions

| Item | Cost | Basis / status |
|---|---|---|
| Local development | 0 | Docker Desktop is free for small businesses under Docker's subscription terms (verify current terms); all other tools are open source |
| GitHub private repo + Actions | 0 at expected usage | Free-plan minute allowance; macOS minutes are the main risk |
| Apple Developer Program | USD 99 / year | Needed for TestFlight; Founder purchase decision |
| Google Play developer account | USD 25 one-time | Founder purchase decision |
| Production hosting + managed Postgres | Estimate USD 0–50 / month at beta scale | Assumption, not a quote; selected in E4 |
| Food data | 0 for the recommended starting sources | See FOOD_DATA_SOURCES.md; paid providers need Founder approval |
