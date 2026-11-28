# GPS activity API: design draft (D-076)

**Status:** DRAFT by Engineering 2, 2026-11-28, aligned with Challenge `docs/challenge/GPS_RECORDING.md` §2.1, §3.3 and §4.3 (Proposed). **Not built.** It waits for governance. Where this draft and that spec differ, the spec wins.

## Scope

- One new endpoint creates an activity from an in-app GPS recording: run, walk or ride (D-076).
- It reuses `track.activities`, so par, challenges and Crew totals keep reading one table. It adds:
  - source `APP:gps` (trust DEVICE_SOURCED), with `source_id` = the client's recording UUID, which is also the `Idempotency-Key`;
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
  "recording_id": "0f26ce9d-…",        // = source_id = Idempotency-Key
  "points": [                          // UNTRIMMED raw points, §2.1 format (the server computes, then trims)
    {"lat": 40.99, "lon": 29.03, "acc": 5, "alt": 12.0, "speed": 3.1, "ts": 1795849200000,
     "simulated": false, "accessory": null}   // null = unknown, never a signal (G-P3)
  ],
  "pauses": [[t0_ms, t1_ms]],          // manual and auto pauses
  "client": { "rejected": {"inaccurate": 3, "out_of_order": 0, "jump": 1} } // diagnostics only
}
```

**Response:** the activity as `GET /track/activities` returns it (`source: "APP:gps"`), plus `route_stored: true|false`.

**Errors**, one code each:

| Status | Code | When |
|---|---|---|
| 422 | `gps_implausible` | Fails Challenge's speed, gap or spoof rules. The activity is kept as unverified, or not kept at all, per the spec. |
| 422 | `idempotency_key_reused` | The key was already used for a different entry. |
| 403 | `consent_required` | The new location consent purpose is off. |
| 413 | `route_too_large` | The route exceeds the size cap. |

## Storage

- `track.activities`: a new row with `source='APP:gps'` and `distance_m` / `duration_s` from the server's own recomputation, not the client's summary.
- `track.gps_routes(activity_id PK FK, user_id, segments jsonb, point_count, bbox, created_at)`:
  - **Owner-only.**
  - Never joined into Crew, board, feed or challenge reads. The Arena modules get no grant on this table, enforced at the DB role level like `fuel.*` (PRIVACY_BY_DEFAULT).
  - Deleted with the activity and with the account (D-066 purge).
  - Included in the data export (S-535).
- **Order on the server (§4.3):** compute distance and moving time from the raw points, run G-P1 to G-P3, and only then trim 200 m at each end before storing the route.
- **Minors (D-069, D-076):** points are processed in memory only and never persisted. The response says `route_stored: false`, and only totals are kept.
- **Client:** the on-device trim and polyline are display-only and never scoring inputs. The crash-safe file stays on the phone until the server acknowledges the upload (§3.3, late uploads).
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
