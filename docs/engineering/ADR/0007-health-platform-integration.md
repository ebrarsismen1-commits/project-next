# ADR-0007: Health platform integration seam

- **Status:** Proposed · **Date:** 2026-11-24 · **Depends on:** OQ-003 (Founder)

## Decision
The architecture works with **or** without HealthKit / Health Connect in v1. This works because:
- every activity record carries `source` and `verification` metadata from day one, and
- platform health data enters through a dedicated client-side ingestion adapter that writes through the same `track` API as manual logs.

Full design for both outcomes: [../HEALTH_PLATFORM_INTEGRATION.md](../HEALTH_PLATFORM_INTEGRATION.md).

## Consequences
- If OQ-003 is answered "not in v1", nothing has to be rebuilt later. Only the adapter is added.
- If "yes in v1", the compliance load (AC-006, AC-014, Google Play Health Connect declaration) moves into Phase 3.
