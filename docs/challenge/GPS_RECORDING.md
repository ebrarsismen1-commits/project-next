# In-App GPS Recording: Trust, Counting and Privacy Rules (C3)

| Field | Value |
|---|---|
| Document | `docs/challenge/GPS_RECORDING.md` |
| Status | **Proposed** (2026-11-28). Written for D-076 so Engineering can build test-first. Every constant marked `[C3]` is an unvalidated placeholder: no real GPS recording has been measured yet. |
| Related | D-076 (amends D-019), D-071, D-017; `ANTI_CHEAT.md` Parts 2–7; `CHALLENGE_RULES.md` §4, R-TIME-5, R-ACT-*, R-MIN-*; `SCORING_SPEC.md` |
| Scope | Run, walk, hike and ride recorded live in the app on iOS (D-071). Swim is out of scope because GPS does not work in water. |

This document covers only the engine and trust side. The screens, the CoreLocation channel, the permission strings and the consent text belong to Engineering, Brand and counsel. Where a rule here needs one of them, it says so.

## 0. Summary

1. A recording is a new source, `APP:gps`, with trust level `DEVICE_SOURCED`. It is **not** verified: the phone controls the data, and the location can be faked.
2. The **server** computes distance and moving time from the raw points. Client totals are only for display while recording.
3. If the same workout also arrives from HealthKit (for example from an Apple Watch), the existing overlap rules O-1…O-4 merge them. The `APP:gps` record wins, and values are never added or maxed.
4. The plausibility rules P-1, P-2 and P-4 are reused, and three GPS rules are added: G-P1 point quality, G-P2 jumps and gaps, and G-P3 spoofing signals.
5. Counting rules stay the same as for any session: the whole recording goes to its start day, nothing is split, and the daily cap applies.
6. Only the owner can see the route. No board, Crew, dispute or audit record ever includes it. For minors, the route is not stored (see §4.2 and OQ-G1).

## 1. Source and trust

### 1.1 Origin

| Field | Value for an in-app recording |
|---|---|
| `source` | `APP:gps` (new value next to `MANUAL` and `DEVICE:*`) |
| `source_id` | The client's recording UUID, created when the user presses Start. It is also the idempotency key for the upload (`(user_id, source, source_id)` is unique, as for devices). |
| `trust` | `DEVICE_SOURCED` (ANTI_CHEAT Part 2). Not `VERIFIED`: the client writes the points and can fake them. |
| `family` | run, walk, hike → `WALK_RUN`; ride → `CYCLE` |
| `started_at`, `ended_at` | From the first and last accepted point, not from the button presses. |
| `duration_min` | **Moving time** (§2.4), not elapsed time. |
| `distance_km` | Server-computed (§2.3). |
| `first_seen_at` | Server-set on first insert (Part 3 Q1), as for every record. |

- Client totals (distance, pace, time) and client flags are **not** trust signals, in the same way as `recordingMethod` (Part 2).
- Trust level changes only holds and markers. It never changes a score: there is no "GPS bonus".

### 1.2 Precedence against other sources

The O-1 rule (same family, time overlap ≥ 50 % of the shorter record) applies unchanged. O-3 gets one new step:

| Step | Rule |
|---|---|
| O-3(a) | `DEVICE_SOURCED` (now `DEVICE:*` **and** `APP:gps`) over `SELF_REPORTED`. |
| **O-3(a′) new** | Among `DEVICE_SOURCED` records, `APP:gps` comes before `DEVICE:*`. Reason: only for `APP:gps` does the server hold the raw points, so it can run its own plausibility checks. This is not a claim that the phone measures better than a watch. |
| O-3(b)–(d) | Unchanged: workout summary over sample-only, then earliest `first_seen_at`, then lowest id. |

| Case | Result |
|---|---|
| The user records a run in the app **and** on an Apple Watch with the Workout app | The HealthKit copy arrives as `DEVICE:healthkit`. O-1 groups the two; `APP:gps` is canonical and the HealthKit record gets `merged_into_id`. The counted values are those of `APP:gps` as they are (O-4). |
| The overlap is below 50 % | Both count (the existing residual, ADV-13). No GPS-specific exception. |
| A manual entry overlaps an `APP:gps` record | O-5: the manual entry is held and the user is asked "Is this the same workout?". |
| The recording is a run and the overlapping HealthKit record is a strength session | O-6 (different families): both are kept and flagged `OVERLAP_DIFFERENT_TYPE`. |
| The canonical `APP:gps` record is on hold (§2) | It still stays canonical. The merged HealthKit record does **not** take its place, because otherwise any hold could be bypassed by also recording on a watch. If the user deletes the `APP:gps` record, the group is re-evaluated and the HealthKit record can become canonical. |

