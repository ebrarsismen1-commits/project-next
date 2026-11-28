# Challenge Engine — Decision Log

| Field | Value |
|---|---|
| Document | `docs/challenge/DECISION_LOG.md` |
| Maintainer | Challenge Engine session (C) |
| Status | CD-001…CD-027 **Approved** with C1 (D-033). Numeric values stay `[C2]`/`[C3]` placeholders until calibrated. New entries start as Proposed. |
| Prefix | `CD-` (challenge decisions), so IDs don't collide with product `D-` entries |

Rules: append-only. A change to an approved entry creates a new entry that supersedes it. Product-level decisions are proposed to the governance session, which maintains `docs/product/DECISION_LOG.md` (D-016).

## Version history

| Version | Date | Change |
|---|---|---|
| `rules-1.0.0-draft` | 2026-11-24 | Initial C1 specification: `CHALLENGE_RULES.md`, `STATE_MACHINE.md`, `COMPETITIVE_ANALYSIS.md` |
| `rules-1.0.1-draft` | 2026-11-24 | Aligned with D-017, D-018 and D-019: R-XP-6 added, OD-05 closed, §0.1 updated |
| `rules-1.1.0-draft` | 2026-11-24 | D-027 16+ with §5.5 defaults for 16–17; D-025 region notes; OD-06 and OD-07 closed |
| `rules-1.1.0` | 2026-11-24 | **Approved** (D-033). OD-15 → D-034 (100 % cap), OD-16 → D-035 (system-derived par; R-JOIN-1/2 rewritten) |
| `scoring-1.0.0-draft` | 2026-11-25 | C2: SCORING_SPEC + SCORING_SIMULATIONS (synthetic); CD-028…CD-031 proposed |

## Decisions

