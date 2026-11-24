# ADR-0007: Health platform integration seam

- **Status:** Proposed · **Date:** 2026-11-24 · **Scope set by:** D-019 (Approved for v1, feasibility required)

## Decision
- Manual and device activity share one model (`track.activities`, `track.daily_steps`) with `source`, `source_id` and `origin_app` metadata, using the C workstream's vocabulary (`MANUAL` / `DEVICE:<provider>`).
- Platform data enters through a client-side `HealthDataSource` adapter (HealthKit / Health Connect) and is uploaded through the same idempotent `track` API as manual logs. Read-only; no write-back in v1.
- Overlap merging keeps raw rows (`merged_into_id`), so C3's trust and precedence rules can change without losing data.

Full design: [../HEALTH_PLATFORM_INTEGRATION.md](../HEALTH_PLATFORM_INTEGRATION.md).

## Alternatives
| Option | Why not chosen |
|---|---|
| Server-side aggregation services (e.g. a third-party wearable API) | Cost, extra data processor, unnecessary for on-device platforms |
| Separate tables for manual vs device data | Duplicate logic for challenge scoring and dedup |
| Write-back to the platforms in v1 | Extra permissions and compliance work without a v1 need |

## Consequences
- The compliance work (AC-006, AC-009, AC-014, Google Play declaration) is part of v1.
- The plugin choice is deferred to the feasibility study (RK-012).
