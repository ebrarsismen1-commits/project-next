# Adversarial & Edge-Case Test Matrix (C3)

| Field | Value |
|---|---|
| Document | `docs/challenge/TEST_MATRIX.md` |
| Status | **Proposed.** This is the test contract for C4; the tests themselves are written during C4 implementation. |
| Date | 2026-11-25 |
| Related | `ANTI_CHEAT.md` (T1–T15), `CHALLENGE_RULES.md`, `SCORING_SPEC.md`, `STATE_MACHINE.md` |

Test types: **U** unit · **P** property-based · **I** integration (API + DB) · **C** concurrency · **R** regression (pinned scoring version) · **S** simulation (synthetic, `simulations/`).

## 1. Adversarial cases

| ID | Threat | Input / setup | Expected engine behaviour | Rule | Type |
|---|---|---|---|---|---|
| ADV-01 | T1 sandbag | 13-week history, last 4 weeks at 50 % | D1 flags; without a comeback, par = max(base, 13-week median); "is this a comeback?" prompt shown | CD-034 S-1 | U, S |
| ADV-02 | T1 Consistency sandbag | Same history, Consistency mode | `w` computed from the 13-week history | S-4 | U, S |
| ADV-03 | T2 false comeback | Second comeback within 90 days | Not offered; par from S-1 | S-2, D-044 | U |
| ADV-04 | T2 marker | Comeback declared | "comeback" marker on board; no reason stored | S-2, P6 | I |
| ADV-05 | T3 fake run | Manual 10 km in 20 min | P-1 hold; excluded until edited or confirmed | ANTI_CHEAT P-1 | U |
| ADV-06 | T3 confirmed hold | User confirms ADV-05 | Counts with a "self-confirmed" marker; disputable | Part 4 | I |
| ADV-07 | T3 repeat | 2 confirmed holds in 30 days | Manual entries need an attachment for 30 days | Part 4 | I |
| ADV-08 | T3 damage bound | Fabricated 300 min on one day; par 150, a = 3 | Counted ≤ min(2·150/3, 0.75·150, 180) = 100 | R-PGR-1, D-042 | U, P |
| ADV-09 | T4 third-party device fake | `DEVICE:healthkit` record failing P-2 | Same hold as a manual record (device ≠ verified) | Part 2, P-2 | U |
| ADV-10 | T5 watch + phone | Same run, 95 % overlap, two sources | One canonical record (O-3); the other gets `merged_into_id`; values neither summed nor maxed | O-1..O-4 | U, I |
| ADV-11 | T5 manual over device | Manual 45 min overlapping a 40 min device run | Manual on hold; user asked "same workout?" | O-5 | I |
| ADV-12 | T5 same-source step overlap | 7 overlapping step samples from one source (Engineering seed) | Time-union at max rate; day marked `STEPS_OVERLAP_CORRECTED` if > 10 % | Part 3 | U |
| ADV-13 | T5 overlap just under threshold | Two runs overlapping 49 % | Both count (documented residual) | O-1 | U |
| ADV-14 | T6 late join after a session | Join on day 2 at 20:00 after a 60 min run | Day 2 contributes 0 | R-LATE-2 | U |
| ADV-15 | T7 retroactive pause | Pause yesterday | Rejected `RETROACTIVE_PAUSE_NOT_ALLOWED` | R-PAUSE-1 | U |
| ADV-16 | T7 pause after logging | Pause today after a counted contribution | Rejected `PAUSE_AFTER_ACTIVITY` | R-PAUSE-1 | U |
| ADV-17 | T8 low `a` | a = 1 | Rejected (allowed range 2–7) | CD-027 | U |
| ADV-18 | T8 whole week on one day | par 2 sessions, a = 2 | Daily cap 1 session | CD-033 | U, P |
| ADV-19 | T9 starter cycling | Two starter-par races, then a third without history | Third requires at least "Sometimes active" | PAR §3.1 | U |
| ADV-20 | T11 flag spam | 6th flag in one challenge | Rejected. A minor's 4th received flag → moderation | R-DISP-2, R-MIN-5 | U |
| ADV-21 | T12 creator removes leader | `RemoveParticipant` while ACTIVE | `INVALID_STATE` | R-REM-2 | U |
| ADV-22 | T13 privacy | Crew member requests another member's activity list (opt-in off) | Not returned; only progress % | §10.10, R-MIN-2 | I |
| ADV-23 | T13 nutrition leak | Any board or result payload | Contains no nutrition fields or nutrition XP | R-XP-6, D-017 | I, R |
| ADV-24 | T14 replay | Same create call ×3 with one `Idempotency-Key` | One activity, one XP transaction | Part 3, CD-031 | I, C |
| ADV-25 | T14 XP farming | 20 activities in one day | Behaviour XP ≤ daily cap of 50; active-day XP once; challenge XP awarded in full and not cut by the daily cap | CD-031, CD-036 (D-048) | U, P |
| ADV-26 | T15 audit content | Inspect the audit row of a hold | IDs and rule only; no health values | Part 7 | I |
| ADV-27 | Backdating | Manual entry 3 days in the past | Rejected (> 48 h) | R-ACT-3 | U |
| ADV-28 | Late device sync | Device record arrives 5 days late, inside grace | Counts; "late sync" marker | Part 5 | I |
| ADV-29 | After snapshot | Edit an activity after grace end | Challenge result unchanged (except dispute removal) | R-GRACE-4, R-DISP-5 | I |
| ADV-30 | Excess volume | Participant at 160 % of par | Score 1.0; same rank as others at 1.0 | D-034 | U, P |

