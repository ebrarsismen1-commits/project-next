# Par / Baseline Parameter Proposal

| Field | Value |
|---|---|
| Document | `docs/challenge/PAR_BASELINE_PROPOSAL.md` |
| Phase | 1. Input to Brand copy and to E3. **Not** the C2 calibration. |
| Status | **Proposed.** Every number is a **C2 placeholder** until C2 calibration. Adopted in principle by D-035 (system-derived par). |
| Date | 2026-11-24 |
| Consumers | Brand `docs/design/brand/PAR_EXPLAINER_COPY.md` §6 placeholders; Growth E3; RK-011 |
| Related | `CHALLENGE_RULES.md` §7 (PGR), R-LOCK-2, R-PGR-1, §15.1 |

> **What "par" is in rules terms.** Par is a participant's weekly baseline in one unit, computed by the system from their own history. In a Par Challenge, `T_i = par_week × D_i / 7`. Par is **not** typed in by the user. This differs from C1 R-JOIN-2; see §8, OD-16.

---

## 1. Parameters (answers to Brand §6)

| Placeholder | Proposed value `[C2]` | Reason |
|---|---|---|
| `{history_window}` | **28 days** (4 full weeks) | Covers weekly routines (weekday/weekend) and stays close to current fitness. |
| `{calibration_days}` | **14 days**, with at least **4 days of recorded activity** in them | Two full weeks. With fewer than 4 active days, the median is mostly zeros. |
| Long-history window for the floor | **90 days** (when available) | Detects a deliberate pre-race dip (§4). |
| Par lock | At the participant's window start; **immutable during the race** | R-LOCK-1/2. |
| Par update | Recomputed only **between** races, at the next join | Matches Brand copy "applies to your next race". |
| Starter par | **Yes**, for users without a calibrated par (§3.1) | New users can join immediately (inclusion). |
| Anomaly handling | Neutral, rule-based floors and holds; never accusatory (§4) | RK-011; Brand §4 "words to avoid". |

## 2. Unit per activity family

Each participant uses one unit per race (R-MET-1). The default comes from their dominant activity in the history window, and they may switch to another allowed unit **before** lock.

| Activity family | Default par unit | Allowed alternatives | Note |
|---|---|---|---|
| Walking | steps / week | km / week, active minutes / week | Steps come from a device (D-019) or manual daily totals. |
| Running | km / week | active minutes / week | |
| Cycling | km / week | active minutes / week | Indoor rides without distance → minutes. |
| Swimming | km / week | active minutes / week | |
| Strength, Pilates, yoga, classes | **sessions / week** (≥ 10 min) | active minutes / week | Minutes undervalue short, heavy sessions with long rests. |
| Team sports, mixed, other | active minutes / week | sessions / week | |

Every family uses a **weekly** unit, not a daily one: training runs in weekly cycles, and a daily par would penalise rest days.

## 3. How par is computed (deterministic)

```
weekly_totals_28 = totals for the 4 complete PTZ weeks before join, in the chosen unit
                   (paused / comeback-declared days excluded; affected weeks pro-rated)
base             = median(weekly_totals_28)                 # mean of the middle two of 4 values
floor            = 0.80 × median(weekly_totals_90)          # only if ≥ 8 weeks of history exist
par_raw          = max(base, floor)                         # anti-dip (RK-011)
if a previous par exists and no comeback is declared:
    continuous units: par_raw = clamp(par_raw, prev × 0.85, prev × 1.25)
    count units (sessions): lower bound = prev − max(1, floor(0.15 × prev)), upper = prev × 1.25
par              = round_half_up(par_raw, unit precision)   # steps 100, km 0.1, minutes 1, sessions 1
par              = clamp(par, hard bounds of CHALLENGE_RULES §7.2 expressed per week)
```

- **Median, not mean.** One extreme week (a marathon, a sick week) barely moves par.
- **Rise limit +25 %.** One great month doesn't make the next race feel impossible.
- **Drop limit −15 %.** Two lazy weeks don't produce an easy par.
- **Counterexample found while drafting.** For integer units, `round(4 × 0.85) = round(3.4) = 3` falls *below* the −15 % band, and rounding up would forbid any drop at all. Hence the explicit count-unit rule "at most max(1, 15 %) units down".

### 3.1 Starter par (no calibrated history)

At join, the user picks a self-described level. These values are **placeholders for product calibration, not activity recommendations**.

