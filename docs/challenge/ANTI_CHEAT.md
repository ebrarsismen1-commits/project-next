# Anti-Cheat & Trust (C3) — Part 1: Residual Sandbagging

| Field | Value |
|---|---|
| Document | `docs/challenge/ANTI_CHEAT.md` |
| Phase | C3, part 1 of n. Still to come: trust levels, duplicates/idempotency, implausible activity, overlaps, backdating/edits, rate limits, review/appeal, audit, threat model, adversarial test matrix |
| Status | **Proposed** |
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

## 4. Findings

1. **D1 detects most dips at low false-positive cost.** It flags 75 % of sandbaggers and 96 % of genuine breaks, and 5 % of honest participants (normal week-to-week variation).
2. **Restoring par on a flag reduces the Par Challenge residual by about a third:** sandbagger win 0.365 → 0.328 (control ≈ 0.25). The rest comes from the 25 % of dips D1 misses.
3. **A false comeback claim defeats every par-level policy** (0.384–0.386). A comeback floor of 0.6 changes almost nothing (0.383), because under the cap any par clearly below normal is enough. **Par levels cannot fix this; only limits and transparency can.**
4. **Genuine returners who declare a comeback also win more often** (0.391; 0.378 with a 0.6 floor). This is the inclusion trade-off that comeback par was designed for. It is not abuse, but it looks the same in the numbers.
5. **Restoring par does not change Consistency sandbagging** (0.336 → 0.336). Raising par also raises the days-par threshold, and the recomputed `w` falls to match. The Consistency fix has to compute `w` and the threshold from the **13-week** history whenever D1 flags. This is not simulated yet (next step).

## 5. Proposed policy (CD-034, Proposed)

| # | Rule | Basis |
|---|---|---|
| S-1 | Run D1 at join. If flagged and no comeback is declared, par = max(base, 1.0 × 13-week median). The user sees a neutral prompt: "Your last weeks were lower than usual. Is this a comeback?" → Yes: comeback par. No: par from your longer history. | Finding 2 |
| S-2 | Comeback: at most once per 90 days (already in PAR_BASELINE §3.2), with a **visible neutral "comeback" marker** on the board for that challenge. | Finding 3: transparency is the only lever left |
| S-3 | No material reward depends on placement: XP for placement is 0 (D-040), and "On par" achievements depend on reaching 100 %, not on rank. The residual gain is therefore social (sharing first place), not material. | Limits the incentive |
| S-4 | Consistency: when D1 flags, derive threshold and `w` from the 13-week history (to be simulated before approval). | Finding 5 |
| S-5 | Telemetry (beta): rates of D1 flags, comeback claims per user per 90 days, and win rate of comeback-marked participants versus others, by unit type. Alert thresholds `[C3]`. | Calibration |
| S-6 | Never accusatory: no "suspected cheating" labels; flags change inputs, not reputation (PAR_BASELINE §4). | Brand §4, R-COPY |

## 6. Open questions

- Is a ~+0.08 to +0.13 residual win-rate advantage for (false or genuine) comeback users acceptable in private Crews, where placement carries no material reward? Recommendation: yes for v1, with S-2 transparency, and measure it in E3 (H4: do visible markers deter low pars?).
- Should comeback participants be unranked, so they only see "on par / not yet"? That would protect others but feel exclusionary to returners. Not recommended without user evidence.