### 1.3 Our own workouts coming back through HealthKit

D-076 does not say whether the app writes its recordings to HealthKit. Either way:

- **R-GPS-HK-1.** At HealthKit import, every sample or workout whose `HKSource.bundleIdentifier` is our own app is **skipped**. It is not imported, so it is never merged and never counts twice.
- If Engineering does write to HealthKit, it stores the UUID of the written `HKWorkout` on the `APP:gps` record so that the import can also skip it by UUID. This is a second safeguard, needed because the bundle ID check depends on the platform.

## 2. Plausibility

All checks run **on the server** on the raw points. The client may show live estimates, but the server's result is the only one that counts.

### 2.1 Raw point format (upload contract input for Engineering)

For each point: `t` (UTC, ms), `lat`, `lon`, `h_acc` (m), `speed` (m/s, may be −1), `course` (may be −1), `alt`, `v_acc`, `simulated` (`CLLocationSourceInformation.isSimulatedBySoftware`, iOS 15+), `accessory` (`isProducedByAccessory`). `simulated` and `accessory` are per-point flags. When `sourceInformation` is missing, the client sends `null`, not `false`, and a `null` is never a signal. The client uploads the **untrimmed** raw points: trimming (§4.3) happens on the server after the distance is computed. A client-side polyline is for display only and is never the input to scoring. The client sends at most 1 point per second `[C3]`. A recording has at most 6 h × 3,600 points (P-4 limit).

### 2.2 G-P1 Point quality

| Rule | Value `[C3]` | Effect |
|---|---|---|
| Invalid point | `h_acc < 0` | Dropped |
| Low accuracy | `h_acc > 25 m` | Dropped from distance; the time still runs |
| Duplicate time | The server first sorts points by `t`; a point with the same `t` as the one before it is dropped | Dropped |
| Too few points | Fewer than 60 accepted points, or accepted points cover < 50 % of moving time | Record saved for the user, **held** for challenges with reason `GPS_LOW_QUALITY` |

### 2.3 G-P2 Distance, jumps and gaps

The distance is the sum of the haversine distances between consecutive accepted points, except for the segments below.

| Segment | Rule `[C3]` | Effect |
|---|---|---|
| Jump | Segment speed above the sport ceiling: walk/hike 4 m/s, run 8 m/s, ride 25 m/s | Not counted (neither distance nor moving time) |
| Short gap | 10–120 s between accepted points, implied speed under the ceiling | Straight-line distance counts |
| Long gap | > 120 s between accepted points | No distance counts for the gap. If it is not an auto-pause (§2.4), the time counts as elapsed only |
| Gap share | Distance from short gaps > 25 % of the total distance | Marker `GPS_GAPS` (owner only); no hold |
| Bad recording | Jumps + long gaps > 50 % of the elapsed time | **Hold**, reason `GPS_LOW_QUALITY` |

### 2.4 Auto-pause and stationary detection

| Rule | Value `[C3]` |
|---|---|
| Auto-pause starts | Speed derived from points < 0.5 m/s (walk, run, hike) or < 1.0 m/s (ride) for ≥ 10 s |
| Auto-pause ends | Speed above the same value for ≥ 3 s |
| Stationary recording | Every point of a 5-minute window stays within 50 m of the window's first point → that window counts as paused (measured from the first point, not start-to-end, so laps of a small loop are not paused) |
| Manual pause button | Always counts as paused |
| Moving time | Elapsed time − paused time − jump segments. This is the `duration_min` used for `ACTIVE_MINUTES` and `SESSIONS`. |

Auto-pause runs on the server too, so that someone who leaves the phone on a table cannot collect `ACTIVE_MINUTES`.

### 2.5 Session-level holds (reuse of Part 4)

| Rule | Applies to `APP:gps` as |
|---|---|
| P-1 walk/run | Average **moving** pace < 2:50 min/km over > 3 km → hold |
| P-2 ride | Average **moving** speed > 55 km/h over > 10 km → hold |
| P-4 duration | Elapsed time > 6 h → the client stops the recording at 6 h; the server holds anything longer |
| P-6 overlap | Unchanged (manual entries only) |

