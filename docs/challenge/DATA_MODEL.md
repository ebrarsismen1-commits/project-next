# Arena & Progression — Rule Invariants and Schema Review (Phase 2)

| Field | Value |
|---|---|
| Document | `docs/challenge/DATA_MODEL.md` |
| Phase | 2 (D-047). Documents only; engine code is C4 / Phase 4 |
| Status | **SIGNED OFF by C (2026-11-26)** for `DATABASE_SCHEMA.md` §4 (track parts used by arena), §6 and §7: R-01…R-06 and R-08 verified as applied. R-07 and R-09…R-22 are accepted by E for the next revision and must land before the Phase 3 migrations; C re-checks them then |
| Split (agreed with E, 2026-11-26) | E owns table shape and final names. C owns rule invariants. Names below are E's; columns marked *(new)* are C's requirements, and E chooses the final names |
| Sources | `CHALLENGE_RULES.md` rules-1.1.0, `STATE_MACHINE.md`, `SCORING_SPEC.md` scoring-1.0.0, `PAR_BASELINE_PROPOSAL.md`, `ANTI_CHEAT.md` (CD-034/035, D-044/046), `TEST_MATRIX.md` |

## 1. Review findings

Severity:
- **B (blocking):** without the fix a rule can't be computed or enforced.
- **N:** needed, but it can't produce a wrong score.
- **Q:** question.

### 1.1 Blocking

| ID | Table | Finding | Rule | Requested change |
|---|---|---|---|---|
| R-01 | `arena.participants` | **`planned_active_days` (a_i) is missing.** The daily cap `min(m·par/a, h·par, ceiling)` can't be computed without it | R-PGR-1, CD-027, D-042 | Add `planned_active_days smallint CHECK (2..7)`, locked at `target_locked_at` |
| R-02 | `arena.contributions` | The cap applies **per participant per challenge day across all activities**, not per contribution. A `capped_amount` per activity row has no defined allocation when two sessions share a day (E-PGR-12). There is also no per-day place for `qualifies` (Consistency, Crew `QUALIFYING_DAYS`) or `is_paused` | R-PGR-1, R-CON-2, R-CON-7, R-PAUSE-3 | Add a per-day table, e.g. `arena.daily_credits(participant_id, challenge_day, local_date, raw_amount, held_amount, counted_amount, qualifies, is_paused, steps_overlap_corrected, scoring_version, input_hash, frozen_at)`, PK `(participant_id, challenge_day)`. `contributions` keeps per-record rows with a `status` (§2.4). Drop `capped_amount` |
| R-03 | `track.daily_steps`, scoring interface | Challenges attribute steps to days in the **locked PTZ** (R-TIME-3). `daily_steps` is computed in the user's *current* `timezone`, which changes when they travel. After a trip, the union for a PTZ day can't be read from `daily_steps` | R-TIME-2/3, R-MET-4 | Scoring interface `steps_by_day(user_id, source_key, tz, from_date, to_date)`, computed from `step_samples` for the given tz. `daily_steps` stays as the personal-view cache. Samples that cross local midnight are split pro rata by time (§3.2) |
| R-04 | `track.step_samples`, `daily_steps`, `participants.declared_step_source` | `source` is `DEVICE:healthkit`, but R-MET-4's declared source is *phone **or** watch*. HealthKit gives one `source` for both, so (a) the declared source can't be expressed and (b) the "same-source" union would max-merge phone and watch. That is cross-source merging, which v1 says it doesn't do. Engineering observed `sourceId`/`sourceName` filled 28/28 on the simulator | R-MET-4, ANTI_CHEAT Part 3 | Add a finer source key *(new)* `source_device_key` (HealthKit source bundle/revision, Health Connect `dataOrigin` + device when present) to `step_samples` and to the `daily_steps` key. The time-union runs per `(user, source, source_device_key)`. `declared_step_source` stores that key. If Health Connect doesn't expose it, the fallback is a per-platform key and the union of that platform only, documented as a limitation (D-046 Q3 conditional) |
| R-05 | `arena.challenges` | Fields needed by guards and timers are missing: `duration_days`, `late_join_allowed`, `max_participants`, Crew Goal `pledge_per_week` (`p`) and `crew_metric`, `name`, `cancel_reason`, `active_started_at` (24 h cancel window), `grace_ends_at`, `provisional_at`, `dispute_window_ends_at`, `provisional_revision`. `CHECK end_date > start_date` allows D = 2..6 | R-CANC-2, R-LATE-1, §9.2, R-FIN-2/3, C-T12 | Add the columns. Replace the check with `end_date = start_date + duration_days − 1 AND duration_days BETWEEN 7 AND 42` |
| R-06 | `arena` | **No transition log with an idempotency key.** `engine_audit` records decisions, but nothing makes a repeated scheduler tick a no-op | AC-SM-03, CON-03, INV-2 | Add `arena.challenge_events(id, challenge_id, transition, transition_key UNIQUE per challenge, from_state, to_state, reason, actor_type, occurred_at)`. Key rule: `C-T4` → `"C-T4"`; repeatable `C-T12` / `C-T14` → `"C-T12#<revision>"`; participant transitions → `"P-T8:<participant_id>"` |

