# Engineering Decision Log

- **Maintainer:** Engineering workstream
- **Last updated:** 2026-11-24
- IDs use the `ED-` prefix. All entries are `Proposed` until the Founder approves them at the Phase 2 gate. Changes to shared documents are proposed here and sent to the governance session; they are not edited directly (D-016).

## Decisions

| ID | Decision | Status | Reference |
|---|---|---|---|
| ED-001 | Modular monolith, one Postgres schema per module, boundaries enforced by import-linter | Proposed | ADR-0001 |
| ED-002 | Flutter: Riverpod 3.x, go_router, dio, feature-first layout, hand-written DTOs + OpenAPI diff | Proposed | ADR-0002 |
| ED-003 | Python 3.14 + uv; SQLAlchemy 2.1 async + psycopg 3; Alembic; ruff/pyright | Proposed | ADR-0003 |
| ED-004 | `/api/v1` path versioning; RFC 9457 problem+json with stable `code`; `X-Request-ID` | Proposed | ADR-0004 |
| ED-005 | Local Postgres 18 via Docker Compose; API on host; no paid services | Proposed | ADR-0005 |
| ED-006 | First-party auth (email/password, Argon2id, short JWT + rotating refresh tokens); social login only together with Sign in with Apple | Proposed — needs Founder decision | ADR-0006 |
| ED-007 | Shared activity model for manual + device data, client-side health adapters, read-only import, no write-back | Proposed | ADR-0007, HEALTH_PLATFORM_INTEGRATION.md |
| ED-008 | Data classes S/A/P/I with deny-by-default access; goal-relative sharing only; no sensitive data in logs or analytics | Proposed | PRIVACY_BY_DEFAULT.md |
| ED-009 | Layered food data: own curated TR core + Open Food Facts (packaged) + USDA fallback; per-item source/licence | Proposed | FOOD_DATA_SOURCES.md |
| ED-010 | Provisional bundle ID `dev.projectnext.app`; final ID fixed before App Store Connect registration (depends on OQ-009) | Founder answer 2026-11-24 (provisional) | ARCHITECTURE.md §3 |

## Proposed changes to shared documents (for the governance session)

| # | Document | Proposed change |
|---|---|---|
| P-1 | RISK_REGISTER | **New risk:** TürKomp reuse rights unknown; the best Turkish generic-food source may be unusable commercially. Likelihood Medium, impact High, owner E1. Mitigation: request permission; fallback to own curated data |
| P-2 | RISK_REGISTER | **New risk:** ODbL share-alike obligations from Open Food Facts if a derived database is made public. Likelihood Low, impact Medium. Mitigation: keep OFF data in a separate table, attribute it, legal check |
| P-3 | RISK_REGISTER | **New risk:** first-party auth means we own security-critical code (password reset, token handling, rate limiting). Likelihood Medium, impact High. Mitigation: threat model in E2, standard libraries only, security review |
| P-4 | RISK_REGISTER, RK-013 | Mitigation detail: raw rows kept with `merged_into_id`; precedence rules decided jointly by E1 and C3 |
| P-5 | APPLE_COMPLIANCE_MATRIX | AC-006, AC-009 and AC-014 move from "Not assessed" to "Applies" because of D-019. Add a separate Google Play matrix (Health Connect declaration, Data safety form) |
| P-6 | PRD §4 | Auth provider: link to ADR-0006 (Proposed). Food data source: link to FOOD_DATA_SOURCES.md (Proposed) |

## Questions for the governance session

| # | Question | Why it matters |
|---|---|---|
| Q-1 | May Engineering build a throwaway HealthKit / Health Connect feasibility prototype (RK-012) before the Phase 2 gate, outside `apps/` and uncommitted? | RK-012 says the feasibility study is due in Phase 1, but D-016 instruction says no code before Phase 2 |
| Q-2 | Who contacts TAGEM / TürKomp about licensing, and when? | External communication needs Founder approval (D-022 spirit) |
| Q-3 | Confirm target regions (TR + EU?) and minimum age (18+?) from OQ-010 | Affects GDPR scope, consent design and hosting region |
| Q-4 | Which real devices are available for testing (iPhone model, Android devices, any watch)? | Feasibility study and release testing |