### 2.6 G-P3 Spoofing signals

| Signal | Definition `[C3]` | Strength |
|---|---|---|
| S-SIM | Any accepted point with `simulated = true` | **Strong** |
| S-CONST | Run/walk: coefficient of variation of segment speed < 0.03 over ≥ 10 moving minutes | Weak |
| S-LINE | ≥ 1 km in which every point is within 2 m of one straight line | Weak (straight roads exist) |
| S-ACC | All accepted points have exactly the same `h_acc`, and `alt` never changes over ≥ 10 min | Weak |
| S-TICK | Time gaps between points have zero variance (for example exactly 1,000 ms) over ≥ 10 min | Weak |
| S-TELEPORT | Start point is > 200 km from the previous recording's end point, and less time has passed than a 900 km/h trip would need | Weak |

| Result | Action |
|---|---|
| S-SIM | Not counted in challenges, and **confirm is not offered** (the platform itself reports a fake location). The record stays in the personal log. The user sees neutral copy and can appeal once (Part 7). Reason `GPS_SIMULATED`. |
| 2 or more weak signals | **Hold** (Part 4): edit, delete or confirm. A confirmed record counts with the `SELF_CONFIRMED` marker and can be disputed. Reason `GPS_PATTERN`. |
| 1 weak signal | Review signal only, no hold, no marker. |
| `accessory = true` | Not a signal (an external GPS device is allowed). Recorded for audit context only. |

- Copy (Brand): the same neutral line as other holds, "We couldn't count this workout yet. Check or edit it". The user is never told which signal fired, because that would teach how to avoid it.
- Hold and marker visibility for 16–17-year-olds stays as in R-MIN-5: only they see it.
- **Damage bound** (Part 4) holds here too. A fake recording is capped by the daily cap and by 100 % per challenge, like any record. These checks catch obvious fakes; they do not make results fraud-proof.

### 2.7 Edits

| Change | Rule |
|---|---|
| Values (distance, time) | Not editable, as for device records. The user can delete. |
| Type within a family (run ↔ walk ↔ hike) | Allowed; the record is re-checked (P-1 and the jump ceiling depend on the type) |
| Type across families (ride ↔ run) | Allowed only before the recording is uploaded, otherwise not allowed: the user deletes the record and logs it manually. Reason: a ride that is relabelled as a run would bypass P-1. |
| Deletion | As in Part 5. It deletes the route at the same time (§4.4). |

## 3. What counts

### 3.1 Metrics

| Metric | `APP:gps` contributes |
|---|---|
| `DISTANCE_WALK_RUN` | Server distance of walk, run and hike recordings |
| `DISTANCE_CYCLE` | Server distance of ride recordings |
| `DISTANCE_SWIM` | Nothing (swim is out of scope) |
| `ACTIVE_MINUTES` | Moving time (§2.4) |
| `SESSIONS` | 1 if moving time ≥ 10 min (existing `session_min_minutes`) |
| `STEPS` | Nothing. Steps come only from the declared step source (R-MET-4). |

- **Product decision (governance, 2026-11-28):** a recording counts only toward distance- and minute-based pars and challenges, never steps. It is **not** subject to the manual-entry limits (ANTI_CHEAT Part 6, built under G-7 / D-073), because it is not a manual entry. Replays are bounded by the `source_id` idempotency key (GPS-01). There is no count limit on recordings in v1. Uploads go through the general API rate limit.
- Pace and speed are shown to the owner only. They are never a competition metric (CHALLENGE_RULES §4.2).
- Energy (calories) is never computed or shown from a recording in any challenge context (D-017).

### 3.2 Minimum length

| Rule | Value `[C3]` |
|---|---|
| Too short to save | Moving time < 60 s **or** distance < 0.1 km: the app offers to discard it; if saved anyway, it is stored but contributes 0 |
| Session minimum | Unchanged: 10 min of moving time for `SESSIONS` |
| Distance or minutes minimum | None beyond the "too short to save" rule |

### 3.3 Midnight and window boundaries

No new rule; the existing ones apply to the recording as one record:

- **R-TIME-5 / CD-013:** a recording that spans local midnight goes entirely to its **start** day, without splitting.
- A recording that starts before the participant's window does not count, even if it ends inside it. One that starts inside the window and ends after it counts fully.
- The start day's pause, the daily cap (R-PGR-1) and the late-join rule (R-LATE-2) apply as for any record.
- The start time is the first accepted point (§1.1), so pressing Start before midnight while standing still does not move the start day.
- **Late upload:** a recording that reaches the server after the grace snapshot does not change that challenge (R-GRACE-4). If `first_seen_at − started_at` is more than 72 h, it gets the "late sync" marker (Part 5). The client should keep a recording locally until the server confirms it.

## 4. Privacy rules for the engine

### 4.1 Who sees what

| Data | Owner (adult) | Crew, boards, results | Dispute view | Audit |
|---|---|---|---|---|
| Route (points, polyline) | Yes | **Never** | **Never** | **Never** |
| Start and end location | Trimmed (§4.3) | Never | Never | Never |
| Distance, moving time | Yes | Only as the counted `contribution` under the existing visibility rules (API_CONTRACT §4, A-20) | Distance, moving time and a `source = APP:gps` marker | No values (Part 7) |
| Pace, speed | Yes | Never | Never | Never |
| Plausibility reasons | Yes (neutral copy) | Hold or `SELF_CONFIRMED` marker only, as today | As today | Rule ID only |

- An Arena payload that contains a route field, a coordinate or a pace value is a bug (test GPS-27).
- Server logs, crash reports and analytics events never contain coordinates.

### 4.2 Minors (16–17)

D-076: "minors' routes are not stored (only totals)".

- **R-GPS-MIN-1.** For a minor, the server processes the uploaded points **only in memory** during the upload request: it computes distance, moving time, holds and signals, then stores the totals and the rule outcomes. Points are never written to the database, logs, queues or backups.
- The app shows a minor no route map after the recording, only the totals.
- On-device route display during the live recording is allowed (it never leaves the phone), unless counsel says otherwise.
- **Open question OQ-G1** (for governance and compliance): does in-memory processing on the server meet "not stored"? If not, the fallback is on-device computation with the same algorithm, sending only totals and signal flags. The trust of a minor's recording is then the same as `SELF_REPORTED` for holds, because the server cannot check the points.

### 4.3 Start and end trimming

- **R-GPS-TRIM-1.** Before the route is stored, the points within the first and the last **200 m** `[C3]` of the path are removed. The distance is computed **before** trimming, so trimming never lowers the counted distance. The trimmed distance is stored as a number so that recomputing stays possible.
- If the whole route is shorter than 400 m, no route is stored, only the totals.
- Trimming does not protect a home that lies in the middle of a route. Fixed privacy zones set by the user (for example home and work) are a possible later step; they are not in v1 unless Brand or counsel asks for them.

### 4.4 Retention, export and deletion (proposal for Engineering and compliance)

| Item | Proposal `[C3]` |
|---|---|
| Raw points (adult) | Kept until the later of 30 days after the recording and the grace end of every challenge the record counted in. After that, only a simplified display polyline (owner only) is kept, and the raw points are deleted. |
| Display polyline | Kept while the activity exists |
| Totals | Like any other activity |
| Export | The owner's data export includes the route as GPX (the display polyline, or the raw points while they exist) |
| Deleting the activity | Deletes the route and the points at once (hard delete, not soft delete) |
| Deleting the route only | Allowed: the owner can remove the map and keep the totals; the totals still count |
| Account deletion | Deletes all routes and points |
| Withdrawing location consent | Stops new recordings; existing records and their totals stay. Whether existing routes must also be deleted is for counsel. |

The retention period and the export format need confirmation in `docs/compliance` and `docs/engineering`, which this document does not edit.

## 5. Constants (all `[C3]`)

| Constant | Value |
|---|---|
| `gps_max_hz` | 1 |
| `gps_min_h_acc_m` | 25 |
| `gps_min_points` | 60 |
| `gps_min_coverage` | 0.50 |
| `gps_jump_mps` | walk/hike 4, run 8, ride 25 |
| `gps_short_gap_s` | 10–120 |
| `gps_gap_share_marker` | 0.25 |
| `gps_bad_share_hold` | 0.50 |
| `gps_autopause_mps` | walk/run/hike 0.5, ride 1.0 |
| `gps_autopause_enter_s` / `exit_s` | 10 / 3 |
| `gps_stationary_m_per_5min` | 50 |
| `gps_const_cv` | 0.03 over ≥ 10 min |
| `gps_line_m` | 2 m over ≥ 1 km |
| `gps_teleport_kmh` | 900 |
| `gps_min_save_s` / `gps_min_save_km` | 60 / 0.1 |
| `gps_trim_m` | 200 |
| `gps_raw_retention_days` | 30 (+ grace rule) |