| ID | Decision | Rationale | Alternatives rejected | Status | Ref |
|---|---|---|---|---|---|
| CD-001 | Three v1 modes only: Par Challenge, Consistency, Crew Goal | Founder-approved modes in the C brief | More modes now | Proposed (scope approved by D-018; validation pending) | §7–9 |
| CD-002 | Rank goal completion / consistency, never cross-sport performance | Core product principle (P1) | Effort-normalised scores (METs, calories) | Proposed | P1 |
| CD-003 | No nutrition metric in any v1 challenge | D-011; eating-disorder risk; stricter than the OQ-001 recommendation | Private logging streaks in v1 | Proposed (consistent with D-017) | §3.1 |
| CD-004 | No money, stakes or prizes | RK-009, Apple 5.3, likely gambling restrictions in TR | StepBet-style pots | Proposed | P9 |
| CD-005 | Evaluate each participant in their own locked time zone; every on-time participant gets exactly D local days | Equal-length windows; deterministic attribution | Single challenge time zone (unequal local days) | Proposed | R-TIME-2/3 |
| CD-006 | No same-day start; start ≥ tomorrow | Prevents starting after a known big session | Immediate start | Proposed | §5.1 |
| CD-007 | Late joiner window starts the day after setup | Prevents joining after the activity and setting a target already met | Count the join day | Proposed | R-LATE-2 |
| CD-008 | Metric and target are visible to all participants | Transparency is the main social anti-sandbagging tool in v1 | Hidden targets | Proposed | R-MET-3 |
| CD-009 | Ties are shared (standard competition ranking 1,1,3); no time-to-finish tiebreak | Time tiebreaks reward cramming | First-to-100 % wins | Proposed (OD-04 open) | R-PGR-5/6 |
| CD-010 | Template-only challenge creation in v1 | Every live configuration is validated in advance | Free-form custom challenges | Proposed | R-TPL-2 |
| CD-011 | Minimum challenge age 18+ in v1 | Minors + competition + nutrition app = elevated risk | 13+/16+ | **Superseded by CD-023** (D-027) | §5.2 |
| CD-012 | `ACTIVE_MINUTES` = workout session durations only, not device exercise minutes | Avoids double counting | Device exercise-minute aggregates | Proposed | §4.1 |
| CD-013 | Activities crossing midnight count entirely on their start day | Simple, deterministic | Pro-rata split | Proposed | R-TIME-5 |
| CD-014 | PGR daily counting cap scales with declared planned active days per week | Counterexample: a fixed `T/D` cap made 2×75 min/week toward 150 min impossible to complete | Cap on `T/D` only; no cap | Proposed (constants in C2) | R-PGR-1 |
| CD-015 | Weekly consistency target capped at 6 days | Rest built in | 7 days allowed | Proposed | R-CON, §8.2 |
| CD-016 | When a member leaves Crew Goal, counted contributions remain and the target shrinks by their remaining share | Leaving never hurts those who stay; past effort counts | Remove contributions; keep target | Proposed | R-CREW-2 |
| CD-017 | Crew Goal individual contributions private by default | Inclusion of beginners; D-008 | Public shares | Proposed (OD-09 open) | §9.5 |
| CD-018 | No target edits after lock; only pauses and health withdrawal | Mid-challenge edits are the easiest manipulation vector (RK-011) | Allow lowering for injury | Proposed | R-LOCK-2 |
| CD-019 | No retroactive pauses; today only if nothing counted yet | Prevents erasing weak days | Pause any past day | Proposed | R-PAUSE-1 |
| CD-020 | One activity counts in every eligible concurrent challenge | Simplicity; no penalty for joining several | Activity "spent" in one challenge | Proposed | R-ACT-2 |
| CD-021 | Nutrition XP never shown in challenge views or leaderboards and never affects challenge results (R-XP-6) | Implements D-017 | Show nutrition badges on Crew boards | Proposed | R-XP-6 |
| CD-022 | `DEVICE:*` source rules active in v1; device data not fraud-proof | Implements D-019 | Manual-only v1 | Proposed | §0.1, R-ACT-1 |
| CD-023 | Minimum age 16+ (D-027); 16–17 get stricter defaults R-MIN-1..8: invite-only, sharing locked off, lower counted bounds, no nutrition XP, protected disputes, quieter notifications, age band only | RK-022 mitigation | Same rules for all 16+ users | Proposed | §5.5 |
| CD-024 | Par proposal: weekly unit per activity family; median of 4 weeks; 90-day floor 0.8; change band −15 %/+25 % (count units: max 1 down); starter par table; comeback par; neutral anomaly handling | RK-011; Brand placeholders | User-typed targets only; daily par | Proposed (C2 placeholders; OD-15, OD-16) | PAR_BASELINE_PROPOSAL.md |
| CD-025 | E3 scores par-based PGR with A/B cap variants (100 % vs 120 %), adults only | RK-019; tests H1–H3 and OD-15 | Keep minutes × RPE | Proposed (Growth adoption pending) | E3_SCORING_INPUT.md |
| CD-026 | Count-unit daily cap = max(1, ceil(1.5 × par / a)) whole sessions; user-facing caps rounded down and shown at join | Counterexample: continuous cap gave 0.9 sessions/day | Fractional session counting | Proposed `[C2]`. **Multiplier 1.5 superseded** by CD-028 (m = 2.0, D-038), CD-032 (≤ 0.75 × par, D-042) and CD-033 (≤ par − 1); the `max(1, ceil(…))` whole-session principle stands | R-PGR-1 |
| CD-027 | Planned active days `a_i` limited to 2–7 (no a=1) | a=1 lets a whole week's par count on one day (P2). The score ceiling is identical for all a; a only sets concentration. a=2 keeps the weekend-warrior case (CD-014) working | Floor a ≥ 3+ (breaks CD-014); no floor | Proposed `[C2]` (absolute ceilings to be calibrated in C2) | V-PGR-4 |
| CD-028 | Daily cap multiplier m = 2.0 (was 1.5) | Synthetic: Par Challenge spread 0.083 → 0.045, returner win 0.189 → 0.228, no adversarial regression (SCORING_SIMULATIONS F7) | m = 1.25 / 1.5; weekly cap M1w (no gain, F8) | **Approved with condition (D-038):** cap ≤ 0.5 × weekly par | SCORING_SPEC §4, §7 |
| CD-029 | Consistency Challenge: weekly days `w_i` and threshold are system-derived ("days-par", threshold 0.8 × par / a) instead of user-chosen; supersedes §8.2 inputs | Synthetic: spread 0.419 (user-chosen) → 0.047 (F6); consistent with D-035 | Keep user choice; hybrid models (no gain) | **Approved (D-039)** | SCORING_SPEC §5 |
| CD-030 | Days-par floor: w ≥ ⌊0.8 × 13-week median⌋; at most 1 day down per challenge unless comeback | Synthetic: days-par from a dipped history gives win 0.347 vs 0.253 (F14) | No floor | **Provisional (D-039).** Simulated: barely effective (0.337 vs 0.347) | SCORING_SPEC §5 |
| CD-031 | XP ledger: append-only with reversal entries; per-day XP, not per volume; 0 XP for placement; daily cap 50; nutrition XP 5/day personal only | R-XP-1..6, D-017 | Volume-based XP; rank XP | **Approved (D-040)** | SCORING_SPEC §10 |
| CD-032 | Daily cap share limit h = 0.75 of weekly par instead of 0.5 (amends D-038) | Synthetic: h = 0.5 → spread 0.126 (weekend win 0.169); h = 0.75 → 0.038 (0.244); any h < 1 already forces ≥ 2 active days | h = 0.5 (D-038); no limit | **Approved (D-042)** | SCORING_SPEC §13 |
| CD-033 | Session daily cap also ≤ par − 1 for par ≥ 2 | Counterexample: h = 0.75, par 2 → ceil(1.5) = 2 = whole week on one day (breaks D-038 intent) | ceil(h × par) only | Proposed (implements D-038/D-042 intent) | R-PGR-1, SCORING_SPEC §4 |
| CD-034 | Sandbagging policy S-1..S-6: D1 dip detector (ratio < 0.7) restores par to the 13-week median unless comeback; comeback once/90 days with visible marker; no placement rewards; Consistency recompute on flag (to simulate) | Synthetic: Par sandbag win 0.365 → 0.328; false comeback 0.384 not fixable by par levels | Comeback floor 0.6 (no effect); unranked comeback | Proposed | ANTI_CHEAT.md §5 |
| CD-035 | C3 parts 2–8: trust levels (no VERIFIED in v1), overlap precedence O-1..O-6, same-source step time-union, plausibility holds P-1..P-7, late-sync marker, rate limits, appeal + audit without health values, threat model T1–T15 | RK-013/014, D-019; Engineering simulator finding (HealthKit ratio 1.0) | Trust platform totals; max/sum across duplicates | **Final for server and iOS (D-046, 2026-11-26)**: Q1 server-set immutable `first_seen_at` (O-3d tiebreak required); Q2 time-union server-side on raw samples. **Q3 conditional** until the first Health Connect run: HC `origin_app` expected but unverified, so trust rules work without it | ANTI_CHEAT.md |
| CD-036 | XP daily cap (50) applies to daily behaviour sources only (`ACTIVE_DAY`, `NUTRITION_LOG_DAY`); per-challenge XP bounded per challenge (≤ 60) and by 3 concurrent challenges | Counterexample: behaviour sources max 15/day, so the cap binds only on challenge XP (10 + 30 + 30 = 70 → 50); user sees "+30" and doesn't get it; XP depends on scheduler timing | Cap all sources (current reading of R-XP-5) | **Approved (D-048)**; supersedes the cap scope in CD-031 | DATA_MODEL.md R-19 |
| CD-037 | Declared step source (R-MET-4) and the step time-union use a device-level `source_device_key` (HealthKit source, Health Connect data origin + device), not `DEVICE:<platform>` | `DEVICE:healthkit` covers phone and watch, so the declared source can't be expressed and the "same-source" union would merge phone and watch | Platform-level source | **Approved (D-048)**; Health Connect part conditional (D-046 Q3) | DATA_MODEL.md R-04 |
| CD-038 | Steps that cross local midnight split pro rata by time; activities still go entirely to their start day (R-TIME-5). Step overlap measure = (raw − union) / raw | Steps are a daily aggregate; share-of-samples measure flags tiny overlaps | Attribute to start day | **Approved (D-048)** | DATA_MODEL.md §3.2 |
| CD-039 | Step `overlap_share` is computed from the **unrounded** time-union; only the stored daily step total is floored | Counterexample (PHASE3_TEST_REVIEW TU-7): a 3-step sample split at midnight gives raw 1.5 → floored union 1 → share 0.33 > 0.10, so a day with no overlap is falsely marked `STEPS_OVERLAP_CORRECTED` | Floored union in the share (CD-038 text) | **Approved (D-058)**; amends CD-038 step 4 | PHASE3_TEST_REVIEW.md §1.1 |
| CD-040 | R-ACT-3 backdate window stays **48 hours rolling** from entry time (approved C3 value, ANTI_CHEAT Part 5). The parameter Brand needs is `backdate_hours = 48`; copy should say "the last 48 hours", not "the last 2 days" | "2 days" reads as calendar days: at 07:00 a user would expect the day before yesterday to be allowed, but only the time after 07:00 two days ago is. Matches the 48 h grace, so the last challenge day can still be logged during grace | (a) `{days}` = 2 with the rolling rule (misleading); (b) change the rule to calendar days in PTZ, e.g. "today and yesterday" (simpler copy, but up to 48 h less at day start and a rule change for a copy reason) | Proposed — copy key change is Brand's (`logBackdateHint`) | R-ACT-3 |
| CD-041 | Process for the S-431 minimum daily energy reference (RK-026): C and E do **not** pick the number. A qualified health-safety reviewer sets it from cited sources; E enforces it as a versioned server constant; the feature ships off until then | No one in C/E is qualified to set a nutrition safety floor; governance requires a cited health source | Choose a common figure from memory (rejected: uncited) | Proposed | RK-026, D-043, S-431 |
| CD-042 | Overlap groups form around the canonical record (star), not transitively: a record merges only if it overlaps a canonical record by O-1 | Counterexample (OV-10): A–B and B–C overlap, A–C don't; transitive grouping merges all three and counts 40 of 80 min, losing a separate workout C | Transitive closure (OV-10 as first written) | **Approved (D-060)** | PHASE3_TEST_REVIEW.md §5 RV-3 |
| CD-043 | Personal Home `steps_par_week`: PAR §3 base + floor + rounding + bounds, rolling blocks ending yesterday, highest device key per day, no band/D1/comeback, `null` without enough data, no starter on Home | Home needs a read-only personal value; challenge-only parts need a join event | Show the last challenge's par; show starter par | **Approved (D-062)** | PAR_BASELINE_PROPOSAL.md §3.3 |