### 1.2 Needed (non-blocking)

| ID | Table | Finding | Requested change |
|---|---|---|---|
| R-07 | `participants` | Par is stored only as `par_value` + `par_source`. Transparency ("how was my par set?"), the starter-par limits and the S-1 restore need the derivation trace. Without it, a dispute about a target (R-DISP-1) can't be answered | Par fields *(new)*: `par_kind` (`HISTORY`/`STARTER`/`COMEBACK`/`RESTORED_D1`), `starter_level`, `d1_flagged`, `band_applied`, `bound_clamped`, `target_total`, `cap_day`, `par_inputs` (jsonb: 4 weekly totals, 13-week median, 90-day median, prev par; owner-only), `par_scoring_version`, `par_input_hash`. Either on `participants` or in a 1:1 `par_snapshots` table |
| R-08 **(B, reclassified 2026-11-26)** | `qualifying_rules` | `w_i` (weekly target days) is missing, and so are the days-par trace values `w_raw` / `w_floor` | Add `weekly_target_days smallint CHECK (1..6)` (≤ 5 for minors, R-MIN-3), `w_raw`, `w_floor` |
| R-09 | `participants` | Missing: `window_start_date`, `window_days` (D_i, late join), `joined_on_day` (marker), `rules_ack_version`, `consent_status`, `share_activity_list`, `share_crew_contribution`, `state_reason` (X-2 `CHALLENGE_CANCELLED` must not trigger the rejoin block) | Add them. Add the check `NOT is_minor_at_join OR (NOT share_activity_list AND NOT share_crew_contribution)` (R-MIN-2) |
| R-10 | `participants.state` + `social.invitations` | Invitation state is stored twice (`INVITED`/`DECLINED`/`EXPIRED`/`REVOKED` in both) | Store it in one place. C prefers `social.invitations` for invitation state, with arena participant rows created on accept (STATE_MACHINE §3 projection). Either is fine if one is the source of truth |
| R-11 | `contributions` | No per-record status or markers. The unique key includes `input_hash`, so superseded rows accumulate and "current" is undefined | Add `status` (`COUNTED`/`HELD`/`MERGED`/`PAUSED_DAY`/`OUT_OF_WINDOW`/`WRONG_FAMILY`/`REMOVED_IN_DISPUTE`), `markers` text[] (`SELF_CONFIRMED`, `LATE_SYNC`, `DISPUTED`), `record_version`. Recompute **replaces** a participant-day's rows (delete + insert in one transaction) until `frozen_at`. Amounts are copied, so a closed challenge doesn't read live track rows (R-GRACE-4) |
| R-12 | `results` | No provisional/final distinction or revision; no `rankable`, `rank`, `markers` or `score_rank_value` (round half-up to 4 decimals); no challenge-level row for Crew Goal (`G`, crew progress, `REACHED`/`NOT_REACHED`/`NO_RESULT`, `reached_on_day`) or for PGR/Consistency `NO_RESULT`; no `reason_code` for post-final corrections | Add `result_kind` (`PROVISIONAL`/`FINAL`) + `revision`, the fields above, and a `challenge_results` table. Insert-only for `FINAL` (R-FIN-4/5) |
| R-13 | `disputes` | Only `activity_id` is stored, but R-DISP-1 also allows flagging a **target**. There is no flag to hide the flagger's identity for minors, and no flagger note | `target_type` (`CONTRIBUTION`/`PAR`), `target_ref`, `note`, `hide_flagger_identity`. Service limits: ≤ 5 per flagger per challenge and ≤ 3 received per minor, checked under the challenge row lock |
| R-14 | holds (§11 point 4) | **A separate holds table is needed.** Holds have a lifecycle (open → confirmed / edited / deleted / released). "Self-confirmed" is a counted marker, and two confirmed holds in 30 days trigger the attachment requirement. Appeals are allowed once per hold. A minor's holds are visible only to themselves. One `hold_reason` column can't carry any of this. Also, ARCHITECTURE §2 rule 2: arena must not write `track` rows directly | `arena.activity_holds(id, record_type, record_id, user_id, rule_id, rule_version, state, opened_at, resolved_at)` and `arena.appeals(id, user_id, object_type, object_id, state, …)` with unique `(user_id, object_type, object_id)`. Keep `track.activities.trust` if E prefers, written **only through a track service method** called by arena, never by direct write. Move O-5's "same workout?" state to `activity_holds` (rule `O-5`) so all holds share one lifecycle |
| R-15 | `arena` | No per-user integrity state | `arena.user_integrity_state(user_id, attachment_required_until, starter_races_used, starter_first_used_at)` for the Part 4 attachment rule and the starter-par limits (2 races or 28 days). Lockable, O(1) |
| R-16 | `arena` | Constants aren't versioned as data | `arena.scoring_versions(scoring_version PK, rules_version, constants jsonb, released_at)`: m, h, ceilings, bounds, minor factor, `c`, pause share, timers, D1 ratio, days-par share, XP table. Released rows are immutable and all versions stay executable (R-VER-5) |
| R-17 | `engine_audit` | Part 7 fields are missing | Add `actor_type`, `actor_ref` (HMAC of user id, never raw), `object_type`, `object_id`, `rule_id`, `rule_version`, `decision`. Insert-only grant; 12-month retention, then aggregate-only. Column whitelist test: no values or notes (ADV-26) |
| R-18 | `xp_ledger` | Source set too coarse for the XP table; no `reverses_id`; no `scoring_version` | `source` ∈ `ACTIVE_DAY`/`CHALLENGE_FINISHED`/`PAR_MET`/`CONSISTENCY_ON_TARGET`/`CREW_GOAL_REACHED`/`NUTRITION_LOG_DAY`/`REVERSAL`; `reverses_id` unique when not null; deterministic idempotency keys (§2.6). `NUTRITION_LOG_DAY` never for a user whose `is_minor` is currently true (R-MIN-4) |
| R-19 | XP daily cap | **Counterexample → CD-036.** Daily sources max 10 + 5 = 15/day, so the 50 cap binds only on per-challenge XP: 10 + 30 + 30 = 70 → 50 when a Par Challenge finalises. The user is told "+30" and doesn't get it, and XP then depends on scheduler timing | **Approved (D-048):** the cap applies to daily behaviour sources only; per-challenge XP is bounded per challenge (≤ 60) and by the 3-concurrent-challenge limit. E implements `xp_daily.behaviour_total` for the cap check |
| R-20 | `badges` | No revocation fields and no per-challenge uniqueness | `challenge_id`, `revoked_at`, `revoke_reason CHECK (= 'CONFIRMED_FRAUD')`; unique `(user_id, badge_id, challenge_id)` (R-FIN-5) |
| R-21 | §4.2 time-union | Unspecified: midnight-crossing samples, zero-duration samples, and the overlap measure | §3.2 below. The overlap measure is C's: `(raw_sum − union) / raw_sum`. The share of overlapping *samples* (E's step 5) can be high with tiny overlaps. `floor` rounding is accepted |
| R-22 | `activities` | Activity-family list for O-1 (E's §11 point 1) | §3.1 below |

### 1.3 Answers to E's open points (§11)

1. **Activity families for O-1:** §3.1.
2. **Anonymisation after purge, all three modes:**
   - Acceptable. Results and contributions stay with a per-challenge pseudonym and are shown as "former member".
   - PGR/Consistency: the ranks of others don't change.
   - Crew Goal: counted contributions remain (CD-016).
   - Deleting an account during `ACTIVE` is P-T17 → `LEFT`, which removes the remaining-days share from `G`.
   - OD-10 legal check still applies.
3. **Retention:** §3.3. Raw samples are needed only until the grace snapshot. History for par and days-par needs **180 days** of daily totals (A2 uses the best 4-week median in 180 days), not raw samples. 13 weeks is the minimum for S-1/S-4 (E's reference to S-5 should be S-1/S-4).
4. **Holds:** yes, a separate arena table (R-14).

## 2. Rule invariants (against E's table names)

| ID | Invariant | Where | Enforced by | Test |
|---|---|---|---|---|
| INV-01 | `template_version`, `rule_version`, `scoring_version` never change after `SCHEDULED` | `challenges` | Service + trigger | R-VER-1 |
| INV-02 | After `target_locked_at`: `metric`, `declared_step_source`, `planned_active_days`, par fields, `qualifying_rules`, `timezone` are immutable | `participants`, `qualifying_rules` | Service + trigger | AC-SM-07, ADV-17 |
| INV-03 | One row per (challenge, user); no second row after `LEFT` (unless `state_reason = CHALLENGE_CANCELLED`, which is terminal anyway) | `participants` | Unique | AC-SM-05 |
| INV-04 | `counted_amount ≤ cap_day`; `counted_amount = 0` when `is_paused`; `qualifies = false` when `is_paused` | `daily_credits` | Engine + `CHECK` | PROP-04, ADV-08/18 |
| INV-05 | `0 ≤ completion ≤ 1` | `results` | `CHECK` | PROP-01, ADV-30 |
| INV-06 | At most one event per (challenge, `transition_key`) | `challenge_events` | Unique | AC-SM-03, CON-03 |
| INV-07 | Participant `ACTIVE` only while the challenge is `ACTIVE` (X-1); entering `PROVISIONAL` sets all `ACTIVE` to `FINISHED` in the same transaction (X-3) | `challenges`, `participants` | One transaction | X-1, X-3 |
| INV-08 | `FINAL` results, challenge events, XP rows, audit rows are insert-only | grants | DB privileges | PROP-08, R-FIN-4 |
| INV-09 | Minors' sharing flags are false | `participants` | `CHECK` | ADV-22 |
| INV-10 | No arena or progression table or response contains nutrient values; `arena_svc` has no grant on `fuel` | grants, schemas | Contract test (ADV-23 / XP-12) + schema test. **Limitation (2026-11-27, PHASE4_ENGINE M-7):** v1 has one app role `pn_app` with `fuel` grants, so the grant part is not enforced; a separate arena role is deferred | ADV-23 |
| INV-11 | A merge group contributes only its canonical record | `contributions.status = MERGED` | Engine | PROP-07, ADV-10 |
| INV-12 | Non-cancelled pause dates ≤ `floor(0.3 · window_days)`; at creation each date ≥ today (PTZ), today only if today's `counted_amount = 0` | `participant_pauses` | Service under participant lock | ADV-15/16 |
| INV-13 | Behaviour XP per (user, local_date) ≤ cap; nutrition ≤ 5 | `xp_daily` | Locked counter | ADV-25 |
| INV-14 | Comeback ≤ 1 per user per 90 days | `participants.comeback_declared_at` | Service, user advisory lock | ADV-03 |
| INV-15 | `metric = STEPS` ⇒ `declared_step_source` not null; only that source key counts | `participants` | `CHECK` + engine | R-MET-4 |
| INV-16 | After `frozen_at`, a participant-day changes only by an R-DISP-5 removal, which increments `provisional_revision` | `daily_credits`, `contributions` | Engine | ADV-29 |
| INV-17 | Recompute(same stored inputs, same `scoring_version`) is byte-identical and independent of arrival order | all derived | Pure function + `input_hash` | PROP-05/06 |
| INV-18 | Ranks are standard competition ranks on `score_rank_value`; fewer than 2 rankable ⇒ challenge `NO_RESULT` | `results` | Engine | PROP-10, R-PGR-7 |

**Lock order** for one event (X-5): challenge row → participant rows by id → per-user locks (`xp_daily`, `user_integrity_state`, the comeback check). E's per-`(user_id, local_date)` advisory locks must be taken **after** the challenge lock to avoid deadlocks with scheduler transitions.

### 2.1 Derived-value formulas the schema must support (SCORING_SPEC §4–6)

- **PGR:**
  - `cap_day = min(m·par/a, h·par, ceil_u)`.
  - Count units: `min(max(1, min(⌈m·par/a⌉, ⌈h·par⌉, par − 1)), ceil_u)` for par ≥ 2; par 1 ⇒ 1.
  - `T_eff = par · (window_days − pauses) / 7`.
  - `score = min(1, Σ counted / T_eff)`.
- **Consistency:**
  - `req_k = ⌊w · available_k / 7 + 0.5⌋`.
  - `score = Σ min(qualifying_k, req_k) / Σ req_k`.
  - `Σ req = 0` ⇒ `NOT_RANKABLE`.
- **Crew Goal:**
  - `G = Σ p · D_eff / 7`.
  - Member cap `c · p · D_eff / 7` (c = 1.5, 1.25 for minors).
  - `QUALIFYING_DAYS`: ≤ 6 per member-week.
  - `progress = min(1, Σ counted / G)`.

All constants come from `scoring_versions` (R-16).

### 2.2 Contribution status (R-11)

| Status | Meaning | Counts |
|---|---|---|
| `COUNTED` | Eligible, canonical, not held, not paused | Yes (up to the day cap) |
| `HELD` | Open hold (P-1..P-6, O-5) | No |
| `MERGED` | Non-canonical member of a merge group | No |
| `PAUSED_DAY` | Starts on a paused day | No |
| `OUT_OF_WINDOW` | Starts before the window or after its end | No |
| `WRONG_FAMILY` | Activity family doesn't match the metric (E-PGR-9) | No |
| `REMOVED_IN_DISPUTE` | Owner removed it in the dispute window | No |

### 2.3 Deterministic XP idempotency keys

`ACTIVE_DAY:{user}:{local_date}` · `NUTRITION_LOG_DAY:{user}:{local_date}` · `CHALLENGE_FINISHED:{participant}` · `PAR_MET:{participant}` · `CONSISTENCY_ON_TARGET:{participant}` · `CREW_GOAL_REACHED:{participant}` · `REVERSAL:{original_id}`.

A post-final correction (C-T14) that changes an outcome posts a `REVERSAL` or a new award. Neither is ever an update.

## 3. Track-side requirements (handover items, D-046 follow-up)

### 3.1 Activity families (O-1, metric eligibility)

| Family | Platform types (examples; E maps the full list) | Metrics it feeds |
|---|---|---|
| `WALK_RUN` | walking, running, hiking, treadmill | `DISTANCE_WALK_RUN`, `ACTIVE_MINUTES`, `SESSIONS` |
| `CYCLE` | outdoor/indoor cycling | `DISTANCE_CYCLE` (indoor only with distance), `ACTIVE_MINUTES`, `SESSIONS` |
| `SWIM` | pool, open water | `DISTANCE_SWIM`, `ACTIVE_MINUTES`, `SESSIONS` |
| `STRENGTH_MOBILITY` | strength, functional, Pilates, yoga, classes | `ACTIVE_MINUTES`, `SESSIONS` |
| `OTHER` | team sports, mixed, other | `ACTIVE_MINUTES`, `SESSIONS` |

Walking and running are one family on purpose: a watch may record "running" while the phone records "walking" for the same outing, and O-1 should still merge them. The type → family map is versioned with `rule_version`. Unknown types map to `OTHER`.

### 3.2 Time-union, completed specification (R-21)

For one `(user, source, source_device_key)` and one local day in zone `tz`:
1. Clip each sample to `[day_start_tz, day_end_tz)`. A sample that crosses midnight contributes to each day **pro rata by time**. This differs from activities, which go entirely to their start day (R-TIME-5), because steps are a daily aggregate.
2. A sample with zero duration has no rate. It is added as a point count at its start instant and de-duplicated only by `source_id`.
3. In each elementary segment between sample boundaries, take the maximum rate. `union = floor(Σ segment_length × max_rate)`.
4. `overlap_share = (raw_sum − union) / raw_sum` (0 when `raw_sum = 0`). If it is above 0.10 `[C3]`, mark `STEPS_OVERLAP_CORRECTED` (owner-only).
5. Deterministic: sort samples by `(started_at, source_id)`. The result depends only on the set of samples.

### 3.3 Retention needed by the engine

| Data | Engine needs it until | Basis |
|---|---|---|
| `step_samples` (raw) | The grace snapshot of every challenge whose window contains that date, plus 3 days of late-sync tolerance when none does. The worst case is about 44 days (D = 42, grace 48 h). **60 days** is proposed as a round margin | R-GRACE-4: after the snapshot, amounts are copied into arena |
| Daily totals per unit (`daily_steps`; daily activity minutes, sessions and km) | **180 days** | PAR A2 (best 4-week median in 180 days); floor (90 days); S-1/S-4 (13 weeks) |
| `activities` + `activity_versions` | 180 days for par history; longer if the personal log keeps them (E/privacy decide) | Same |

Limitation (accepted): par and days-par history weeks use daily totals in the user's profile time zone, not the future challenge's PTZ. A participant who travelled may see a slightly different weekly split. Their par is still a median of 4 weeks, so the effect is small. This is not simulated.

### 3.4 Sample-volume sizing (assumptions, **not measured**)

No real-device step data exists yet (HEALTH_PLATFORM_INTEGRATION §6.2). The samples/day values below are **assumptions** to be replaced by the real-iPhone run. The table is arithmetic only, at about 200 bytes per row including two indexes (assumed).

| Samples per source per day | Sources | Retention | Rows per user | Storage per 1,000 users | Per 10,000 users |
|---|---|---|---|---|---|
| 50 | 1 | 60 d | 3,000 | 0.6 GB | 6 GB |
| 200 | 2 | 60 d | 24,000 | 4.8 GB | 48 GB |
| 500 | 2 | 60 d | 60,000 | 12 GB | 120 GB |
| 200 | 2 | 14 d | 5,600 | 1.1 GB | 11 GB |

Upload size at 150 bytes of JSON per sample: about 15–150 KB per user per day across the three scenarios.

Consequences:
- At the high end, raw retention dominates database cost. That is why the engine asks only for snapshot-bounded retention (§3.3) and copies amounts into arena.
- If measured volume is high, E can compact samples older than the snapshot into per-source 15-minute union buckets without changing any challenge result.

**First measurement (real iPhone 15, 2026-11; HEALTH_PLATFORM_INTEGRATION §6.2).** This is **one phone-only user, data on 31 days, not a population estimate**:
- 1 step source.
- Median 37 and max 53 samples per day.
- 0 same-source overlapping pairs, so overlap share 0.0.
- Platform total equal to the raw sum.

At 60-day retention and about 200 B per row, that is 2,220 rows per user (median), about 0.44 MB, or about 0.4 GB per 1,000 users. At the max it is 3,180 rows, about 0.64 MB. This is below the lowest assumed scenario above (50/day).

Not measured yet: Apple Watch, third-party apps, multi-source users, revision frequency. A watch user plausibly has a second source with its own samples, so the 2-source rows above remain the planning case until a watch run exists.

Still to measure (the earlier request, partly answered) (asked of E):
- samples per day per source, for phone only and for phone + watch;
- the number of distinct `sourceId`s;
- how often samples are revised or deleted;
- the share of same-source overlap.

## 4. Sign-off conditions

C signs off on `DATABASE_SCHEMA.md` §4 (track parts used by arena), §6 and §7 when:
1. R-01…R-06 are applied, or E proposes an alternative that C accepts;
2. R-07…R-22 are applied or explicitly deferred with a reason;
3. ~~CD-036 decided~~ Done: D-048 (CD-036, CD-037, CD-038 approved).

D-046's Health Connect condition (Q3) carries over to R-04's fallback and doesn't block sign-off.
