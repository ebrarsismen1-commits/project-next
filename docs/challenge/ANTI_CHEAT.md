# Anti-Cheat & Trust (C3) — Part 1: Residual Sandbagging

| Field | Value |
|---|---|
| Document | `docs/challenge/ANTI_CHEAT.md` |
| Phase | C3. Part 1 sandbagging (approved D-044); parts 2–8 below (Proposed). Adversarial matrix: `TEST_MATRIX.md` |
| Status | Part 1 approved (D-044); Parts 2–8 final for server and iOS (D-046, 2026-11-26); Health Connect `origin_app` (Part 3 Q3) conditional until the first Health Connect run |
| Date | 2026-11-25 |
| Code | `simulations/c3_sandbag_sim.py` (seed 20261125) → `simulations/c3_results.json` |

> ⚠ **All numbers are synthetic model output.** Behaviours (dip size, break length, who claims a comeback) are assumptions. Approved scoring config: m = 2.0, h = 0.75, days-par 0.8 with floor.

## 1. Problem

C2 left a residual sandbagging gain (Par Challenge win 0.367 vs control 0.246; Consistency 0.336 vs 0.248, SCORING_SIMULATIONS T9). The cause: under the 100 % cap, any par noticeably below one's normal level makes reaching 100 % near-certain, so the sandbagger becomes a co-winner more often. The 0.8 par floor cannot remove that, because 0.8 × normal is still "easy enough".

## 2. Tested detector and policies

- **D1 (pre-join dip):** flag when `median(last 4 weekly totals) < 0.7 × median(last 13 weekly totals)` `[C3]`.
- **Policies:**
  - `current_floor_0.8` — the rules today.
  - `D1_restore_on_flag` — when flagged and no comeback is declared, par = max(base, **1.0** × 13-week median).
  - `D1_restore_comeback_floor_0.6` — as above, and a declared comeback keeps a 0.6 floor instead of none.
- **Behaviours (member 0):**
  - honest;
  - sandbagger (50 % dip in the 4 weeks before join), either without a comeback claim or with a *false* one;
  - genuine 2-week break, with or without a comeback claim.

## 3. Results (synthetic)

**Policy `current_floor_0.8`**

| member-0 behaviour | flagged (D1) | Par win | Consistency win |
|---|---|---|---|
| honest | 0.052 | 0.249 | 0.248 |
| sandbag_no_claim | 0.753 | 0.365 | 0.336 |
| sandbag_false_comeback | 0.750 | 0.386 | 0.326 |
| legit_break_claims_comeback | 0.959 | 0.391 | 0.352 |
| legit_break_no_claim | 0.959 | 0.357 | 0.346 |

**Policy `D1_restore_on_flag`**

| member-0 behaviour | flagged (D1) | Par win | Consistency win |
|---|---|---|---|
| honest | 0.049 | 0.248 | 0.253 |
| sandbag_no_claim | 0.747 | 0.328 | 0.336 |
| sandbag_false_comeback | 0.742 | 0.384 | 0.322 |
| legit_break_claims_comeback | 0.958 | 0.391 | 0.352 |
| legit_break_no_claim | 0.957 | 0.286 | 0.338 |

**Policy `D1_restore_comeback_floor_0.6`**

| member-0 behaviour | flagged (D1) | Par win | Consistency win |
|---|---|---|---|
| honest | 0.054 | 0.245 | 0.251 |
| sandbag_no_claim | 0.746 | 0.322 | 0.333 |
| sandbag_false_comeback | 0.750 | 0.383 | 0.329 |
| legit_break_claims_comeback | 0.957 | 0.378 | 0.345 |
| legit_break_no_claim | 0.960 | 0.288 | 0.337 |

**Policy `D1_restore_plus_consistency_13w`**

| member-0 behaviour | flagged (D1) | Par win | Consistency win |
|---|---|---|---|
| honest | 0.054 | 0.239 | 0.237 |
| sandbag_no_claim | 0.745 | 0.326 | 0.277 |
| sandbag_false_comeback | 0.741 | 0.384 | 0.325 |
| legit_break_claims_comeback | 0.957 | 0.395 | 0.355 |
| legit_break_no_claim | 0.955 | 0.285 | 0.251 |

(Win rates move by about ±0.01 between policy runs because each run draws new crews; see SCORING_SIMULATIONS §1 on noise.)

## 4. Findings

