# Phase 4 — Challenge Engine (C4) implementation notes

| Field | Value |
|---|---|
| Document | `docs/challenge/PHASE4_ENGINE.md` |
| Phase | 4 (D-067). C writes the engine rules as pure, tested Python; E2 owns persistence, API, scheduler and app |
| Status | Engine and migration 0004 committed (41d2848, D-068). M-1…M-6 fixed in E2's `0005_arena_fixes.py` and re-checked by C (§5.1; uncommitted). Rules version `rules-1.1.0`; constants are `[C2]`/`[C3]` placeholders |
| Code | `services/api/src/project_next_api/modules/arena/engine/` |
| Tests | `services/api/tests/unit/test_arena_par_caps.py`, `test_arena_scoring.py`, `test_arena_state_trust.py` |
| Data | All fixtures are **synthetic**. No user data was used or invented |

## 1. Modules

| Module | Contents | Rules |
|---|---|---|
| `constants.py` | `ARENA_SEED` (arena part of the `scoring_versions` payload); `EngineConstants.from_registry()` fails on missing keys; half-up / down / up rounding | R-16, R-VER-1, SCORING_SPEC §7 |
| `par.py` | `compute_par`: rolling weekly blocks, calibration, base/floor, D1 + S-1 restore, change band (count-unit rule), starter levels and limits, comeback once per 90 days, rounding, bounds, minor × 0.75 | D-035, PAR §3, CD-034 S-1/S-2 |
| `caps.py` | `cap_day` (continuous; sessions with CD-033), `display_cap`, `target_total` with pauses, `a` range 2–7 | D-038, D-042, CD-027, R-PAUSE-3 |
| `scoring.py` | Start-date attribution; record statuses; daily credit (cap across a day's records; paused day counts 0); Par score ≤ 1 and outcomes; competition ranking on half-up 4 dp, `NO_RESULT` below 2 rankable; Consistency threshold, days-par (`w_raw`, `w_floor`, S-4, drop limit, minor ≤ 5, starter 2), weekly required/credited; Crew Goal `G`, member cap `c`, 6 days/week, leavers, progress, outcome; challenge XP eligibility | §4–§6, R-PGR, R-CON, R-CREW, D-040, D-048 |
| `state_machine.py` | Scheduler tick (C-T4/5/7/11/13, P-T8/9/16, X-2, X-3) with deterministic `transition_key`; commands: cancel (C-T3/6/8), platform cancel, accept guard, setup windows (R-LATE-2), edit lock, leave / step back, C-T9, creator removal, pauses (add/cancel, derived `PAUSED`) | STATE_MACHINE, R-CANC, R-PAUSE |
| `trust.py` | Holds P-1…P-6, late-sync marker, attachment requirement, dispute guards (5 per flagger; a minor's 4th received flag → moderation, flagger hidden, creator not notified), dispute resolution at window end | ANTI_CHEAT Parts 4, 5; R-DISP; R-MIN-5 |

No engine type has a nutrition, calorie or weight field; a test checks this (D-017, R-XP-6).

## 2. Interface for E2

- **Constants.** E2's migration adds `ARENA_SEED` to the registry. A released row is immutable (R-16), so the proposal is a new row **`sv-1.1.0`** = `sv-1.0.0` constants + `arena`. This is a MINOR change under R-VER-2, because no existing outcome changes. New challenges pin `sv-1.1.0`. Production builds `EngineConstants.from_registry(row.constants)` and never calls `default_constants()`.
- **Inputs.** Par takes `History(daily, first_data_date, excluded)` from `track.daily_history` in the PTZ. Scoring takes `Record`s built from `canonical_activities`: PTZ start date via `attribute_date`, family, minutes, km, `merged`, `held`, O-6 fields. Steps days come from `steps_by_day` for the declared key, as `Record(family=None, steps=…)`.
- **Outputs to persist.**
  - `ContributionRow` → `arena.contributions` (status per R-11).
  - `DailyCredit` → `arena.daily_credits`.
  - `Standing`/`CrewResult` → `arena.results` / `arena.challenge_results`.
  - `Transition` → `arena.challenge_events`, UNIQUE `(challenge_id, transition_key)`.
  - `XpAward` → `progression` award at C-T13 with key `(challenge_id, participant, source)`.
- **Order per tick.** Apply all returned transitions in one transaction (X-5). Then call `timers_after` for the challenge transition and tick again on the next schedule. Only one challenge transition is returned per tick, so `GRACE` is never skipped.

## 3. Assumptions and interpretations (**Approved, D-068**; logged as CD-044)

| ID | Point | What the code does | Why |
|---|---|---|---|
| A-1 | Short histories and D1 | D1 and the long-history floor run only with ≥ 8 weekly blocks | PAR §3 sets ≥ 8 weeks for the floor; D1 does not say. Both use the same long window |
| A-2 | "4 complete PTZ weeks before join" | Rolling 7-day blocks ending the day before join, as for Home (CD-043); blocks before the first data date are not history | One definition for Home and challenge par |
| A-3 | Calibrated history | ≥ 14 days since first data and ≥ 4 days > 0 in the last 14 | PAR §1 calibration row |
| A-4 | P-5 "> 250 steps/min sustained for 30 min" | Steps in the busiest 30-min window > 7,500 (the window total is computed by E from samples) | The rule names a rate over a window |
| A-5 | Pauses before the window starts | `add_pauses` accepts `ACTIVE`/`PAUSED` only (P-T11) | STATE_MACHINE lists P-T11 from `ACTIVE` |
| I-1 | R-MIN-3 "Crew Goal `p` max 5 days" | Per minor member, their pledge is `min(p, 5)` in `QUALIFYING_DAYS`; the challenge `p` is unchanged | Doesn't block a minor from joining a `p = 6` Crew Goal. The alternative is to reject `p = 6` when any member is a minor |
| I-2 | Crew Goal XP for leavers | Only `FINISHED` members get `CHALLENGE_FINISHED`; `CREW_GOAL_REACHED` needs `FINISHED` and ≥ 1 counted day | R-LEAVE-2: leavers are removed from achievements, while their contributions still count |
| I-3 | Consistency rankable | Needs Σ required > 0 **and** some counted activity, as for Par (R-PGR-7) | Otherwise everyone with no activity would be ranked at 0 |
| I-4 | Crew "Goal reached on day k" | Returned as the earliest local date on which the capped running total reaches `G` | Members have different windows, so a single day index is ambiguous |

## 4. Coverage by ID (C's run, 2026-11-27)

| Covered by unit tests here | Left for E2 integration (needs DB/API) |
|---|---|
| AC-PGR-03 (current m/h), 04, 05, 06, 07, 08, 10 · AC-CON-02, 03, 04, 05, 07, 08 · AC-CREW-01, 02, 03, E-CREW-3, E-CREW-7 · AC-SM-01…10 · ADV-01, 02, 03, 05, 08, 09, 14, 15, 16, 17, 18, 19, 20, 21, 28, 30 · PROP-01, 02, 03, 04, 05, 06, 09, 10 · CON-03 (via keys) | ADV-04, 06, 07, 10–13 (track, already covered by OV/TU), 22, 23 (**XP-12**), 24, 25 (XP-tests), 26, 27, 29 · AC-CREW-04/06 and AC-CON-06 (payload/copy) · CON-01, 02, 04 · PROP-07/08 (existing OV/XP tests) |

**Integration-only IDs, re-checked by C (2026-11-27)** against E2's uncommitted `tests/integration/test_arena_integration.py`, `test_arena_flow.py` and `test_fuel_xp.py`:

| ID | Test | C's verdict |
|---|---|---|
| ADV-04 | `test_adv04_comeback_marker_and_no_reason_stored` | Covered |
| ADV-06, 07, 26 | `test_adv06_adv07_adv26_…` | Covered |
| ADV-22, AC-CREW-04/06 | `test_adv22_ac_crew_04_06_projection` | Covered |
| ADV-23 / XP-12 | `test_xp12_no_nutrition_xp_in_arena`; `test_arena_flow` `_no_nutrition()` on the board with counted entries and on PROVISIONAL and FINAL results, with a `NUTRITION_LOG_DAY` precondition; INV-10 static check `\bfuel\b` | Covered |
| ADV-24 | `test_adv24_idempotent_manual_entry` | Covered |
| ADV-27 | `test_adv27_backdating_over_48h_rejected` | Covered |
| ADV-29, CON-02 | `test_adv29_con02_snapshot_ignores_later_records` | Covered |
| CON-01 | `test_con01_two_syncs_same_day_concurrently`: one credit row, raw 95, counted 80 | Covered; C ran it 5×, passing each time. It found a recompute race, fixed with a participant row lock |
| CON-03 | `test_con03_…` (concurrent ticks) | Covered (also by engine keys) |
| CON-04 | `test_con04_leave_and_pause_together_stay_consistent`: no future pause stays in effect after LEFT | Covered |
| AC-CON-06 | `test_ac_con06_no_loss_wording_in_arena_copy` | Covered |
| ADV-10–13, 25, PROP-07/08 | Existing Phase 3 OV/TU/XP tests | Covered by Phase 3 |

AC-PGR-01 is obsolete, because par is no longer typed (D-035, R-JOIN-2): bounds clamp the derived par instead, as `test_bounds_and_minor_upper_factor` shows. AC-PGR-03 was written with m = 1.5. Under the approved m = 2.0 and h = 0.75 it gives the same 112.5 min, now from the h limit.

## 5. Re-check of migration `0004_arena_crews.py` against DATA_MODEL (2026-11-27)

**Run by C:**
- `uv run pytest -q tests/integration/test_arena_schema.py` → **15 passed**.
- Full suite: `uv run pytest -q` → **179 passed, 1 skipped** (XP-12).

**Verified as specified:**
- R-05 duration/end-date CHECK.
- R-06 `challenge_events` UNIQUE `(challenge_id, transition_key)`.
- R-07 par trace columns; R-09 window and sharing fields with the minor CHECK.
- R-10: no invitation states in arena; R-11 contribution statuses; R-12 results plus `challenge_results`.
- R-13 dispute fields; R-14 holds with the O-5 rule; R-15 integrity state; R-16 `sv-1.1.0` as a new row, so `sv-1.0.0` is untouched.
- R-17 audit holds hashes and decisions only.
- INV-01, 03, 04 (paused part), 05, 06, 08 (grants), 09, 15; R-MIN-3 trigger.
- No metric can hold a nutrition or body value; no chat tables (R-022).

| ID | Severity | Finding | Requested change |
|---|---|---|---|
| M-1 | **Fix before use** | `contributions.challenge_day` is `NOT NULL`. The engine returns `OUT_OF_WINDOW` rows with no challenge day (AC-PGR-07, ADV-14), so persisting them fails | Make it nullable with `CHECK (status = 'OUT_OF_WINDOW' OR challenge_day IS NOT NULL)`. Alternatively, don't persist out-of-window rows (they are then missing from the owner's "why didn't this count" view) |
| M-2 | **Fix before use** | The INV-02 trigger leaves out `window_start_date`, `window_days`, `starter_level`, `d1_flagged`, `band_applied`, `bound_clamped`, `par_inputs`, `par_input_hash`, `par_scoring_version` and `comeback_declared_at`. Changing the window after lock changes the score; changing `comeback_declared_at` changes INV-14 | Add them to the trigger's column list |
| M-3 | **Fix before use** | `qualifying_rules`: the app role has `DELETE`, and the guard covers `UPDATE` only. A delete followed by an insert after lock bypasses INV-02 | Guard `INSERT` and `DELETE` too while `target_locked_at` is set, or revoke `DELETE` |
| M-4 | **Fix before use** | `participant_pauses`: the app role has `DELETE`, so a past pause can be hard-deleted. That is a retroactive change (R-PAUSE-1, ADV-15) and breaks INV-17 replay | Cancel by setting `cancelled_at` for future dates only. Revoke `DELETE`, or block it in a trigger for `local_date <= today` |
| M-5 | Nit | `challenge_results.reached_on_day` is `smallint`; the engine returns a local date (PHASE4_ENGINE I-4) | Store the date, or the index from the challenge `start_date`. Either is fine; please say which |
| M-6 | Nit | No `CHECK` on `results.outcome` values or on `pledge_per_week` bounds (1–6 days; 30–420 min, §9.2) | Add CHECKs |
| M-7 | Known, non-blocking | INV-10 says "`arena_svc` has no grant on `fuel`", but there is one app role (`pn_app`), and it has fuel grants from 0001. A grant can't enforce this | The control is the contract test (XP-12 / ADV-23). C will record it in DATA_MODEL as a limitation rather than a grant |

C added C-T12 / C-T14 to the engine with the R-06 keys `C-T12#<revision>` / `C-T14#<result_version>` (`dispute_removal`, `platform_correction`).

### 5.1 Re-check of `0005_arena_fixes.py` (2026-11-27, uncommitted)

**Run by C:** `uv run pytest -q` → **209 passed** (incl. the R-MIN-2 minor-row projection test); concurrency tests (CON-01/03/04) ×5 → 3 passed each time; `ruff check` → all passed; `alembic heads` → 0005.

| ID | Fix in 0005 | C's verdict |
|---|---|---|
| M-1 | `challenge_day` nullable + `CHECK (status = 'OUT_OF_WINDOW' OR challenge_day IS NOT NULL)` | Accepted |
| M-2 | INV-02 trigger covers window, par trace and `comeback_declared_at` | Accepted |
| M-3 | Guard on INSERT, UPDATE and DELETE while locked; cascade from a challenge delete still works | Accepted |
| M-4 | DELETE revoked; `BEFORE INSERT OR UPDATE` guard in the PTZ: no past-date insert, no date or participant move, past pauses immutable, today's pause can't be cancelled | Accepted |
| M-5 | `reached_on_day` = 1-based day from `start_date` (column comment) | Accepted |
| M-6 | CHECKs on the 13 result outcomes (match the engine and service) and on pledge bounds | Accepted |
| M-7 | INV-10 is enforced by test, not grant (DATA_MODEL) | Recorded |

A nit about `STEPPED_BACK` turned out not to be a defect. `STEPPED_BACK` is the outcome and marker for the `WITHDRAWN_HEALTH` state (`service.py` maps one to the other), and that state is already in the leave-side cancel list, which cancels future pauses.
