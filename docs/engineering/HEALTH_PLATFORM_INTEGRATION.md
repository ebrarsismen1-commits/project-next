# Health Platform Integration — Both OQ-003 Outcomes

- **Maintainer:** Engineering workstream
- **Status:** `Proposed`. OQ-003 (HealthKit / Health Connect in v1?) is **Open** with the Founder. This document designs for both answers.
- **Related:** ADR-0007, AC-006, AC-009, AC-014, PRIVACY_BY_DEFAULT.md
- **Last updated:** 2026-11-24

## 1. Shared foundation (built in both cases)

Every `track.activities` row carries:

| Field | Values | Purpose |
|---|---|---|
| `source` | `manual`, `healthkit`, `health_connect` (later: other providers) | Provenance |
| `source_record_id` | Platform UUID / record ID, nullable | De-duplication on re-import |
| `verification` | `self_reported`, `device_recorded` | Challenge rules can weigh or require verified data (C workstream) |
| `recorded_device` | Optional, coarse (e.g. "watch") | Display only |
| `started_at`, `ended_at`, `timezone` | | Overlap detection |

Duplicate prevention:
- Unique index on `(user_id, source, source_record_id)`.
- An overlap check flags manual entries that overlap device-recorded ones in time and activity type. They are flagged, not dropped.

The mobile app gets a `HealthDataSource` interface in `lib/core/health/`. The v1 implementation is a no-op.

## 2. Option A — Not in v1

- Manual logging only. All activity is `self_reported`.
- No HealthKit entitlement or health permission strings. Fewer App Privacy and Data safety disclosures. AC-006 is mostly N/A for platform data, but nutrition data is still sensitive (D-008).
- **Risk for challenges:** self-reported data is easier to game (relevant to RK-011 baseline sandbagging). The C workstream should design anti-abuse rules that don't rely on device data.
- **Later:** add the adapter without schema changes.

## 3. Option B — In v1 (read-only import)

| Area | Design |
|---|---|
| Scope | Read-only import of workouts (type, duration, distance, energy). No write-back to the platform in v1. No continuous heart-rate or sleep data unless a feature needs it (minimisation) |
| iOS | HealthKit capability + entitlement; `NSHealthShareUsageDescription` purpose string (AC-014); per-type read permission. HealthKit does not tell the app whether read access was denied, so the UI must handle "no data" gracefully |
| Android | Health Connect permissions declared per data type; Google Play requires a health permissions declaration and a policy-compliant privacy policy (verify current Play policy) |
| Sync | Client-side incremental sync (platform anchors / change tokens), batched upload to `POST /api/v1/track/activities:batch` with `Idempotency-Key`; server de-duplicates on `source_record_id` |
| Background | Foreground sync on app open in v1. Background delivery is a later enhancement (more permission and battery complexity) |
| Privacy | Imported data is class S/A (PRIVACY_BY_DEFAULT.md §1). Separate consent per data type; not used for advertising or data mining; not stored in iCloud (Apple 5.1.3, re-check current text) |
| Flutter | Choose a plugin at the Phase 3 gate after checking maintenance status, supported data types and its privacy manifest (AC-009). No plugin is selected now |
| Effort | Roughly one extra engineering iteration plus compliance work, mainly in Phase 3 testing on real devices |

## 4. Recommendation

**Option A for v1, with the Section 1 foundation built from the start.** This keeps the v1 compliance surface smaller and makes Option B an additive change.

The Founder may prefer Option B if challenge fairness (verified data) is central to the differentiator (OQ-002, DD-002 "The Fair Race"). That trade-off is product-level and is escalated through governance.
