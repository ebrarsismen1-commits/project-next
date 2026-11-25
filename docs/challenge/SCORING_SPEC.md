# Scoring Specification (C2)

| Field | Value |
|---|---|
| Document | `docs/challenge/SCORING_SPEC.md` |
| Scoring version | `scoring-1.0.0-draft` (pinned per challenge, R-VER-1) |
| Rules version | `rules-1.1.0` (approved, D-033) |
| Status | **Approved parts:** CD-028 with condition (D-038), CD-032 h = 0.75 (D-042), CD-029 (D-039), CD-031 (D-040); CD-030 kept, provisional; E3 arms 100 / 110 % (D-041). Awaiting C2 sign-off. |
| Date | 2026-11-25 |
| Evidence | `SCORING_SIMULATIONS.md`. **All evidence is synthetic model output**; no user data exists yet. |

---

## 1. Fairness: what we claim and what we don't

- **Competitive fairness (target property).** If participants show the same distribution of effort *relative to their own baseline*, each has about the same chance of winning, whatever their sport. It is measured as the *fairness spread* of win rates across personas (SCORING_SIMULATIONS §1).
- **Physiological equivalence (not claimed).** We never claim that hitting a walking par equals hitting a running par in physiological effort, health benefit or difficulty.
- **Validation status.** Fairness has only been shown under the simulation's assumptions. Perceived fairness is untested until E3. **Public copy must not call the scoring "fair" without qualification** (Brand: "designed to be fair").

## 2. Approaches compared (summary of SCORING_SIMULATIONS)

"Spread" is the gap between the highest and lowest persona win rates; smaller is fairer. Ideal win rate in a crew of 4 is 0.25.

| Approach | Spread D14 | Tie rate | Sandbag win (control 0.253) | Effort 1.5 vs 1.1 win | Verdict |
|---|---|---|---|---|---|
| Raw volume (M0) | 0.990 | 0.001 | — | — | Rejected (P1) |
| % of par, uncapped (M1u) | 0.202 | 0.013 | 0.546 | 0.687 vs 0.303 | Rejected (P2; manipulable) |
| **Par completion, cap 100 % (M1)** | **0.095** (0.045 at m = 2.0) | 0.779 | 0.369 | 0.422 vs 0.311 | **Adopted** |
| Par completion, cap 120 % (M1b) | 0.176 | 0.263 | 0.507 | 0.595 vs 0.308 | E3 arm only; see §9 |
| Consistency, user-chosen days (M2) | 0.419 | 0.694 | 0.267 | 0.432 vs 0.288 | Rejected → days-par |
| **Consistency, days-par (M2p)** | 0.116 (**0.047** at threshold 0.8) | 0.930 (0.874) | 0.299 (0.347 at thr 0.8, no days floor) | 0.336 vs 0.284 | **Adopted with a floor (CD-029/030)** |
| Hybrid bounded (M3 / M3p) | 0.276 / 0.111 | 0.577 / 0.746 | 0.305 / 0.358 | 0.481 / 0.428 | Not adopted: no fairness gain over M1; harder to explain |
| M1 + tiebreak (M4 / M4p) | 0.241 / 0.105 | 0.578 / 0.746 | 0.318 / 0.361 | 0.483 / 0.428 | Not adopted: M4p lowers ties by only ~3 points; M4 adds bias |

## 3. Notation