| Unit | "Getting started" | "Sometimes active" | "Regularly active" |
|---|---|---|---|
| steps / week | 28,000 | 42,000 | 56,000 |
| sessions / week | 1 | 2 | 3 |
| active minutes / week | 60 | 120 | 180 |
| km / week walk–run | 5 | 10 | 20 |
| km / week cycle | 15 | 30 | 60 |
| km / week swim | 0.5 | 1.5 | 3 |

- A starter par shows a neutral "starter par" marker on the board (transparency, CD-008).
- A user can race on a starter par for at most **2** races or **28** days, whichever comes first `[C3]`. After that, par comes from history. If there is still not enough history, the user keeps a starter par but must choose at least "Sometimes active" `[C3]`. This sandbagging limit is to be revisited with H4 data.
- Activity logged during starter-par races counts as calibration data.
- For 16–17-year-olds, starter-par values are also clamped by R-MIN-3.

### 3.2 Comeback par (injury, illness, pregnancy, fasting month, life)

At join, a user may declare a **comeback**. The floor and the drop limit are then skipped: par = `base` from the last 28 days, or a starter-par level if there is too little data.
- Limit: once per 90 days `[C3]`.
- A neutral "comeback" marker is shown; Brand owns the wording.
- No reason is asked for or stored (P6).

The floor and the drop limit must never punish a genuine break. This covers Brand's "Returners" persona and fasting months in D-025 regions.

### 3.3 Personal steps par for Home (`steps_par_week`, CD-043)

Read-only, personal, outside any challenge. It applies §3 with these fixed interpretations:

| Item | Rule |
|---|---|
| Daily steps | Per local date in the **profile** time zone: the highest single `source_device_key` `steps_union` that day, never a sum across devices. Manual daily step totals count as one more key |
| Weeks | Rolling 7-day blocks ending **yesterday**. Today is excluded because it is incomplete. `base` = median of the 4 blocks (days −28…−1); the median of 4 is the mean of the middle two |
| Floor | Applies only if the first step data is ≥ 56 days before today. `floor = 0.8 × median` of the 12 blocks (days −84…−1), with missing days counted as 0. `par_raw = max(base, floor)` |
| No change band, no D1/S-1, no comeback | These apply only when par is locked at challenge join. Home shows the user's current par without them |
| Rounding and bounds | `round_half_up(par_raw, 100)`, then clamp to 7,000–140,000 steps/week (1,000–20,000/day × 7, §7.2). Minors: the upper bound × 0.75 (R-MIN-3) |
| Not enough data | `null` (no amber line) if fewer than 28 days since the first step data, or fewer than 4 days with steps > 0 among days −14…−1. **No starter par** on Home, because a starter needs the user's chosen level |
| Wording | Home must not call it the challenge par: a challenge's par can differ (band, D1) |

Worked examples (synthetic; values from a script):

| ID | Daily steps, oldest block first (days −28…−1) | Extra history | Expected `steps_par_week` |
|---|---|---|---|
| HP-1 | 7×5,500 · 7×5,900 · 7×5,100 · 7×5,700 (38,500 · 41,300 · 35,700 · 39,900) | First data exactly 28 days ago (no floor) | **39,200** |
| HP-2 | As HP-1 | Days −84…−29: 8,000/day (8 blocks of 56,000) | **44,800** (floor 0.8 × 56,000 beats base 39,200) |
| HP-3 | 7×5,500 · (6×5,700 + 1×5,800) · 7×5,100 · 7×5,900 | First data exactly 28 days ago | **39,300** (base 39,250, rounded half-up) |
| HP-4 | Only 20 days of data | — | **null** |
| HP-5 | Phone 6,000 and watch 5,000 every day (28 days) | — | **42,000** (highest key per day, not 77,000) |

**Verified by C (2026-11-27):** `home/router.py` `steps_par_week` matches the rules above. `tests/unit/test_par_baseline.py` asserts HP-1…HP-5, the clamp (140,000; minor 105,000) and the 4-recorded-days rule. C's own run: `uv run pytest -q` → 78 passed, 1 skipped. Open (non-blocking): the thresholds are module constants. They should move to `scoring_versions` (DM-7), so this display value and the challenge par read the same placeholders.

## 4. Anomaly handling (C1 placeholders; trust model in C3)

