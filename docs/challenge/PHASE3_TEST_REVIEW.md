# Phase 3 — Test Review Checklist (Track dedup, time-union, XP)

| Field | Value |
|---|---|
| Document | `docs/challenge/PHASE3_TEST_REVIEW.md` |
| Phase | 3 (D-056). C reviews E's tests; C writes no engine or service code |
| Status | **Proposed.** These are the fixtures and expected values C checks E's tests against. E may add more. A case counts as covered when a test asserts the expected value below |
| Sources | `ANTI_CHEAT.md` Part 3 (O-1…O-6), `DATA_MODEL.md` §3.2 (time-union, CD-038), `TEST_MATRIX.md`, `SCORING_SPEC.md` §10.1, D-040, D-048 |

The time-union values were checked with a throwaway script in C's scratchpad. That script is not in the repo and is not engine code. All fixtures are synthetic. Times are local unless a zone is given.

## 1. Same-source step time-union

| ID | Samples (same `source_device_key`) | Expected `union` | `raw` | `overlap_share` | Marker |
|---|---|---|---|---|---|
| TU-1 | 10:00–10:10, 600 steps; 10:05–10:15, 300 steps | **750** | 900 | 0.1667 | `STEPS_OVERLAP_CORRECTED` |
| TU-2 | 23:50–00:10, 1,200 steps | **600 on day 1, 600 on day 2** (pro rata, CD-038) | 600 / 600 | 0 / 0 | — |
| TU-3 | 00:00–00:10, 600 steps; zero-duration 50 steps at 12:00 | **650** (point count added) | 650 | 0 | — |
| TU-4 | Two samples with identical times, 600 each, different `source_id` | **600** | 1,200 | 0.5 | Marker set |
| TU-5 | Phone 600 and watch 600, same times, different `source_device_key` | **Never merged**: 600 per key; only the declared key counts (R-MET-4) | — | 0 per key | — |
| TU-6 | 22:30–22:40 UTC, 1,000 steps; PTZ `Europe/Istanbul` (UTC+3) | Counted on the **next local date** (01:30–01:40) through `steps_by_day(…, tz=PTZ)`, not the profile-tz cache (R-03) | — | — | — |
| TU-7 | 23:59:50–00:00:10, 3 steps (no overlap) | Stored **1 on day 1, 1 on day 2** (each day floored from 1.5) | 1.5 / 1.5 | **0 / 0** with CD-039 | — (see §1.1) |
| TU-8 | TU-1 inserted in reverse order | Identical to the forward order (PROP-06) | | | |
| TU-9 | Re-upload of the same `source_id` with changed steps | Upsert; the union uses the new value only | | | |

### 1.1 Counterexample found while preparing TU-7 (CD-039, proposed)

The CD-038 / R-21 text computes `overlap_share = (raw − union) / raw` with `union` **already floored**. A midnight split produces fractional raw amounts, so rounding alone can push the share above 0.10 when nothing overlaps.

Example (TU-7): a 20-second sample with 3 steps crosses midnight. Day 1 gets `raw` = 1.5, which floors to a union of 1, so the share is (1.5 − 1) / 1.5 = 0.33. Both days are falsely marked `STEPS_OVERLAP_CORRECTED`.

**Fix (CD-039):** compute `overlap_share` from the **unrounded** union; floor only the stored step total.

Accepted side effect: flooring each day separately can lose up to 1 step per sample split at midnight (1.5 + 1.5 → 1 + 1). This changes no score materially and is documented rather than fixed.

## 2. Activity overlap (O-1…O-6)

