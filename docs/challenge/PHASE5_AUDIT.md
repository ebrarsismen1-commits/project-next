# Phase 5 — Test & rule audit (C, deliverable 4)

| Field | Value |
|---|---|
| Document | `docs/challenge/PHASE5_AUDIT.md` (new; supersedes nothing. `PHASE4_ENGINE.md` §4 stays the Phase 4 record) |
| Phase | 5 (D-070) |
| Scope | Every ID in `TEST_MATRIX.md`, the `ANTI_CHEAT.md` rules (S-, O-, P-, Parts 2 and 4–7) and `R-MIN-1…8`, checked against the built system |
| Base | `1ae1009`. Run by C on an isolated per-run DB: `uv run pytest -q` → **210 passed** |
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

Not an engine gap, but still open: E1 validation (D-018) is still required before Phase 6 (D-070).