| Signal | Detection `[C3]` | Action (neutral) | User-facing |
|---|---|---|---|
| A1 Pre-race dip | `base < 0.6 × median(90-day weeks)` | Floor applies automatically (§3) | "Your par uses your longer history." |
| A2 Par far below own record | `par < 0.5 ×` best 4-week median in the last 180 days | Floor and band apply; logged for C3 review | Same as A1 |
| A3 Starter-par overperformance | Actual > 1.8 × starter par in ≥ 2 weeks | Running race unchanged (lock); next par from data; repeated pattern → C3 review | "Your next race uses your real activity." |
| A4 In-race implausible activity | C3 plausibility rules (duration, speed, overlaps, duplicates, RK-013/014) | Activity **on hold** for this race until confirmed or edited | Brand copy §3.7 "on hold" |
| A5 New-account starter-par cycling | Device/identity signals (C3, privacy-preserving) | C3 | — |

Anomaly handling only ever changes **par inputs** or puts an **activity on hold**. It never changes a locked par mid-race, never labels a person publicly, and never blocks participation.

## 5. Worked example

The values below are the actual output of a deterministic script run on synthetic histories.

| Person | Unit | Last 4 weeks | Par | Race week | Raw % of par |
|---|---|---|---|---|---|
| Ana (walks) | steps/week | 38,500 · 41,200 · 35,900 · 40,100 | **39,300** | 44,000 | 112.0 % |
| Deniz (lifts) | sessions/week | 3 · 2 · 3 · 3 | **3** | 3 | 100.0 % |
| Mert (runs) | km/week | 22.0 · 25.5 · 18.0 · 24.0 | **23.0** | 25.3 | 110.0 % |
| Selin (Pilates + walks) | active minutes/week | 150 · 160 · 140 · 150 | **150** | 120 | 80.0 % |

The result depends on the open score-cap decision (OD-15):

| Person | Cap 100 % (current C1 rule R-PGR-2) | Bounded cap 120 % (alternative, historical: dropped by D-041; cap is 100 %, D-034) |
|---|---|---|
| Ana | 100 % (1st, shared) | **112 %** (1st) |
| Mert | 100 % (1st, shared) | 110 % (2nd) |
| Deniz | 100 % (1st, shared) | 100 % (3rd) |
| Selin | 80 % (4th) | 80 % (4th) |

**Tie note (input to OD-04 / OD-15).** With the 100 % cap, 3 of 4 people share first place, and the score only separates whoever is *below* par. In copy this can read as "the score doesn't matter once you hit par". This example is **constructed** to show the mechanism. It says nothing about how often such ties happen in real Crews; that needs the C2 simulation and E3 data. It does show that, under a 100 % cap, the leaderboard works as a "did you hit your par?" board more than a race. Brand copy should present it that way, or OD-15 should choose a bounded cap.

### 5.1 Daily counting caps in user-facing units

> **Superseded values.** The table and counterexample below use the original C1 multiplier 1.5 and are kept as history. The current rule is D-038 / D-042 / CD-033 (`SCORING_SPEC.md` §4): `cap_day = min(2.0 × par_week / a, 0.75 × par_week, absolute ceiling)`; sessions `max(1, min(⌈2.0·par/a⌉, ⌈0.75·par⌉, par − 1))` for par ≥ 2, par 1 ⇒ 1. Current values are in the "Update after D-038 / D-042" paragraph below.

Original C1 rule (superseded): `cap_day = min(1.5 × par_week / a, absolute ceiling)`, where `a` is the planned active days per week chosen at join. User-facing values are rounded **down** to display precision (steps 100, minutes 1, km 0.1). Count units use whole sessions (see the counterexample below).

| Person | Par / week | Planned days `a` | Daily cap shown to the user |
|---|---|---|---|
| Ana | 39,300 steps | 5 | **11,700 steps / day** (a = 7 → 8,400; a = 2 → 29,400) |
| Deniz | 3 sessions | 3 | **2 sessions / day** (count-unit rule) |
| Mert | 23.0 km | 4 | **8.6 km / day** (a = 7 → 4.9; a = 2 → 17.2) |
| Selin | 150 min | 3 | **75 min / day** (a = 5 → 45; a = 2 → 112) |

Absolute ceilings (`[C2]`: 35,000 steps, 4 sessions, 30 km walk/run, 180 min) did not bind in these examples.