## 2. Property-based invariants (C4)

| ID | Property |
|---|---|
| PROP-01 | For any input, `0 ≤ score ≤ 1` (Par and Consistency). |
| PROP-02 | Adding activity never lowers a participant's score (monotonicity), except through an explicit hold or dedupe. |
| PROP-03 | Activity beyond `T_i` never changes score or rank. |
| PROP-04 | Counted amount on any day ≤ min(m·par/a, h·par, ceiling); for a session par ≥ 2, it is < par. |
| PROP-05 | Recalculation with the same inputs and versions is byte-identical (determinism, R-VER). |
| PROP-06 | The order in which activities arrive does not change the result. |
| PROP-07 | Merging a duplicate group never counts more than the canonical record alone. |
| PROP-08 | XP balance = Σ non-reversed transactions; no transaction is ever mutated. |
| PROP-09 | Pausing never increases `score` compared with the same activity and no pause, on the non-paused days (pause neutrality). |
| PROP-10 | Ranks follow standard competition ranking: k co-winners → next rank is k + 1. |

## 3. Concurrency cases (C4)

| ID | Case | Expected |
|---|---|---|
| CON-01 | Two syncs for the same day arrive concurrently | One final contribution set; no lost update |
| CON-02 | Finalization runs while a late sync arrives | A sync before the snapshot counts; one after it is ignored for the challenge; never a partial state |
| CON-03 | Two scheduler workers process the same tick | Exactly one transition (STATE_MACHINE INV-2) |
| CON-04 | Leave and pause submitted at the same time | One wins deterministically; state stays consistent (X-5) |

> Phase 4 engine coverage by ID, and what is left for integration tests: `PHASE4_ENGINE.md` §4.
>
> D-071 (v1 is iOS only): no ID here is Android-only. Wherever a test names `DEVICE:*` sources, v1 runs them for HealthKit only. Health Connect variants are **deferred (D-071)**.
>
> Phase 5 audit of every ID here, plus the ANTI_CHEAT and R-MIN-* rules, against the built system, with gaps and pre-beta items: `PHASE5_AUDIT.md`.
>
> In-app GPS recording (D-076): source, plausibility, counting and privacy rules with test IDs GPS-01…GPS-42 are in `GPS_RECORDING.md` (Proposed).
>
> Phase 3 fixtures with exact expected values for time-union (TU-1…9), overlap precedence (OV-1…12) and the XP ledger (XP-1…13): `PHASE3_TEST_REVIEW.md`.

## 4. Simulation regression anchors (synthetic)

Pinned from `simulations/results.json` (seed 20261124, approved config `R14_approved_D042`). Re-run on any scoring change. These are **synthetic regression anchors, not product KPIs**.

| Metric | Value | Tolerance |
|---|---|---|
| Par Challenge fairness spread (baseline) | 0.040 | ±0.02 |
| Par Challenge tie rate | 0.812 | ±0.03 |
| Sandbag member-0 win (Par) | 0.367 | ±0.02 |
| Consistency (days-par) spread | 0.035 | ±0.02 |
