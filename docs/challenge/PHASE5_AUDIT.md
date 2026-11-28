# Phase 5 — Test & rule audit (C, deliverable 4)

| Field | Value |
|---|---|
| Document | `docs/challenge/PHASE5_AUDIT.md` (new; supersedes nothing. `PHASE4_ENGINE.md` §4 stays the Phase 4 record) |
| Phase | 5 (D-070) |
| Scope | Every ID in `TEST_MATRIX.md`, the `ANTI_CHEAT.md` rules (S-, O-, P-, Parts 2 and 4–7) and `R-MIN-1…8`, checked against the built system |
| Base | `1ae1009`. Run by C on an isolated per-run DB: `uv run pytest -q` → **210 passed**. Update 2026-11-27: E2's `tests/integration/test_phase5_audit.py` (uncommitted, 9 tests) → **222 passed** (§5) |
| Method | A rule is **Covered** only if a named test asserts it. **Unit only** means the engine rule is tested but the API path is not. **Gap** means there is no test, or the rule is not built. Synthetic fixtures only |

Pre-beta column: **B** = must be done before the Free Private Beta (Phase 6). **L** = later or non-blocking.

## 1. TEST_MATRIX

### 1.1 Adversarial (ADV)

| ID | Test(s) | Status | Pre-beta |
|---|---|---|---|
| ADV-01 | `unit/test_arena_par_caps::test_adv01_d1_restores_par_and_prompts` | Covered | — |
| ADV-02 | `unit/test_arena_scoring::test_days_par_floor_drop_limit_s4_and_minor` | Covered | — |
| ADV-03 | `test_adv03_second_comeback_within_90_days` | Covered | — |
| ADV-04 | `integration/test_arena_integration::test_adv04_comeback_marker_and_no_reason_stored` | Covered | — |
| ADV-05 | `unit/test_arena_state_trust::test_adv05_fake_run_held_and_adv09_device_same_rule`; hold flow in `test_adv06_adv07_adv26_…` | Covered | — |
| ADV-06, 07 | `test_adv06_adv07_adv26_confirmed_hold_counts_marked_then_attachment_required` | Covered | — |
| ADV-08 | `test_adv08_fabricated_day_bounded`, `test_adv08_fabricated_300_minutes_counts_100` | Covered | — |
| ADV-09 | `test_adv05_…_adv09_device_same_rule` | Covered | — |
| ADV-10 | `unit/test_overlap::test_ov1_…`, `ov7`; `integration/test_track_api::test_device_import_idempotent_and_merge` | Covered | — |
| ADV-11 | `test_ov8_manual_held_then_answered`, `test_track_api::test_ov8_same_workout_question` | Covered | — |
| ADV-12 | `unit/test_time_union::test_tu1_…`; `test_track_api::test_step_samples_upsert_and_union` (`overlap_corrected`) | Covered | — |
| ADV-13 | `test_ov3_below_threshold_both_count` | Covered | — |
| ADV-14 | `test_adv14_late_joiner_join_day_counts_zero` | Covered | — |
| ADV-15, 16 | `test_ac_sm_08_09_pauses_and_limit` (`retroactive_pause_not_allowed`, `pause_after_activity`); `integration/test_arena_schema::test_m4_…` (DB) | Covered (engine + DB). The API error codes on `POST …/me/pauses` are not asserted | L |
| ADV-17 | `test_adv17_planned_days_range` | Covered | — |
| ADV-18 | `test_adv18_two_session_par_one_per_day` | Covered | — |
| ADV-19 | `test_starter_par_and_adv19_starter_cycling` | Covered | — |
| ADV-20 | `test_adv20_flag_limits_and_minor_protection` | **Unit only.** No API test of `openDispute` (`flag_limit_reached` 429; a minor's 4th flag → 202 moderation) | **B** (G-1) |
| ADV-21 | `test_adv21_creator_cannot_remove_after_start` | Unit only (`invalid_state` at the API is not asserted) | L |
| ADV-22 | `test_adv22_ac_crew_04_06_projection` | Covered | — |
| ADV-23 | `test_fuel_xp::test_xp12_no_nutrition_xp_in_arena`; `test_arena_flow` `_no_nutrition()` | Covered | — |
| ADV-24 | `test_adv24_idempotent_manual_entry` | Covered | — |
| ADV-25 | `test_fuel_xp::test_xp1_…`, `xp2`, `xp11_…` | Covered | — |
| ADV-26 | `test_adv06_adv07_adv26_…` (audit row: IDs, rule, decision) | Covered | — |
| ADV-27 | `test_adv27_backdating_over_48h_rejected`; `test_track_api::test_backdate_limit_48h_rolling` | Covered | — |
| ADV-28 | `test_adv28_late_sync_marker` (engine); `test_arena_flow` (no `LATE_SYNC` on the board) | Covered | — |
| ADV-29 | `test_adv29_con02_snapshot_ignores_later_records` | Covered | — |
| ADV-30 | `test_ac_pgr_05_and_adv30_excess_volume_is_capped_at_one` | Covered | — |

### 1.2 Properties (PROP)

| ID | Test(s) | Status |
|---|---|---|
| PROP-01, 02, 03, 05, 06 | `test_prop01_02_03_05_06_par_properties_random` | Covered (Par). Consistency is covered only by fixed examples |
| PROP-04 | `test_prop04_cap_bounds_random` | Covered |
| PROP-07 | `test_ov7_canonical_values_no_max_no_sum` | Covered |
| PROP-08 | `test_xp6_…`, `xp7_…`, `xp13_app_role_cannot_update_or_delete_ledger` | Covered |
| PROP-09 | `test_prop09_pause_neutral_on_non_paused_days` | Covered |
| PROP-10 | `test_prop10_competition_ranking_random` | Covered |

PROP-01/02 for Consistency mode are not randomised (L, G-12).

### 1.3 Concurrency (CON)

| ID | Test | Status |
|---|---|---|
| CON-01 | `test_con01_two_syncs_same_day_concurrently` | Covered |
| CON-02 | `test_adv29_con02_snapshot_ignores_later_records` | Covered |
| CON-03 | `test_con03_concurrent_ticks_one_transition_set`, `test_ac_sm_03_and_con_03_repeated_tick_same_keys` | Covered |
| CON-04 | `test_con04_leave_and_pause_together_stay_consistent` | Covered |

### 1.4 Simulation regression anchors (§4)

| Anchor | Status | Pre-beta |
|---|---|---|
| Fairness spread, tie rate, sandbag win, days-par spread | **Gap.** No test re-runs `simulations/` on a scoring change, and the simulator is a separate model, not the production engine. These numbers are synthetic, so they are no evidence for the shipped code | **B** (G-5) |

## 2. ANTI_CHEAT

| Rule | Test(s) / evidence | Status | Pre-beta |
|---|---|---|---|
| S-1, S-2 | ADV-01, ADV-03, ADV-04 | Covered | — |
| S-3 (no placement XP) | `test_xp9_placement_gives_no_xp`, `test_xp_co_winners_and_no_placement` | Covered | — |
| S-4 | ADV-02 | Covered | — |
| S-5 telemetry (D1 rate, comeback rate, comeback win rate) | Not built | **Gap** | **B** (G-6). S-5 is defined as beta telemetry |
| S-6 never accusatory | `test_ac_con06_no_loss_wording_in_arena_copy` bans loss wording only | Partial: "cheat", "suspect", "hile", "şüpheli" are not in the banned list | B (G-11, cheap) |
| Part 2 trust | `trust` stored per record (track router); `origin_app` recorded | Partial: no test that a missing `origin_app` or client `recordingMethod` never changes trust, holds or scores | L (G-13) |
| O-1…O-6 | `unit/test_overlap` OV-1…12; `test_track_api::test_ov8_…`, `test_ov11_…` | Covered | — |
| Step time-union, `STEPS_OVERLAP_CORRECTED` > 10 % | TU-1…9; `test_step_samples_upsert_and_union` | Covered | — |
| P-1…P-4 | `test_adv05_…`, `test_other_plausibility_rules` | Covered (unit); P-1 at the API through ADV-06 | — |
| P-5 steps | `test_other_plausibility_rules` (engine, A-4) | Unit only: the 30-min window total from samples is not tested end-to-end | L |
| P-6 | `test_p6_day_overlap_holds_manual_only` | Unit only | L |
| P-7 volume-jump review signal | Not built | Gap (review signal only, no hold) | L |
| Part 4 confirm / attachment | ADV-06, ADV-07, `test_attachment_after_two_confirmations` | Covered | — |
| Part 4 / R-MIN-5: a minor's holds and `SELF_CONFIRMED` visible only to self | Router filters `SELF_CONFIRMED` for others. `test_minor_row_*` checks keys, not marker values | **Gap** | **B** (G-2) |
| Part 5 backdating, late sync, snapshot | ADV-27, ADV-28, ADV-29 | Covered | — |
| Part 5 edit during ACTIVE/GRACE → recompute | `test_ov11_edit_moves_record_out_of_group` (track) | Partial: no test that an edit changes `daily_credits` | L (G-14) |
| Part 6 manual creates 10/day, edits 20/day | Not built | **Gap** | **B** (G-7) |
| Part 6 flags 5 per challenge, minor 3 | Unit only (ADV-20) | → G-1 | B |
| Part 6 comebacks 1/90 days | ADV-03 | Covered | — |
| Part 6 3 concurrent joins (D-033) | `_check_concurrent` (`concurrent_challenge_limit`) is built. No test | Gap | B (G-8, cheap) |
| Part 7 appeal once per item | Route built (`appeal_exists` 409). No test | Gap | B (G-8) |
| Part 7 audit has no health values | ADV-26 | Covered | — |
| Part 7 retention 12 months, then pseudonymised | Purge job not written (E2: "when the purge job lands"); random pseudonym agreed | **Gap** (needs OD-10 legal check) | **B** (G-9) |
| Part 7 audit can't be switched off | No config flag exists. No test | L |

## 3. Minors (R-MIN-*)

| Rule | Test(s) | Status | Pre-beta |
|---|---|---|---|
| R-MIN-1 invite-only, no discovery | `test_crews::test_create_invite_preview_join_and_members`, `test_non_member_gets_404_never_403`. No public list or search route exists today | Partial: no route-inventory test that blocks a future search or discovery route (as `test_no_message_or_chat_routes_exist` does for chat) | B (G-10, cheap) |
| R-MIN-2 | `test_minor_row_projection_for_other_members`, `test_minor_row_projection_on_results`, `test_inv09_minor_sharing_flags_locked_off`, ADV-22 | Covered (D-069) | — |
| R-MIN-3 | `test_bounds_and_minor_upper_factor`, `test_rmin3_minor_weekly_target_at_most_five`, `test_crew_reached_on_day_and_minor_cap`, `test_days_par_floor_drop_limit_s4_and_minor` | Covered | — |
| R-MIN-4 | `test_xp4_minor_gets_no_nutrition_xp`, XP-12 | Covered | — |
| R-MIN-5 disputes: creator not notified, flagger hidden, ≤ 3 received | `test_adv20_…` (engine only) | **Unit only** | **B** (G-1) |
| R-MIN-6 no challenge notifications 21:00–09:00 PTZ, ≤ 1/day | No notification module exists | **Gap (not built)** | **B** (G-3), if the beta sends any challenge notification. Otherwise none may be sent to minors |
| R-MIN-7 minor cannot create with unknown adults | `minor_create_not_allowed` is mapped but never raised. In v1 every participant must be a Crew member, so the case can't occur | Satisfied by construction in v1. No test that challenge participants must be Crew members | L (G-15) |
| R-MIN-8 engine stores the age band only | `arena.participants.is_minor_at_join`; DOB (`birth_year_month`) only in `identity` | Partial: no schema test that no arena or social column holds a birth date | L (G-16, cheap) |

## 4. Gaps

| Gap | What is missing | Owner | Pre-beta |
|---|---|---|---|
| G-1 | Dispute API integration: `openDispute` (self-flag, 6th flag 429, minor's 4th flag → 202 moderation, flagger hidden from a minor, creator not notified), `respondToDispute` `remove` in PROVISIONAL → C-T12 with `provisional_revision` + 1, `dispute_window_closed` | E2 (tests) | **B** |
| G-2 | A minor's confirmed hold: others see no `SELF_CONFIRMED` marker and no hold; the minor sees both | E2 | **B** |
| G-3 | R-MIN-6 notifications: quiet hours and 1/day, in PTZ | E2 build + test, or a product decision to send no challenge notifications to minors in beta | **B** |
| G-5 | Simulation anchors re-run against the production engine (or a regression test pinning engine outputs on the seeded synthetic population) | C (harness) + E2 (CI) | **B** before any fairness claim |
| G-6 | S-5 beta telemetry (aggregates only, no health values) | E2 / product | **B** |
| G-7 | Part 6 rate limits on manual creates (10/day) and edits (20/day) | E2 build + test | **B** |
| G-8 | Tests for `concurrent_challenge_limit` and `appeal_exists` | E2 | **B** (cheap) |
| G-9 | Audit retention and pseudonymisation job (12 months, random pseudonym) | E2 + legal (OD-10) | **B** |
| G-10 | Route-inventory test: no public crew, challenge or profile search or listing | E2 | **B** (cheap) |
| G-11 | Add accusatory words (EN/TR) to the AC-CON-06 banned list | E2 | **B** (cheap) |
| G-12 | Randomised PROP-01/02 for Consistency | C | L |
| G-13 | Trust never depends on `origin_app` or `recordingMethod` | E2 | L |
| G-14 | An activity edit during ACTIVE recomputes `daily_credits` | E2 | L |
| G-15 | Challenge participants must be Crew members (R-MIN-7 by construction) | E2 | L |
| G-16 | Schema test: no birth-date column in arena or social | E2 | L |
| — | P-7 review signal; P-5/P-6 API paths; API error codes for ADV-15/16/21 | E2 | L |

## 5. Update after E2's gap tests (2026-11-27)

`tests/integration/test_phase5_audit.py`: C checked each test's asserts and ran the suite on an isolated DB (222 passed).

| Gap | Test | Status |
|---|---|---|
| G-1 | `test_g1_dispute_api_limits_minor_routing_and_provisional_removal` | **Covered**, with F-2 below still open |
| G-2 | `test_g2_minor_confirmed_hold_is_private` | Covered |
| G-8 | `test_g8_concurrent_challenge_limit`, `test_g8_appeal_once_per_item` | Covered |
| G-10 | `test_g10_no_public_search_or_listing_routes`, `test_g10_crew_listing_is_scoped_to_the_caller` | Covered |
| G-11 | `test_g11_no_accusatory_words_in_arena_copy` | Covered |
| G-15 | `test_g15_only_crew_members_can_join` | Covered |
| G-16 | `test_g16_no_birth_date_outside_identity` | Covered |
| G-9 | E2 reports that the account purge does P-T17 (`LEFT`), uses a random per-challenge pseudonym, and keeps finished results as "Former member" (E-CREW-5) | Partial: the 12-month audit retention is not built. The OD-10 legal check is still open |
| G-3, G-5, G-6, G-7, G-13, G-14 | — | Open (need builds or decisions) |

**New findings from E2's questions**

| ID | Finding | Rule | Requested change | Pre-beta |
|---|---|---|---|---|
| F-1 | `open_dispute_count` counts `OWNER_RESPONDED` as open. Disputes resolve only inside C-T13, through `trust.resolve_at_window_end`. So a dispute the owner already answered ("keep") holds FINAL until `provisional_at + 7 d`, the same as an unanswered one | DS-T5: `OWNER_RESPONDED → RESOLVED_KEPT_BY_OWNER` at dispute-window end. R-FIN-3: finalisation waits only for **open** disputes, at most 7 d | **Proposed (needs governance OK):** at `dispute_window_ends_at`, move `OWNER_RESPONDED → RESOLVED_KEPT_BY_OWNER` (DS-T5); also do this at response time when the window has already ended. Only `OPEN` holds FINAL, and it becomes `RESOLVED_EXPIRED` at the 7-day limit (DS-T6). An **unanswered** flag delaying FINAL up to 7 d is intended: it gives the owner time to respond | **B** |
| F-2 | `GET …/disputes` returns no flagger identity to anyone | R-DISP-2 + D-033 (OD-11 closed: "flagger visible"); R-MIN-5 exception | The **rule is right**. Return the flagger's `display_name` (not the user id) to the flagged **adult** owner only. Never to a minor owner (R-MIN-5), and not to the creator (the rule names only the flagged participant). Add asserts to G-1 | **B** |

Not an engine gap, but still open: E1 validation (D-018) is still required before Phase 6 (D-070).

## 6. Open items by kind of action (for governance, 2026-11-27)

D-071 (v1 is iOS only): no TEST_MATRIX ID is Android-only. The only Health Connect item in this audit is the `origin_app` check under G-13, now marked deferred (D-071).

Kinds: **(a)** a rule decision by governance/Challenge (D-030), with C's recommended option first; **(b)** a build, test or device run; **(c)** a Founder action.

| Item | Kind | What is needed | C's recommendation |
|---|---|---|---|
| G-3 R-MIN-6 notifications | **(a)** then (b) | Decide whether the beta sends challenge notifications to minors | **Option 1 (recommended):** in the beta, minors get **no challenge push notifications**, only in-app state. Back it with a test that none is queued for a minor. Build the PTZ quiet hours (21:00–09:00) and the 1/day limit before any notification ships to minors. Option 2: build quiet hours and 1/day now, with tests, before the beta |
| G-5 simulation anchors on the production engine | (b) | C writes a harness that runs the seeded synthetic population (seed 20261124) through the production engine (`sv-1.1.0`) and checks the TEST_MATRIX §4 anchors. E2 wires it into CI | No decision now. If an anchor falls outside tolerance, that becomes an (a) decision and no fairness claim is made until it is settled |
| G-6 S-5 beta telemetry | **(a)** then (b) | Decide the scope and the alert thresholds | **Recommended:** server-side aggregates only, computed from existing arena tables: D1-flag rate per join, comeback claims per user per 90 days, comeback-marked vs other win rate by unit type. Weekly, k ≥ 10 participants per cell or suppressed. No new data collection, no per-user export, no health values. Proposed alert thresholds `[C3]`, placeholders until beta data exists: the D1-flag rate is > 2× the synthetic rate in `c3_results.json`, or the comeback-marked win-rate gap is > +0.13 (the top of the D-044 accepted residual). These are not derived from real users |
| G-7 Part 6 rate limits | (b) | Build and test manual creates ≤ 10/day and edits ≤ 20/day (values already set `[C3]`), with neutral reject copy (Brand) | No decision needed. Same limits for minors |
| G-9 audit retention and pseudonymisation | **(c)** and (b) | Founder: obtain the OD-10 legal check (KVKK) on the 12-month retention and on pseudonymising instead of deleting. Then E2 builds the retention job | Keep 12 months then aggregate-only, as `[C3]`, unless legal advice says otherwise |
| G-13 trust never depends on `origin_app` / `recordingMethod` | (b) | E2 test now, for HealthKit and manual sources. The Health Connect `origin_app` part (ANTI_CHEAT Part 2, Q3; D-046) is **deferred (D-071)**: v1 is iOS only | No decision |
| G-14 an edit during ACTIVE recomputes `daily_credits` | (b) | E2 integration test | No decision |
| F-1 kept dispute holds FINAL 7 d | **(a)** then (b) | Decide when a dispute the owner already answered stops holding FINAL | **Option 1 (recommended):** apply DS-T5 at dispute-window end. OWNER_RESPONDED → RESOLVED_KEPT_BY_OWNER at `dispute_window_ends_at`, or at response time if the window has already ended. Only OPEN holds FINAL, up to +7 d (DS-T6). C splits the engine helper, E2 adapts `open_dispute_count`. Option 2: keep today's behaviour (any dispute holds 7 d) and change R-FIN-3/DS-T5 to say so |
| F-2 flagger identity to the flagged adult | (b) | E2 returns the flagger `display_name` to the flagged adult owner only, with asserts | No decision: settled by R-DISP-2 + D-033, with the R-MIN-5 exception |

## 7. G-5: simulation anchors on the production engine (2026-11-28)

**Harness:** `services/api/tests/regression/test_sim_anchors.py`, written by C, uncommitted.
- It takes the synthetic population from `simulations/scoring_sim.py`: personas, 91-day history, challenge series, seed 20261124 and config `R14_approved_D042` (m 2.0, h 0.75, threshold 0.8, days-par floor).
- Par, caps, ranking and days-par come **only** from the production engine (`ARENA_SEED` = arena part of `sv-1.1.0`).
- Uncalibrated participants pick the honest starter level, as the simulator assumes.
- Scale matches `results.json`: 20,000 baseline crews and 8,000 sandbag crews.
- The draws use fresh RNGs (seed, seed + 1), so the population is equivalent to the simulator's but not the identical draws.
- All data is synthetic. Run time is about 27 s.

**Result: 3 of 4 anchors are outside tolerance.** The test is marked `xfail(strict=True)` until the decision below.

| Anchor | TEST_MATRIX §4 | Production engine (A-3 as built) | In tolerance? |
|---|---|---|---|
| Par fairness spread | 0.040 ± 0.02 | **0.078** | No |
| Par tie rate | 0.812 ± 0.03 | 0.805 | Yes |
| Sandbag member-0 win (Par) | 0.367 ± 0.02 | **0.343** | No (lower = better for honest members) |
| Consistency (days-par) spread | 0.035 ± 0.02 | **0.075** | No |

Win rates by persona, Par baseline (production): walker 0.275, weekend 0.272, runner 0.261, cyclist 0.255, pilates 0.246, strength 0.245, **returner 0.197**.

**Cause, isolated by switching one rule at a time (8,000/4,000-crew diagnostics, then confirmed at full scale):**

1. **Calibration gate A-3** (≥ 4 active days in the last 14) drives both spread failures.
   - It treats 34 % of `returner` and 44 % of `weekend` participants as uncalibrated, even though they have 13 weeks of history. They then get starter par.
   - A returner's honest level is below the lowest starter value (60 min), so they are pushed up to it and win less (0.197).
   - Weekend participants round down to 120 min and win more.
   - Without the gate: Par spread 0.049, Consistency spread 0.042.
2. **S-1 (D1 restore)** lowers the sandbag win from 0.370 to 0.343.
   - The simulator's R14 run has no D1 rule, so the 0.367 anchor predates S-1.
   - 0.343 is +0.093 over the fair 0.25, inside the D-044 accepted residual (+0.08 to +0.13).
   - This change is intended, not a defect.

**Options tested at full scale:**

| Calibration rule | Par spread | Tie | Sandbag m0 | Cons. spread |
|---|---|---|---|---|
| A-3 as built: 4 active days in last 14 | 0.078 | 0.805 | 0.343 | 0.075 |
| **4 active days in last 28 (the par base window)** | **0.053** | 0.798 | 0.332 | **0.041** |
| 3 active days in last 14 | 0.063 | 0.798 | 0.338 | 0.054 |
| 2 active days in last 14 | 0.054 | 0.798 | 0.334 | 0.043 |

**(a) Decision for governance (CD-045, proposed):**

- **Option 1 (recommended):**
  - Change A-3 to "≥ 14 days since first data **and ≥ 4 active days in the last 28**". This is the 4-week window the par median uses, so it matches PAR §1's reason ("with fewer than 4 active days, the median is mostly zeros").
  - Re-pin the sandbag anchor to the production value with S-1 (0.332 ± 0.02) and keep the other three anchors.
  - Under this rule, Par spread 0.053 and Consistency spread 0.041 are inside tolerance, and the tie rate is 0.798.
  - C changes `par.is_calibrated`: a new constant `calibration_active_window_days = 28`, and `calibration_days` stays 14 for the span. The unit test is updated too, and removes the `xfail`. `sv-1.1.0` is released, and the change gives different outcomes for identical inputs, so it needs a **MAJOR** scoring row (`sv-2.0.0`, R-VER-2, R-16). Running and pinned challenges keep `sv-1.1.0` (R-VER-1).
- **Option 2:**
  - Keep A-3 and re-pin all four anchors to the production values (0.078 / 0.805 / 0.343 / 0.075).
  - This accepts that 2–3-day-a-week participants with long histories get starter par, and that the returner persona wins about 0.20 against a fair 0.25.
- **Option 3:** "2 active days in last 14". The spread is similar to Option 1, but it calibrates people with very sparse recent data. Not recommended.

**Anti-cheat cost: "dropout sandbag"** (8,000 crews each, synthetic). Member 0 records nothing for the days before join, and once uncalibrated picks the lowest starter level. Fair win share is 0.25.

| Calibration rule | 14 inactive days | 28 inactive days |
|---|---|---|
| A-3 as built (4 in 14) | **0.376** | 0.371 |
| Option 1 (4 in 28) | **0.299** | 0.375 |

- Under A-3, two inactive weeks are enough to skip D1 (S-1) and take a low starter par. That is the same gain as the residual sandbag accepted in D-044, and it bypasses S-1.
- Option 1 doubles the effort needed: four inactive weeks. It cuts the 14-day exploit to +0.05.
- Option 2 keeps the A-3 exploit.
- Option 3 (2 in 14) was not run for this scenario. Like A-3, it uses a 14-day window.

In every option, the returner's honest weekly level can sit below the lowest starter value (60 min/week). This is a separate placeholder `[C2]` that real beta data should recalibrate. No fairness claim is made for real users until then.

**Unrelated test found during the full run:** `test_arena_schema.py::test_m4_…` uses `date.today()` (machine local time) for a participant in `UTC`. It fails between 00:00 and 03:00 local time (+03). Fix: use `datetime.now(UTC).date()`. This is an E2 test, and the trigger is correct.

## 8. Rule check: a manual entry retried after the G-7 daily limit (2026-11-28)

Brand's question: an entry rejected by the daily create limit is kept on the device and retried after local midnight with its original date. What happens if that date falls in a challenge window that has since closed?

The reading proposed by governance and Brand is **partly correct**. The correct reading:

1. **Server time counts, not the queue time.** The server treats the retry as a new manual entry. `created_at` is the server time of the accepted retry. The time the entry was first queued on the device is client-supplied and is never used. So R-ACT-3 / D-059 apply from the retry: the original start may be at most 48 h before the retry, and never before the participant's window start. Otherwise the retry is rejected as backdating.
2. **The cutoff is grace end, not PROVISIONAL.** Under R-GRACE-2 a manual entry for a start inside the window counts only if it arrives **before grace end** (48 h after the latest window end, R-GRACE-1), within R-ACT-3 (R-GRACE-3). At grace end the contribution set is snapshotted (R-GRACE-4, R-ACT-5). An entry that arrives in `PROVISIONAL` or `FINAL` is kept in the personal log but **never** changes the challenge result, provisional or final. The only post-grace change is an owner removal in a dispute (R-DISP-5).
3. **No late-sync marker.** "Late sync" (ANTI_CHEAT Part 5, ADV-28) is for **device** records whose `first_seen_at − started_at` > 72 h. A retried manual entry is `SELF_REPORTED`. It gets the normal manual-entry rules: P-1…P-6 holds and the same-workout question (O-5). It does not get the late-sync marker.
4. **The limit applies again.** The retry counts toward the new day's G-7 limit (10 creates per day).

In practice, a queued entry still counts if it is retried within 48 h of its start and before grace ends. Brand copy should not promise more than that.