**Counterexample (count units).** The continuous formula gives Deniz `1.5 × 3 / 3 = 1.5` sessions per day. With `a = 5` it gives `0.9`, so a single session would only "count 0.9" — or nothing at all if rounded down. This is impossible to explain to users. Fix at the time (CD-026): for count units, `cap_day = max(1, ceil(1.5 × par_week / a))` whole sessions. Deniz: a = 3 → 2 sessions/day; a = 5 → 1 session/day. **Superseded** by CD-028 (m = 2.0), CD-032 (0.75 × par limit) and CD-033 (≤ par − 1); under the current rule Deniz gets 2 sessions/day at a = 3 and 2 at a = 5 (`min(⌈2·3/5⌉ = 2, ⌈0.75·3⌉ = 3, 3 − 1 = 2)`).

**Sensitivity to `a`.** The daily cap depends strongly on the declared planned days: Ana's cap ranges from 8,400 (a = 7) to 29,400 steps (a = 2). At join, the UI must show the resulting cap next to the `a` choice ("With 5 active days, up to 11,700 steps a day count"). That lets users pick a value that matches their real week and makes the trade-off visible.

**Update after D-038 / D-042 (m = 2.0, at most 75 % of weekly par per day):** Ana 15,700 steps/day (a = 5; a = 7 → 11,200; a = 2 → 29,400, where the 75 % limit binds), Deniz 2 sessions, Mert 11.5 km, Selin 100 min. See `SCORING_SPEC.md` §8 and §13.

**Anti-sandbagging (Ece, runs):** about 30 km/week for 11 weeks, then 12 km/week for the last 4.
- Naive par = 12 km, so running her usual 30 km would give **250 %**.
- With the floor, par = max(12, 0.8 × 30) = **24 km**, so 30 km gives **125 %**. The final score is capped at 100 % (D-034).
- If the dip was real (injury), Ece declares a comeback (§3.2) and gets a par of 12 km.

**Change limit (Can, sessions):** previous par 4; last 4 weeks 2 · 2 · 2 · 3 (median 2); no comeback declared. The count-unit rule allows at most 1 session down, so par = **3**.

Daily counting caps (R-PGR-1) still apply inside the race; the example leaves them out for clarity.

## 6. Conflicts with Brand copy draft (`PAR_EXPLAINER_COPY.md`) — to resolve via governance

| Brand line | Conflict | Proposed fix |
|---|---|---|
| §3.2 "Highest par score wins. 120 % beats 105 %" | C1 caps completion at 100 % (P2, R-PGR-2); above-par scores are not ranked | Depends on **OD-15**. If the 100 % cap stays: "Hit 100 % of your par to share the top spot." |
| §3.6 "Above par… You're setting the pace" | With a 100 % cap, this praises volume beyond the goal (P2) | Keep only if OD-15 picks a bounded cap; otherwise "On par. Anything more is a bonus." |
| §3.2 "Every workout in the challenge counts" | Daily caps and allowed types mean not every workout counts | "Workouts that match the race's rules count, up to a daily limit." |
| §1.4 "Par is earned from history, not typed in" | C1 R-JOIN-2 lets users set their own target | Resolved by adopting this proposal (OD-16). |
| §3.7 "Par changed after a race" | Consistent | — |

## 7. Why the cap matters (honest trade-off; no simulation yet)

- **Cap at 100 %.** Sandbagging wins at most a share of first place, and there is no incentive to over-train. But ties are common and "above par" has no competitive meaning, which weakens the par brand.
- **Bounded cap (the E3 110 % arm, D-041; 120 % was dropped).** There is a clear winner more often, and "above par" means something. But it rewards up to 10 % extra volume. That is easier for people whose par is understated (sandbaggers, recent returners) and harder for people already near their limit. Whether that feels unfair to experienced athletes is exactly what E3's H1/H2 test.
- C2 will simulate both on synthetic Crews. **Until then this is a design argument, not a result.**

## 8. New open decisions (to governance → Founder)

| ID | Question | Proposed default |
|---|---|---|
| OD-15 | Score cap above par: 100 % (C1) or bounded (e.g. 120 %)? | ~~Run both as A/B variants in E3 before deciding~~ **Resolved:** 100 % cap (D-034); E3 arms 100 % vs 110 % (D-041) |
| OD-16 | Is par system-derived (this proposal) rather than a user-typed target (C1 R-JOIN-2)? | Yes, if OQ-008 option A is chosen; comeback par covers legitimately low targets |