These go into the registry as a new `gps` section. They have no effect on scoring outcomes for identical records, but they do change which records count, so the first release with this section needs a scoring version step under R-VER-2. Governance chooses the version together with CD-045.

## 6. Test IDs

Type codes as in TEST_MATRIX: U unit, P property, I integration, R regression.

| ID | Case | Expected | Rule | Type |
|---|---|---|---|---|
| GPS-01 | Same upload sent twice with one `source_id` | One activity | §1.1 | I |
| GPS-02 | Client sends distance 10 km, points give 7.2 km | 7.2 km stored and counted | §1.1, §2.3 | U |
| GPS-03 | App run + Watch HealthKit run, 90 % overlap | `APP:gps` canonical; HealthKit `merged_into_id`; values not summed or maxed | O-3(a′), O-4 | U, I |
| GPS-04 | Same as GPS-03, overlap 40 % | Both count | O-1 | U |
| GPS-05 | Manual 30 min run overlapping an `APP:gps` run | Manual held, "same workout?" | O-5 | I |
| GPS-06 | `APP:gps` canonical is held; HealthKit copy exists | Nothing counts until resolved; HealthKit copy does not take over | §1.2 | U |
| GPS-07 | GPS-06, then the user deletes the `APP:gps` record | Group re-evaluated; HealthKit record canonical | §1.2 | I |
| GPS-08 | HealthKit import contains a workout written by our own bundle ID | Skipped | R-GPS-HK-1 | U |
| GPS-09 | Points with `h_acc` −1 and 40 m | Dropped from distance; time still runs | G-P1 | U |
| GPS-10 | 50 accepted points | Hold `GPS_LOW_QUALITY` | G-P1 | U |
| GPS-11 | Run with one 300 m jump in 5 s | Jump not counted | G-P2 | U |
| GPS-12 | 60 s gap, implied 3 m/s | Straight-line distance counts | G-P2 | U |
| GPS-13 | 10 min gap mid-run | No distance for the gap | G-P2 | U |
| GPS-14 | Jumps + long gaps = 60 % of elapsed time | Hold `GPS_LOW_QUALITY` | G-P2 | U |
| GPS-15 | Phone on a table for 40 min with drift < 50 m | Moving time ≈ 0; contributes 0 minutes | §2.4 | U |
| GPS-16 | Run with a 4-minute stop at a light | 4 min excluded from moving time | §2.4 | U |
| GPS-17 | Run, 10 km at 2:30 min/km moving pace | Hold (P-1) | §2.5 | U |
| GPS-18 | Ride, 30 km at 60 km/h | Hold (P-2) | §2.5 | U |
| GPS-19 | Recording longer than 6 h | Hold (P-4) | §2.5 | U |
| GPS-20 | One point with `simulated = true` | Not counted, no confirm option, `GPS_SIMULATED` | S-SIM | U, I |
| GPS-21 | Constant speed and fixed `h_acc` (2 weak signals) | Hold `GPS_PATTERN`, confirmable | G-P3 | U |
| GPS-22 | Only a straight 1.5 km road segment (1 weak signal) | Counts; review signal only | G-P3 | U |
| GPS-23 | `accessory = true`, otherwise normal | Counts; no signal | G-P3 | U |
| GPS-24 | Recording from 23:40 to 00:30 local | Whole recording on the start day | R-TIME-5 | U |
| GPS-25 | Starts the day before the window, ends inside | Does not count | R-TIME-5 | U |
| GPS-26 | Starts on the last window day, ends after | Counts fully, under the daily cap | R-TIME-5, R-PGR-1 | U |
| GPS-27 | Any board, result, Crew or dispute payload with an `APP:gps` record | No route, coordinates, pace or speed fields | §4.1 | I, R |
| GPS-28 | Audit row for a GPS hold | IDs and rule ID only, no coordinates or values | §4.1, Part 7 | I |
| GPS-29 | Minor uploads a recording | Totals stored; no points in DB tables; route endpoint returns nothing | R-GPS-MIN-1 | I |
| GPS-30 | Minor's recording held | Hold visible only to the minor | R-MIN-5 | I |
| GPS-31 | Adult route stored | First and last 200 m removed; counted distance unchanged | R-GPS-TRIM-1 | U |
| GPS-32 | Route shorter than 400 m | No route stored; totals stored | R-GPS-TRIM-1 | U |
| GPS-33 | Owner deletes the activity | Points and polyline hard-deleted | §4.4 | I |
| GPS-34 | Owner deletes only the route | Totals still count | §4.4 | I |
| GPS-35 | Upload after the grace snapshot | Challenge result unchanged | R-GRACE-4 | I |
| GPS-36 | Upload 4 days after the start, inside grace | Counts; "late sync" marker | Part 5 | I |
| GPS-37 | Relabel a ride as a run after upload | Rejected | §2.7 | I |
| GPS-38 | Relabel a run as a walk | Allowed; record re-checked with walk ceilings | §2.7 | U |
| GPS-39 | Recording 45 s, 80 m | Contributes 0 | §3.2 | U |
| GPS-40 | Ride recording, participant on `DISTANCE_WALK_RUN` | `WRONG_FAMILY`, 0 | §3.1 | U |
| GPS-41 | Point order shuffled in the upload | Same distance and result (server sorts by `t`) | PROP-06 | P |
| GPS-42 | Any recording | Distance ≤ the sum of all raw segment distances, and moving time ≤ elapsed time | §2.3, §2.4 | P |