1. **D1 detects most dips at low false-positive cost.** It flags 75 % of sandbaggers and 96 % of genuine breaks, and 5 % of honest participants (normal week-to-week variation).
2. **Restoring par on a flag reduces the Par Challenge residual by about a third:** sandbagger win 0.365 → 0.328 (control ≈ 0.25). The rest comes from the 25 % of dips D1 misses.
3. **A false comeback claim defeats every par-level policy** (0.384–0.386). A comeback floor of 0.6 changes almost nothing (0.383), because under the cap any par clearly below normal is enough. **Par levels cannot fix this; only limits and transparency can.**
4. **Genuine returners who declare a comeback also win more often** (0.391; 0.378 with a 0.6 floor). This is the inclusion trade-off that comeback par was designed for. It is not abuse, but it looks the same in the numbers.
5. **Restoring par does not change Consistency sandbagging** (0.336 → 0.336). Raising par also raises the days-par threshold, and the recomputed `w` falls to match. **Recomputing `w` from the 13-week history on a flag (S-4) fixes it:** sandbagger Consistency win 0.336 → **0.277** (control 0.237 in that run). A genuine break without a comeback claim also goes to 0.251, close to control. Table: policy `D1_restore_plus_consistency_13w`.

## 5. Policy (CD-034, approved D-044; S-4 now simulated)

| # | Rule | Basis |
|---|---|---|
| S-1 | Run D1 at join. If flagged and no comeback is declared, par = max(base, 1.0 × 13-week median). The user sees a neutral prompt: "Your last weeks were lower than usual. Is this a comeback?" → Yes: comeback par. No: par from your longer history. | Finding 2 |
| S-2 | Comeback: at most once per 90 days (already in PAR_BASELINE §3.2), with a **visible neutral "comeback" marker** on the board for that challenge. | Finding 3: transparency is the only lever left |
| S-3 | No material reward depends on placement: XP for placement is 0 (D-040), and "On par" achievements depend on reaching 100 %, not on rank. The residual gain is therefore social (sharing first place), not material. | Limits the incentive |
| S-4 | Consistency: when D1 flags and no comeback is declared, `w` = clamp(⌊median of 13 weekly qualifying-day counts⌋, 1, 6), with the threshold from the restored par. | Finding 5 (simulated) |
| S-5 | Telemetry (beta): rates of D1 flags, comeback claims per user per 90 days, and win rate of comeback-marked participants versus others, by unit type. Alert thresholds `[C3]`. | Calibration |
| S-6 | Never accusatory: no "suspected cheating" labels; flags change inputs, not reputation (PAR_BASELINE §4). | Brand §4, R-COPY |

## 6. Open questions

- ~~Is the residual advantage acceptable?~~ **Accepted for v1 private Crews (D-044)**: no prizes, at most 10 members; measured by E3 H4; revisited before any public launch.
- Should comeback participants be unranked, so they only see "on par / not yet"? That would protect others but feel exclusionary to returners. Not recommended without user evidence.

---

## Part 2 — Trust levels and source metadata

| Level | Definition (v1) | Counts in v1 challenges | Public / verified boards |
|---|---|---|---|
| `SELF_REPORTED` | `source = MANUAL` | Yes (P8) | No |
| `DEVICE_SOURCED` | `source = DEVICE:*` with a stable `source_id`; `origin_app` recorded when the platform exposes it | Yes | No. Device data is **not fraud-proof** (D-019, RK-014): any app with write permission can write workouts or steps |
| `VERIFIED` | Data fetched server-to-server from a provider whose records the user cannot write directly, with a signed or authenticated provenance chain | **Not available in v1** | Requirement for any future verified board (R-VIS-1) |
| `FLAGGED` | Any record with an active hold (Part 4) or open dispute (R-DISP) | Held records: no; disputed records: yes, with a marker | — |

- Trust is stored per record (`track.activities.trust`, ENGINEERING HEALTH_PLATFORM_INTEGRATION §1) and computed by the Challenge Engine, never by the client.
- `recordingMethod` and client-supplied metadata are **not** trust signals (Engineering finding: the writer sets them).
- Trust level affects only holds and markers in v1. It does not change scores (no "device bonus").

## Part 3 — Duplicates, idempotency and overlaps (joint with Engineering, RK-013)

**Idempotency**
- Every create/update carries an `Idempotency-Key` (ARCHITECTURE §API). Device imports are additionally unique on `(user_id, source, source_id)`, and step totals are upserted on `(user_id, source, local_date)`.
- Engine-side derived writes (contributions, results, XP) are keyed by `(challenge_id, participant_id, rule_version, input_hash)`, so recomputation never creates duplicates.

**Cross-record overlap (joint precedence, confirmed by Engineering 2026-11-26)**

