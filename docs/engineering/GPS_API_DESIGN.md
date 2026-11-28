# GPS activity API: design draft (D-076)

**Status:** DRAFT by Engineering 2, 2026-11-28. **Not built.** It waits for Challenge's `GPS_RECORDING.md` (trust, plausibility, spoofing) and Brand's screens and copy. Field names and limits below are proposals, to be aligned with that spec before any migration.

## Scope

- One new endpoint creates an activity from an in-app GPS recording: run, walk or ride (D-076).
- It reuses `track.activities`, so par, challenges and Crew totals keep reading one table. It adds:
  - a new `source` value, `GPS`;
  - an owner-only route table.
- Manual logs (`POST /track/activities`, D-073 limits) and HealthKit imports are unchanged.

## Endpoint

`POST /api/v1/track/gps-activities` returns 201. The `Idempotency-Key` header is required (ADV-24): a retry from the phone's crash-safe file never creates a duplicate.

```jsonc
{
  "activity_type": "RUN",              // RUN | WALK | RIDE (+ HIKE if Brand adds it)
  "started_at": "2026-11-28T07:00:00Z",
  "ended_at":   "2026-11-28T07:31:12Z",
  "timezone": "Europe/Istanbul",
  "summary": {
    "distance_m": 5012.4,              // client value; the server recomputes from the route (see Trust)
    "moving_s": 1803,
    "elapsed_s": 1872,
    "pause_count": 2
  },
  "route": {                           // omitted for minors (the client also never sends it)
    "encoding": "polyline5",           // Google polyline, 1e-5 precision (lib/core/gps_recording.dart)
    "segments": ["_p~iF~ps|U…", "…"],  // one string per moving segment (pauses are gaps)
    "timestamps_ms": [[0, 3000, …], …],// per point, relative to started_at, for speed checks
    "accuracy_m": [[5, 6, …], …],      // per point, rounded to whole metres
    "trimmed_m": 200                   // the client already cut 200 m at each end (D-076)
  },
  "client": { "rejected": {"inaccurate": 3, "out_of_order": 0, "jump": 1} } // diagnostics only
}
```

**Response:** the activity as `GET /track/activities` returns it (`source: "GPS"`), plus `route_stored: true|false`.

**Errors**, one code each:

| Status | Code | When |
|---|---|---|
| 422 | `gps_implausible` | Fails Challenge's speed, gap or spoof rules. The activity is kept as unverified, or not kept at all, per the spec. |
| 422 | `idempotency_key_reused` | The key was already used for a different entry. |
| 403 | `consent_required` | The new location consent purpose is off. |
| 413 | `route_too_large` | The route exceeds the size cap. |

## Storage

- `track.activities`: a new row with `source='GPS'` and `distance_m` / `duration_s` from the server's own recomputation, not the client's summary.
- `track.gps_routes(activity_id PK FK, user_id, segments jsonb, point_count, bbox, created_at)`:
  - **Owner-only.**
  - Never joined into Crew, board, feed or challenge reads. The Arena modules get no grant on this table, enforced at the DB role level like `fuel.*` (PRIVACY_BY_DEFAULT).
  - Deleted with the activity and with the account (D-066 purge).
  - Included in the data export (S-535).
- **Minors (D-069, D-076):** the route is never stored, even if sent. The server drops `route` before insert and returns `route_stored: false`. Only totals are kept.
- **Size cap (proposed):**
  - 20,000 points in total and 1 MB of request body;
  - the client thins to 1 point per 2–3 s at steady pace before upload.
- **Retention:** same as activities. No separate analytics copy, no third-party map tiles. The app draws the route itself in Pist style.

## Read

`GET /api/v1/track/gps-activities/{id}/route` serves the owner only and returns `segments`. Everyone else gets 404, never 403, so the route's existence doesn't leak.

## Trust (hooks for Challenge's spec)

- The server recomputes distance and moving time from the route with the same haversine, accuracy and jump filters as the client (`GpsRules`). The two must agree within a tolerance, which the spec will set.
- The client's per-sport thresholds are provisional: RUN max 12 m/s, WALK 4, RIDE 25; auto-pause below 0.6, 0.3 and 1.0 m/s.
- Candidate spoof and plausibility signals for the spec:
  - teleport jumps;
  - constant speed with zero variance;
  - accuracy that is always exactly the same;
  - timestamps on a perfect grid;
  - overlaps with HealthKit workouts in the same window (O-1..O-6 precedence).
- A GPS activity and a HealthKit workout covering the same time are deduplicated by the existing overlap rules. GPS is first-party, so its precedence is set by Challenge.

## Consent and privacy

- New consent purpose: `LOCATION_RECORDING`. The legal text is pending counsel, like the other purposes. Without it, the record button prompts for consent first; the API refuses with `consent_required`.
- Done on the client:
  - When In Use only, with background updates only during a session (`ios/Runner/AppDelegate.swift`, `LocationBridge`);
  - `UIBackgroundModes: location`;
  - `NSLocationWhenInUseUsageDescription` (a placeholder until Brand's copy);
  - PrivacyInfo: `NSPrivacyCollectedDataTypePreciseLocation`, linked, app functionality, not tracking.