| ID | Records | Expected |
|---|---|---|
| OV-1 | Device run A 10:00–11:00; device run B 10:30–11:00 | Overlap 30 min ≥ 0.5 × 30 → **one merge group** |
| OV-2 | A 10:00–11:00; B 10:45–11:15 | Overlap 15 = 0.5 × 30 → **merged** (threshold inclusive) |
| OV-3 | A 10:00–11:00; B 10:46–11:16 | Overlap 14 < 15 → **both count** (documented residual, ADV-13) |
| OV-4 | Watch run with workout summary vs phone record without one, same time | Watch canonical (O-3b); phone record `merged_into_id` = watch |
| OV-5 | Two device records, both with summary; `first_seen_at` 09:00 vs 09:05 | The 09:00 record is canonical (O-3c) |
| OV-6 | As OV-5 with equal `first_seen_at` (same batch) | **Lowest id** canonical (O-3d, required tiebreak, D-046) |
| OV-7 | Canonical 5.0 km; merged duplicate 5.6 km | Counted **5.0** (O-4: no max, no sum) |
| OV-8 | Manual 45 min overlapping a 40 min device run | Manual **held** (O-5). `answerSameWorkout(true)` → merged into the device record; `false` → both count |
| OV-9 | Run 10:00–10:40; strength 10:20–11:00 (different families) | Both kept, `OVERLAP_DIFFERENT_TYPE`. `ACTIVE_MINUTES`: only the longer counts (a 40/40 tie → canonical order O-3). `SESSIONS`: each has 20 min of non-overlapping time ≥ 10 → **both count** |
| OV-10 | A 10:00–10:40, B 10:20–11:00, C 10:40–11:20 (all device, no summary, same `first_seen_at`): A–B and B–C overlap, A–C don't | **Star grouping (CD-042, D-060):** A canonical (lowest id); B `merged_into` A; **C stays canonical** (it doesn't overlap A). `ACTIVE_MINUTES` = **80** (A 40 + C 40). *Superseded expectation: one transitive group, 40 min* |
| OV-11 | An edit moves B out of the overlap | Group recomputed in the same transaction; B counts again; no reader sees a half-merged state |
| OV-12 | Walking (phone) vs running (watch) for the same outing | Same family `WALK_RUN` → merged (DATA_MODEL §3.1) |

## 3. XP ledger (D-040, D-048)

| ID | Setup | Expected |
|---|---|---|
| XP-1 | Active day + Par Challenge finished at 100 % on the same day | 10 + 30 + 30 = **70**, all awarded; challenge XP is not cut (D-048) |
| XP-2 | 20 qualifying activities in one day | **One** `ACTIVE_DAY` (10) |
| XP-3 | Active day + nutrition log day | **15**; `nutrition_total` = 5 |
| XP-4 | A minor logs nutrition | **No** `NUTRITION_LOG_DAY` row (R-MIN-4) |
| XP-5 | The same award request ×3 with one idempotency key | One row (ADV-24) |
| XP-6 | The day's only activity is deleted after the active-day award | `REVERSAL` −10 referencing the original; balance ≥ 0 |
| XP-7 | Reversing the same transaction twice | The second attempt is rejected (`reverses_id` unique) |
| XP-8 | 3 challenges finalise on the same day, each finished + par met, plus an active day | 3 × 60 + 10 = **190** |
| XP-9 | Rank 1 vs rank 3 at finalisation | Same XP; placement = 0 |
| XP-10 | Two concurrent `ACTIVE_DAY` events for one date | One row (locked counter, CON-01) |
| XP-11 | Behaviour cap binds | Current sources max out at 15/day, so the 50 cap **can't bind in production**. Test it with a test-only constant (e.g. cap 12: active day 10 + nutrition 5 → 2 of the 5 nutrition XP awarded). This proves the cap is read from `scoring_versions`, not a literal |
| XP-12 | Any arena response for a user who has nutrition XP | Contains no nutrition XP (R-XP-6, ADV-23) |
| XP-13 | Ledger rows | The app role has no UPDATE/DELETE grant (PROP-08) |

## 4. What C checks in each test PR

- Every ID above maps to at least one test asserting the exact expected value. Gaps go back to E.
- Fixtures are synthetic and labelled. No real user data.
- Time-union and overlap tests run against real Postgres (ARCHITECTURE §8), not a mock of the range index.
- Determinism: TU-8 and OV-10/11 run with shuffled insertion order.
- Constants come from the versioned registry (R-16), never inline numbers in service code.