| CD-044 | C4 engine interpretations (PHASE4_ENGINE §3). **I-1:** minors' Crew Goal pledge = min(p, 5) per member. **I-2:** Crew Goal XP only for `FINISHED` members (reached also needs ≥ 1 counted day); leavers' contributions still count. **I-3:** Consistency rankable needs Σ required > 0 and some activity. **A-1:** D1 and the long floor need ≥ 8 weekly blocks. **A-2:** history weeks = rolling 7-day blocks ending the day before join. **A-3:** calibrated = ≥ 14 days since first data and ≥ 4 active days in the last 14. **A-4:** P-5 rate = steps in the busiest 30-min window. **A-5:** pauses only from `ACTIVE`/`PAUSED` | The rules did not fix these points; each choice keeps participation open (I-1), follows R-LEAVE-2 (I-2) or R-PGR-7 (I-3), or reuses an existing definition (A-1…A-3) | I-1: reject p = 6 when any member is a minor | **Approved (D-068)** | PHASE4_ENGINE.md §3 |
| CD-045 | G-5: calibration gate for par and days-par becomes ≥ 14 days of data **and ≥ 4 active days in the last 28** (was 4 in 14, A-3), in a new MAJOR scoring row `sv-2.0.0` (R-VER-2: outcomes change for identical inputs; pinned challenges keep `sv-1.1.0`); re-pin the TEST_MATRIX §4 sandbag anchor to 0.332 ± 0.02 (S-1 effect) | On the production engine, 3 of 4 anchors were outside tolerance. A-3 gives starter par to 2–3-day-a-week users who have long histories (Par spread 0.078, Consistency 0.075). With 4-in-28: 0.053 / 0.041, inside tolerance (synthetic, PHASE5_AUDIT §7) | Keep A-3 and re-pin all anchors; 2 active days in 14 | Proposed (2026-11-28) — governance (D-030) | PHASE5_AUDIT §7 |

## Open decisions (Founder, via governance)

OD-01 … OD-14 are listed in `CHALLENGE_RULES.md` §14.