## 7. Rulings on Brand's questions

**Q2: precedence when an Apple Watch records the same run into HealthKit.** Ruling: the in-app recording wins (O-3(a′)), as Brand suggests.

| Factor | In-app `APP:gps` | Watch via `DEVICE:healthkit` |
|---|---|---|
| Trust level | `DEVICE_SOURCED` | `DEVICE_SOURCED`. A Watch record is **not** more trusted: any app with HealthKit write access can write a workout (ANTI_CHEAT Part 2, T4). |
| Server can check the raw points | Yes (G-P1…G-P3) | No: only the summary, and the P-1, P-2 and P-4 averages |
| Measurement accuracy | Often lower than a Watch (phone GPS, no wrist motion data). Not measured (OQ-G4). | Often higher. Not measured. |
| Effect on fairness | The rule is fixed by source, not by which value is larger, so a participant cannot pick the bigger number (O-4 still applies). A small accuracy difference is within the daily cap and affects only that participant's own progress. | — |

- Checkability outweighs a possible accuracy gain, because checkability is what limits cheating. Accuracy has no effect on other participants once the cap applies.
- **Residual:** a user can delete the in-app recording so that the Watch copy counts instead. This is allowed, and the Watch copy still has to pass P-1, P-2 and P-4. It can at most swap one value for the other one of the same workout. Recorded as T5-GPS, accepted.
- If OQ-G4 later shows that phone distances are much lower than the Watch's (for example > 10 % on typical runs), governance can reverse O-3(a′). This is a precedence change that alters which record counts, so it needs a version step under R-VER-2.

**Q4: per-sport speed thresholds.** Two layers, all `[C3]`, to be replaced after OQ-G4:

| Sport | Segment ceiling (G-P2, a jump is not counted) | Session average (hold) | Auto-pause below |
|---|---|---|---|
| Walk | 4 m/s (14.4 km/h) | P-1 (shared with run) | 0.5 m/s |
| Hike | 4 m/s | P-1 | 0.5 m/s |
| Run | 8 m/s (28.8 km/h) | P-1: moving pace < 2:50 min/km (> 21.2 km/h) over > 3 km | 0.5 m/s |
| Ride | 25 m/s (90 km/h, descents) | P-2: moving average > 55 km/h over > 10 km | 1.0 m/s |

- Walk, hike and run share one family and one metric (`DISTANCE_WALK_RUN`), so a fast "walk" is not cheating as such. There is no separate walk-pace hold: relabelling within the family is allowed (§2.7).
- The run ceiling (8 m/s) is well above any sustained human pace but below a car in city traffic, so a short car ride inside a run is cut as a jump. A slow car ride (under 8 m/s) is not caught by speed. P-1 or the weak signals may catch it, and the daily cap bounds the rest.
- The ride ceiling is generous on purpose: a false jump on a fast descent would cut real distance. Car-assisted "rides" are caught at the session level by P-2.

