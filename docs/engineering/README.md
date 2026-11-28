# Engineering — Project Next

- **Maintainer:** Engineering workstream (E1–E4)
- **Last updated:** 2026-11-24
- **Status:** Every document in this folder is `Proposed` unless it restates a Founder-approved `D-` decision. Only the Founder sets `Approved` (see [../README.md](../README.md#decision-status-lifecycle)).
- **Phase context:** Project is in Phase 0 (governance). Per D-016 and the governance session's instruction, no Flutter/FastAPI code is created until the Phase 2 gate opens. These are architecture drafts only.

Engineering decision IDs use the `ED-` prefix so they don't collide with shared `D-` entries.

| Document | Purpose | Status |
|---|---|---|
| [ENVIRONMENT_ASSESSMENT.md](ENVIRONMENT_ASSESSMENT.md) | Local machine and toolchain inventory (observed facts) | Observed 2026-11-24 |
| [ARCHITECTURE.md](ARCHITECTURE.md) | System architecture, module boundaries, repo layout, conventions | Proposed |
| [ADR/](ADR/) | Architecture Decision Records with trade-offs | Proposed |
| [PRIVACY_BY_DEFAULT.md](PRIVACY_BY_DEFAULT.md) | Technical design for D-008 / R-003 | Proposed |
| [FOOD_DATA_SOURCES.md](FOOD_DATA_SOURCES.md) | Nutrition data provider evaluation (RK-006) | Proposed |
| [HEALTH_PLATFORM_INTEGRATION.md](HEALTH_PLATFORM_INTEGRATION.md) | HealthKit / Health Connect design and feasibility scope (D-019) | Proposed |
| [ENGINEERING_DECISION_LOG.md](ENGINEERING_DECISION_LOG.md) | ED- decisions, proposed shared-doc changes, engineering risks | Proposed |
| [E1_IMPLEMENTATION_PLAN.md](E1_IMPLEMENTATION_PLAN.md) | Step plan to execute once the Phase 2 gate opens | Proposed |
| [DEPLOY.md](DEPLOY.md) | API container, production settings, environment, health, local run (T-5) | Local only |
| [BACKUP_AND_RESTORE.md](BACKUP_AND_RESTORE.md) | Backup plan, restore steps, purge-list gap (T-5) | Notes |

| [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) | Data model v1 (Phase 2 deliverable 1; C review: docs/challenge/DATA_MODEL.md) | Proposed |
| [openapi/openapi-v1.draft.yaml](openapi/openapi-v1.draft.yaml) | OpenAPI 3.1 draft (deliverable 2; validated with openapi-spec-validator) | Proposed |
| [ADR/0006-authentication-approach.md](ADR/0006-authentication-approach.md) | Auth decision, ready for the Phase 2 gate (deliverable 3) | Proposed |
| [ADR/0008-hosting-and-analytics.md](ADR/0008-hosting-and-analytics.md) | Hosting, observability, analytics with cost estimates (deliverable 5) | Proposed |

Not yet written: `SECURITY.md` (E2 threat model).