| Symbol | Meaning |
|---|---|
| `D_i` | Participant window length in days (late join gives < D) |
| `P_i` | Set of paused days (R-PAUSE) |
| `x_{i,d}` | Amount attributed to day `d` in the participant's unit, after de-duplication (C3) |
| `par_i` | Weekly par (PAR_BASELINE_PROPOSAL §3, D-035), locked at window start |
| `a_i` | Planned active days per week, 2–7 (CD-027) |
| `m` | Daily cap multiplier: **2.0** (D-038) |
| `h` | Max share of weekly par per day: **0.75** (D-042, amending D-038's 0.5) |
| `ceil_u` | Absolute per-day ceiling for unit `u` (§7) |

## 4. Par Challenge (internal `PERSONAL_GOAL_RACE`)

```
cap_day_i = min( m · par_i / a_i , h · par_i , ceil_u )                          continuous units (D-038)
cap_day_i = min( max(1, min(⌈m · par_i / a_i⌉, ⌈h · par_i⌉, par_i − 1)) , ceil_u )   SESSIONS, par ≥ 2 (CD-026, D-038, CD-033); par 1 ⇒ 1
T_i       = par_i · (D_i − |P_i|) / 7
counted_i = Σ_{d ∉ P_i} min(x_{i,d}, cap_day_i)
score_i   = min(1, counted_i / T_i)                              (D-034)
rank      = standard competition ranking on round_half_up(score_i, 4); ties shared; no tiebreak (D-033, OD-04)
rankable  = counted_i > 0;  fewer than 2 rankable ⇒ NO_RESULT (R-PGR-7)
```

Properties seen in simulation (synthetic):
- Volume above `T_i` never changes score or rank.
- Sandbagging gain is bounded by the cap, but a residual +0.12 win rate remains, so C3 detection is still needed.
- Pausing restores close-to-control odds (0.220 vs 0.253).

## 5. Consistency Challenge (internal `CONSISTENCY`) — proposed change CD-029/030

C1 lets the participant choose the qualifying threshold and the weekly days `w_i`. Simulation F6 shows this structurally favours daily step totals (spread 0.419). **Proposed:** derive both from history, like par.

```
thr_i   = 1 session                                         SESSIONS
thr_i   = 0.8 · par_i / a_i   (rounded to unit)              continuous units
q_k     = |{ d in history week k : x_d ≥ thr_i }|             k = last 4 complete weeks
w_raw   = ⌊ median(q_1..q_4) ⌋
w_floor = ⌊ 0.8 · median(q over the last 13 weeks) ⌋          CD-030 (not simulated)
w_i     = clamp( max(w_raw, w_floor), 1, 6 );  vs previous w: at most 1 day down unless comeback
req_k   = ⌊ w_i · available_k / 7 + 0.5 ⌋                    R-CON-3
score_i = Σ_k min(qualifying_k, req_k) / Σ_k req_k           R-CON-5
```

- The participant still chooses the unit. Starter and comeback rules apply as for par; starter `w` = 2 `[C2]`.
- Ties are shared, and very high tie rates are expected (0.87–0.93 in simulation). The Consistency Challenge is therefore a **"did you keep your rhythm?"** mode rather than a separator, and Brand copy should frame it that way.
- This supersedes the user-chosen `w_i` and threshold in CHALLENGE_RULES §8.2 once approved.

## 6. Crew Goal (internal `CREW_GOAL`)

Unchanged from CHALLENGE_RULES §9:
- `G = Σ p · D_i_eff / 7`.
- Per-member cap `c · p · D_i_eff / 7`, with `c = 1.5` (1.25 for 16–17-year-olds, R-MIN-3).
- Progress `min(1, Σ counted / G)`; no individual ranking.

**Not simulated.** Its risks (carrying, freeloading) are not rank-fairness risks. Calibrating `c` and the `p` bounds waits for E3/beta data.

## 7. Constants

| Constant | Value | Status |
|---|---|---|
| Completion cap | 1.00 | Approved (D-034) |
| `m` daily multiplier | **2.0** | Approved (D-038) |
| `h` max share of weekly par per day | **0.75** | Approved (D-042 / CD-032). Synthetic: spread 0.038 vs 0.126 at h = 0.5 (§13) |
| Absolute ceilings per day | steps 35,000 · sessions 4 · walk/run 30 km · cycle 120 km · swim 6 km · minutes 180 | Placeholders. Did not bind in simulation; not health limits. |
| Par window / floor / band | 28 days · 0.8 × 90-day median · −15 %/+25 % | Placeholder. Floor 0.9 reduced sandbag win only slightly (0.344 vs 0.364). |
| Days-par threshold share | 0.8 | Approved (D-039) |
| Days-par floor | 0.8 × 13-week median | Provisional (D-039). Simulated: barely effective (sandbag win 0.337 vs 0.347 without) |
| Pause limit | ⌊0.3 · D⌋ | Placeholder |
| Ranking precision | 4 decimals of the fraction | Approved |

## 8. Worked examples (script output)

**Par Challenge, one week** (from PAR_BASELINE_PROPOSAL §5): Ana 112 % → 100 %, Mert 110 % → 100 %, Deniz 100 %, Selin 80 %. Ana, Mert and Deniz share 1st; Selin is 4th.

Daily caps: earlier m = 1.5, m = 2.0 alone, and the approved rule (m = 2.0, at most 0.75 × par per day, D-042):

| Person | Par / week | `a` | m = 1.5 | m = 2.0 | **Approved (D-038 / D-042)** |
|---|---|---|---|---|---|
| Ana | 39,300 steps | 5 | 11,700 | 15,700 | **15,700 steps** |
| Deniz | 3 sessions | 3 | 2 | 2 | **2 sessions** |
| Mert | 23.0 km | 4 | 8.6 | 11.5 | **11.5 km** |
| Selin | 150 min | 3 | 75 | 100 | **100 min** |

**Consistency with days-par (CD-029).** Selin uses minutes, par 150, a = 3, so the threshold is 0.8 × 150 / 3 = 40 min. Her history has 2, 3, 2, 3 qualifying days per week; the median is 2.5, floored to `w = 2`. In the challenge, week 1 has 3 qualifying days (2 credited) and week 2 has 2 (2 credited) → **100 %**.

**Crew Goal.** 4 members, p = 3 days, D = 14 → G = 24 (AC-CREW-01).

## 9. E3 arms — decided (D-041: 100 % vs 110 %; 120 % dropped)

The simulation (F3) shows that the 120 % cap disadvantages session-count sports (strength 0.156, Pilates 0.180 vs weekend 0.332) and roughly doubles sandbagging gain. With only 2–3 groups per arm, running it with real people would partly measure a scoring bias we already know about.

**Recommendation to governance (D-034 is theirs):** drop the 120 % arm from E3 cycle 1 and put every group on the 100 % cap, which doubles the sample for H1/H2. If an above-par arm is still wanted, use **110 %** (synthetic spread 0.128, ties 0.463) and record each member's unit type so the session-sport effect can be checked.

## 10. XP, leaderboard and achievements

These are three separate systems. None of them feeds the others' competitive logic (R-XP-2).

### 10.1 XP ledger

- **Append-only** table: `xp_transaction(id, user_id, source_type, source_id, amount, scoring_version, idempotency_key UNIQUE, created_at, reverses_id NULL)`.
- Corrections (deleted activity, fraud) are **reversal entries** that reference the original, never edits. A reversal is not a penalty: a user's XP never falls below what their valid activity earned.

| Source | XP `[C2]` | Limit | Notes |
|---|---|---|---|
| Active day (≥ 1 valid activity of ≥ 10 min, or a steps day ≥ 2,000) | 10 | 1/day | Not per minute or km (P2) |
| Challenge finished (`FINISHED`, any outcome) | 30 | per challenge | Rewards participation, not placement |
| Par met (100 %) / Consistency on target | 30 | per challenge | All co-winners get it |
| Crew Goal reached | 30 | per member with ≥ 1 counted day | |
| Nutrition logging day (D-017) | 5 | 1/day | **Personal only**: never shown in challenge views (R-XP-6), off for 16–17 (R-MIN-4), no streak multiplier |
| **Daily cap, behaviour XP** | **50** | per day | R-XP-5 as amended by D-048 (CD-036): applies to per-day sources only (active day, nutrition). Challenge XP is outside the daily cap, bounded at ≤ 60 per challenge and by 3 concurrent challenges, so a user is never shown "+30" and denied it |
| Rank / first place | **0** | | No XP for placement, so XP never rewards beating others |
| Paused / stepped-back days | 0, and no deduction | | Non-punitive |

Levels are cosmetic thresholds on cumulative XP and unlock nothing competitive.

### 10.2 Leaderboard

- One per challenge, computed only from that challenge's `score_i` (§4/§5) under the pinned `scoring_version`.
- Shows: rank (shared ties), score %, par and unit, pause count, and markers (starter / comeback / late join / disputed). Never shows XP, levels or nutrition.
- Recomputed on every contribution change until the grace snapshot; frozen at `FINAL` (R-FIN-4).
- No global or public leaderboard (R-VIS-1).

### 10.3 Achievements

| Allowed examples | Prohibited (R-XP-4, R-SAFE-1) |
|---|---|
| "On par": finished a Par Challenge at 100 % | Anything for volume beyond par |
| "Steady": finished a Consistency Challenge on target | Unbroken daily streaks without rest |
| "Crew effort": Crew Goal reached | Weight, body, calorie or deficit badges |
| "Came back": completed a challenge on a comeback par | Badges for placement over named others |
| "First challenge" | Nutrition badges visible to others |

## 11. Calibration strategy

1. **Now (synthetic):** constants chosen on simulated fairness spread, tie rate and adversarial gain (this document).
2. **E3 (real, small sample):** measure perceived fairness by unit type and par source, dispute themes, and the share of members at the cap. Then re-run the simulation with persona parameters refitted to E3's weekly totals.
3. **Private beta:** weekly telemetry guardrails, broken down by unit type:
   - Win rate by unit type. Alert if the spread exceeds 0.15 over ≥ 200 finished challenges.
   - Share of participants at 100 % (tie rate).
   - Starter-par overperformance (A3).
   - Pre-join dip signals (A1/A2).
   - Share of days that hit the cap (concentration).
4. **Change control:** every constant change is a new `scoring_version` (MINOR if it cannot change existing outcomes, otherwise MAJOR). Running challenges keep their version (R-VER-1). Each change cites the data that triggered it.

## 12. Known limitations

1. All evidence is synthetic, and persona behaviour is assumed (SCORING_SIMULATIONS §7).
2. Ties are frequent by design: 78 % of crews in the Par Challenge, ~90 % in Consistency. The board separates "on par / not yet" more than it ranks.
3. A residual sandbagging gain (+0.12 win rate) remains under the 100 % cap and depends on C3 detection.
4. Extra effort "for safety" still raises the chance of hitting par (F10), so the incentive to over-train is not fully removed.
5. m = 2.0 lets a full week's par count on one day for `a = 2` users.
6. The days-par floor (CD-030) and Crew Goal were not simulated.
7. The starter-par table understates active newcomers (F12) and needs calibrating with real distributions.

## 13. Post-approval simulation (D-038 / D-039) and new proposal CD-032

Synthetic model output (SCORING_SIMULATIONS §8):

| Configuration | Par Challenge spread | Weekend (a = 2) win | Ties |
|---|---|---|---|
| m = 2.0, no per-day share limit | 0.040 | — | 0.813 |
| m = 2.0, h = 0.5 (D-038 as first approved) | 0.126 | 0.169 | 0.741 |
| **m = 2.0, h = 0.75 (approved, D-042)** | **0.038** | **0.244** | 0.813 |

- The 50 % limit reintroduces the weekend-warrior problem that CD-014 fixed: with 2 planned days, both sessions must reach half of par every week, and one short session can't be made up.
- D-038's intent ("at least 2 active days are always needed") is met by **any** `h < 1`. At `h = 0.75`, a single day still counts at most ¾ of a week's par, and the fairness loss disappears in simulation.
- **CD-032:** `h = 0.75`, **approved (D-042)**. In the examples above the 0.75 limit never binds at the chosen `a`; it binds only for `a = 2` (e.g. Ana at a = 2: 29,400 steps/day).
- The days-par floor (CD-030) is close to ineffective (F17). Most Consistency sandbagging works through the par-derived threshold, so C3 detection is the remedy for both modes.