| Step | Rule |
|---|---|
| O-1 | Two activity records **overlap** if they share an activity family and their time overlap ≥ 50 % of the shorter one `[C3]`. |
| O-2 | Overlapping records form a merge group. Exactly one canonical record counts; the others get `merged_into_id` (raw rows kept). |
| O-3 | Canonical choice, deterministic: (a) `DEVICE_SOURCED` over `SELF_REPORTED`; (b) among devices, the record with a workout summary over a sample-only record; (c) then the **earliest `first_seen_at`** on our server; (d) then lowest id. |
| O-4 | The canonical record's values are used **as is**. Never take max or sum across the group, because both inflate scores. |
| O-5 | A manual entry overlapping a device record is not merged silently: the user is asked "Is this the same workout?" (Engineering §2). Until answered, the manual entry is on hold. |
| O-6 | Different activity families overlapping in time (e.g. a run while a "strength" session is open) are both kept but flagged `OVERLAP_DIFFERENT_TYPE`. Only the longer one counts toward `ACTIVE_MINUTES`; `SESSIONS` count both only if each is ≥ 10 min of non-overlapping time. |

**Same-source overlapping step samples (Engineering finding: HealthKit statistics did not remove them, ratio 1.0)**
- The server does not trust platform daily totals when the same source has overlapping samples. It computes a **time-union** per source: samples are converted to a per-second rate, and in an overlapping segment only the **maximum** rate counts.
- A day where same-source overlap exceeds 10 % of that day's samples `[C3]` is marked `STEPS_OVERLAP_CORRECTED`, visible to the user only.
- The declared step source still applies (R-MET-4). Cross-source step merging is not attempted in v1.

**Engineering confirmations (2026-11-26; CD-035 final for server and iOS per D-046, Q3 conditional)**

| Q | Answer | Consequence for C3 |
|---|---|---|
| Q1 `first_seen_at` | Set by the server on first insert (UTC, DB default), never updated; upserts on `(user_id, source, source_id)` keep the original. It is **not** the event time. Records from one batch can share a value | O-3(c) stands; O-3(d) lowest id is the **required** final tiebreak, not an edge case. Part 5 "late sync" uses `first_seen_at − started_at` as written |
| Q2 step time-union location | **Server-side**. The client adapter uploads raw step samples (uuid, start, end, value, source) idempotently; raw samples are kept for recomputation | One auditable implementation; rule changes need no app release. Real per-user sample volume is **not measured yet** (real-iPhone run pending) |
| Q3 Health Connect `origin_app` | Expected per Android API docs; **unverified** through the Flutter plugin (no Android run). **Conditional** until the first Health Connect run (D-046) | Trust rules must not depend on it: a missing `origin_app` never lowers trust, triggers a hold or blocks a record. It is recorded when present and used only as dispute/audit context in v1 |

Handover to Phase 2 (schema/API, not opened): raw step-sample storage and its relation to `track.daily_steps` totals; sample-volume sizing after the real-device run.

## Part 4 — Implausible activity (holds)

**Damage bound.** Because counted amounts are capped per day (≤ min(m·par/a, 0.75·par, ceiling)) and per challenge (100 %), a fabricated activity can at most help someone reach their own 100 % sooner. It cannot push them above anyone who is also at 100 %. Plausibility checks therefore target **obvious** fabrication. They are not meant to make results fraud-proof.

| Rule `[C3]` | Applies to | Trigger (placeholder) | Action |
|---|---|---|---|
| P-1 Speed | walk/run | average pace < 2:50 min/km over > 3 km | Hold |
| P-2 Speed | cycling | average speed > 55 km/h over > 10 km | Hold |
| P-3 Speed | swim | < 55 s per 100 m over > 400 m | Hold |
| P-4 Duration | any session | > 6 h | Hold |
| P-5 Steps | daily steps | > 60,000 in one day, or > 250 steps/min sustained for 30 min | Hold |
| P-6 Overlap | any | sum of non-merged session time > 20 h in a day | Hold all that day's manual entries |
| P-7 Volume jump | per participant | challenge week > 3 × par **and** D1 flagged at join | Review signal only (no hold) |

- **Hold = excluded from challenge counting until resolved.** The user sees neutral copy: "We couldn't count this workout yet. Check or edit it" (Brand §3.7). Options: edit (re-evaluated), delete, or **confirm**.
- A confirmed held record counts, gets a "self-confirmed" marker visible to the challenge's participants, and can be disputed (R-DISP). Two confirmed holds in 30 days → manual entries for that user need a photo/screenshot attachment for 30 days `[C3]` (private crews only; reviewed by nobody automatically, visible to the Crew on dispute).
- 16–17-year-olds (R-MIN-5): holds and markers on their records are visible only to themselves.