## 8. Open questions

| ID | Question | Owner |
|---|---|---|
| OQ-G1 | Does in-memory server processing meet "minors' routes are not stored"? | Governance, compliance |
| OQ-G2 | Does the app write recordings to HealthKit? (§1.3 works either way) | Engineering, Product |
| OQ-G3 | Retention period of raw points, and whether withdrawing location consent deletes existing routes | Compliance |
| OQ-G4 | Real-device measurement of accuracy, gap rate and auto-pause on iPhone, needed to replace the `[C3]` values | Engineering |
| OQ-G5 | Scoring version for the new `gps` constants section (R-VER-2), together with CD-045 | Governance |

## 9. Build check against a780d5e (2026-11-29)

Read-only review of `services/api/.../track/gps.py`, `overlap.py`, `service.py` and `router.py` against this spec. The tests were not re-run in this check.

**Matches:** source `APP:gps`, `DEVICE_SOURCED`, recording UUID = `source_id` = Idempotency-Key, repeat upload returns the original (GPS-01). The server recomputes from untrimmed points; client totals are ignored. Sorting by `t`, duplicate and `h_acc` drops, `h_acc` ≤ 25 m. Jump ceilings 4/8/25 m/s (Q4). Long gap > 120 s: no distance and no moving time. Speed auto-pause 0.5/1.0 m/s after 10 s. S-SIM strong; S-TICK, S-ACC, S-CONST and S-LINE weak, 2+ → `GPS_PATTERN`. P-1 and P-2 on moving pace, too-short rule 60 s / 100 m. **Q2:** `canonical_key` puts `APP:gps` before `DEVICE:*` after the device-over-manual step (O-3(a′)), and a held `APP:gps` record still takes part in grouping, so the HealthKit copy stays merged (GPS-06). Trim 200 m after computing, no route under 400 m, minors' points never persisted, owner-only route read (404 for anyone else), hard delete of the route with the activity. Never steps, no D-073 limit. P-4 (> 6 h) is applied by the general arena plausibility (`trust.py`), so it also covers recordings.

| Gap | Spec | Built | Severity | Proposed fix |
|---|---|---|---|---|
| GB-1 **fixed** (E2, uncommitted; 15 unit tests pass, re-run by C) | §2.4 stationary rule: < 50 m displacement in 5 min counts as paused | Missing; only the speed-based auto-pause | **Medium.** Drift on a still phone often makes 1–3 m/s segments that count as moving, so `ACTIVE_MINUTES` can be collected (GPS-15) | Add the 5-minute displacement window to `gps.compute`, plus a test with jittered stationary points |
| GB-2 **fixed** (`GPS_MAX_POINTS = 21_600`) | §2.1: up to 6 h × 3,600 = 21,600 points | `GPS_MAX_POINTS = 20_000` → 413 | Low. A 5 h 34 min+ recording at 1 Hz is rejected and its data is lost | Raise to 21,600, or downsample on the client to ≤ 20,000 before upload |
| GB-3 | §2.2 coverage < 50 % of moving time → hold | Missing (only the 60-point minimum) | Low | Add, or drop it from the spec as covered by GB-4 |
| GB-4 | §2.3 `GPS_GAPS` marker (owner only) | Missing | Low (marker only) | Add later |
| GB-5 | §2.6 S-TELEPORT | Missing | Low (weak signal) | Add later |
| GB-6 | §2.4 auto-pause exit after 3 s | Exit on the first fast segment | Low | Accept, update spec |
| GB-7 | §2.7 relabel within a family allowed | All edits to non-manual records rejected | Low, stricter than spec | Accept for the beta |
| GB-8 | §4.4 raw points kept 30 days / grace; trimmed distance stored | Only trimmed `t/lat/lon` stored; no raw `h_acc` etc. | Low. More private than the spec, but a later rule change cannot recompute a recording | Accept for the beta; record in §4.4 |
| GB-9 | Part 4 confirm option for `GPS_PATTERN`; none for `GPS_SIMULATED` | No hold-confirm endpoint exists yet for any hold | Same as the existing G-items for holds | Must not offer confirm for `GPS_SIMULATED` when built |

R-GPS-HK-1 (skip our own HealthKit writes) is not needed for now: the app does not write to HealthKit (OQ-G2 answered by the build). It becomes required if write-back is added.