## 5. Review result — vertical slice (2026-11-27)

**Run by C on the local Postgres container:** `.venv/bin/python -m pytest -q` → **53 passed, 1 skipped**, the same as E's report. Per test:
- TU-1…TU-9: pass (`tests/unit/test_time_union.py`).
- OV-1…OV-10 and OV-12: pass (`tests/unit/test_overlap.py`). OV-8 and OV-11 also pass via the API (`tests/integration/test_track_api.py`).
- XP-1…XP-11 and XP-13: pass (`tests/integration/test_fuel_xp.py`). XP-12 is skipped until the Phase 4 arena endpoints.

C read every assertion: each one asserts the exact expected value from §1–§3.

**Verdict: fixtures covered and passing.** Three findings:

| ID | Severity | Finding | Requested change |
|---|---|---|---|
| RV-1 | **Rule mismatch** | `refresh_active_day_xp` awards `ACTIVE_DAY` when the day's **summed** active minutes reach `active_day_min_minutes` (10). SCORING_SPEC §10.1 says "≥ 1 valid activity of ≥ 10 min, **or a steps day ≥ 2,000**". (a) Two 5-minute entries now earn the day. (b) The steps branch is missing, so a walker who logs only steps never earns active-day XP. That works against the walker persona and inclusion | Implement the spec: one non-merged, non-held activity of at least 10 min, **or** a declared-source `steps_union ≥ 2,000`. Add constant `active_day_min_steps = 2000` to `scoring_versions`. Add tests: two 5-min entries → no award; 2,000 steps only → award. `active_day_min_minutes = 10` is **confirmed** (matches SESSIONS ≥ 10 min, CHALLENGE_RULES §4.1) |
| RV-2 | **Governance** | `fuel_target_kcal_min = 1500` is enforced and tested as a working rule. It is labelled PLACEHOLDER, but it has no cited source (CD-041), and the error code `target_below_safe_minimum` implies a validated safety value | S-431 stays behind a feature flag that defaults to off until the RK-026 review. Rename the code to `target_below_minimum`. The test should check that the bound is read from constants, not the number 1500 |
| RV-3 | Spec issue (C's own fixture) | OV-10 asserts **transitive** grouping. A–B and B–C overlap, A–C don't, and all three merge into A, so only 40 min count when the records cover 80 min. If B is a duplicate of A and C is a separate workout, C is lost | Proposed CD-042: group around the canonical record (star grouping). A record merges only if it overlaps a **canonical** record by O-1, so C stays its own group and 80 min count. Needs governance; OV-10 changes only after approval |

Minor: TU-5 calls `step_union` per key directly. Please add an integration case that uploads phone and watch samples together and checks that `daily-steps` returns two rows.

### 5.1 Re-check after D-060 fixes (2026-11-27)

**Run by C:** `cd services/api && uv run pytest -q` → **58 passed, 1 skipped in 2.22s** (XP-12 skipped until Phase 4).
- RV-1 is closed. Three new tests: two 5-min entries → no active day; 2,000 steps only → 10 XP; 1,999 steps → none. `active_day_min_steps = 2000` is in `scoring_versions`.
- RV-2 is closed. `PN_FEATURE_FUEL_REFERENCE` defaults to off (`404 feature_disabled`). The error code is now `target_below_minimum`. The test reads the bound from constants, with no literal. The constant is labelled "UNSOURCED PLACEHOLDER (CD-041)".
- RV-3 / CD-042 is closed. `group()` builds star groups (best by O-3, merge only records that overlap the canonical, repeat). `test_ov10_star_grouping_cd042` asserts a canonical, b → a, c canonical, 80 min.
- The minor item is closed: `test_tu5_phone_and_watch_two_rows`.
- C confirms E's choice for the personal `ACTIVE_DAY` outside challenges: use the **highest** single `source_device_key` total that day, never the sum (phone + watch would double count). Inside challenges, only the declared key counts (R-MET-4).

**Verdict: Phase 3 slice approved by C for TU/OV/XP.** No open findings.