## Part 5 — Backdating, editing, deletion, late sync

| Case | Rule |
|---|---|
| Manual backdating | ≤ 48 h from `created_at`, never before window start (R-ACT-3) |
| Device record first seen late | Counts if its start is in the window and it arrives before grace end (R-GRACE). If `first_seen_at − started_at` > 72 h, it is marked "late sync" (visible to the user and in disputes) |
| Edit during ACTIVE/GRACE | New version; recompute; `merged`/hold status re-evaluated; the previous version is kept in audit |
| Increase edit after day end | Manual: allowed within the 48 h backdating window only. Device: edits come from the platform, applied as upserts |
| Deletion | Allowed any time in the personal log; affects the challenge only until the grace snapshot (R-GRACE-4), except owner removal in a dispute (R-DISP-5) |

## Part 6 — Rate limits `[C3]`

| Action | Limit | On exceed |
|---|---|---|
| Manual activity creates | 10 / day | Reject with a neutral message |
| Manual edits | 20 / day | Reject |
| Dispute flags | 5 per user per challenge (3 per minor received, R-MIN-5) | Reject; repeated → moderation |
| Comeback declarations | 1 / 90 days (D-044) | Not offered |
| Challenge joins | 3 concurrent (D-033) | Reject |
| New accounts per device | Monitored for starter-par cycling (A5); no hard block in v1 | Review signal |

## Part 7 — Review, appeal and privacy-preserving audit

- **v1 review model:** no third-party adjudication of private challenges (R-DISP-4). Holds are resolved by the owner (edit, delete or confirm). Platform moderation handles ToS abuse only.
- **Appeal:** a user can contest a hold or a platform action once per item through in-app support; a human reviews it with the audit record, not the raw health payload.
- **Audit record:** `audit_event(id, actor_type, actor_id_pseudonymous, object_type, object_id, rule_id, rule_version, decision, created_at)`. **No health values, routes or nutrition in audit rows.** Values can be re-derived from the versioned source rows by authorised staff when an appeal requires it.
- Retention: 12 months `[C3]`, then aggregate-only. Account deletion pseudonymises actor IDs (OD-10 legal check).
- The engine's audit log cannot be switched off by configuration, and audit data is never used for gamification or ranking.

## Part 8 — Threat model (v1 private Crews)

| # | Actor / goal | Attack | Mitigation | Residual (v1) |
|---|---|---|---|---|
| T1 | Participant wants an easier win | Pre-join dip (sandbag) | D1 + par restore, S-4, comeback limits (Part 1) | Accepted +0.08 to +0.13 win rate (D-044) |
| T2 | Participant | False comeback | Once / 90 days, visible marker | Accepted (D-044) |
| T3 | Participant | Fabricated manual activity | Caps bound damage; P-1..P-6 holds; disputes; attachments after repeat | Moderate fabrication undetectable; social control in Crews |
| T4 | Participant | Third-party app writes fake device workouts | Device ≠ verified; same plausibility rules; origin_app recorded | Same as T3 |
| T5 | Participant | Duplicate counting (watch + phone, two apps) | Part 3 O-1..O-6, step time-union | Edge overlaps < 50 % counted twice |
| T6 | Participant | Late join after a big session | R-LATE-2 (window starts next day) | None known |
| T7 | Participant | Retroactive pause of bad days | R-PAUSE-1 (no retroactive pause) | None known |
| T8 | Participant | Low `a` to unlock big days | m·par/a ≤ 0.75 par (D-042) | Concentration up to 0.75 par/day |
| T9 | New account | Starter-par cycling | Starter limits, A5 signal | Low-cost accounts not blocked in v1 |
| T10 | Two members collude | Mutual dispute dismissal; ignoring each other's fakes | No material prizes; others in the Crew can still flag | Accepted in private Crews |
| T11 | Harasser | Flag spam / pile-on | Flag limits, minors' protection, moderation | Low |
| T12 | Creator | Removing the leader mid-challenge | R-REM-2 (no removal after start) | None known |
| T13 | Anyone | Inferring a member's health data from boards | Visibility table §10.10; only progress % shown; nutrition never shown | Progress % reveals relative activity, by design |
| T14 | Attacker | Replay or duplicate API calls to farm XP | Idempotency keys; XP per day, not per call; daily XP cap | None known |
| T15 | Insider | Reading raw health data via audit | Audit stores IDs, not values; access controls (E) | Depends on E access policy |
