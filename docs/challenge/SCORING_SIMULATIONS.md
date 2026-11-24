# Scoring Simulations (C2)

| Field | Value |
|---|---|
| Document | `docs/challenge/SCORING_SIMULATIONS.md` |
| Phase | C2 — Scoring & Calibration |
| Status | **Proposed** |
| Date | 2026-11-25 |
| Code | `simulations/scoring_sim.py` (seed 20261124, stdlib only), `simulations/make_tables.py` |
| Raw output | `simulations/results.json` |

> ⚠ **Every number in this document is synthetic model output.** No user data was collected or used. The personas, effort distribution and behaviour rules are **assumptions** written in `scoring_sim.py`. The results show how the scoring rules respond *to those assumptions*. They are not predictions of real user behaviour, and they need to be checked against E3 and beta data.

Reproduce from the repo root:

```bash
python3 -I docs/challenge/simulations/scoring_sim.py
```

```bash
python3 -I docs/challenge/simulations/make_tables.py
```

A full run takes about 30 s and is deterministic: the same seed produces the same `results.json`.

---

## 1. What is being tested

**Competitive fairness (definition used here):** when every participant shows the *same distribution of effort relative to their own baseline*, each participant's probability of winning should not depend on their sport or activity pattern. In a crew of 4 the ideal win rate is **0.25** for every persona.

This is **not** physiological equivalence. The simulation never claims that 100 % of a walker's par equals 100 % of a runner's par in physiological terms (P1).

| Metric | Definition | Good value |
|---|---|---|
| Win rate by persona | Fractional wins (k co-winners get 1/k each) ÷ appearances | ≈ 0.25 for all |
| **Fairness spread** | max − min of the persona win rates | small |
| Tie rate | Share of crews with ≥ 2 co-winners | context; high = less separation |
| Top-effort wins | Win share of the member with the highest effort multiplier | > 0.25 (effort should matter) |
| Member-0 win | Win rate of a member given a scenario treatment (control ≈ 0.25) | close to control for neutral rules; low gain for manipulation |

**Noise.** Main run: 20,000 crews, so about 11,400 appearances per persona and a standard error of ≈ 0.004 per win rate. Scenario runs: 8,000 crews (member-0 SE ≈ 0.005). Sensitivity runs: 4,000 crews, where the spread has a noise floor of about **±0.02**. Example: M1 does not depend on `alpha`, yet its spread varies between 0.093 and 0.115 across the alpha rows of T4. Differences smaller than about 0.02 in spread should not be interpreted.

## 2. Synthetic population (assumptions)

| Persona | Unit | Pattern (per week) | Planned days `a` |
|---|---|---|---|
| walker | steps | every day, 5,500 ± 1,500 steps | 7 |
| pilates | sessions | 3 scheduled, attended with p = 0.85 | 3 |
| runner | km | 5 scheduled runs, p = 0.85, 8 ± 2 km | 5 |
| strength | sessions | 4 scheduled, p = 0.88 | 4 |
| weekend | minutes | 2 sessions (Sat/Sun), p = 0.85, 75 ± 15 min | 2 |
| cyclist | km | 3 rides, p = 0.80, 30 ± 10 km | 3 |
| returner (accessibility) | minutes | 3 scheduled, p = 0.65, 25 ± 8 min | 3 |

- **History:** 91 days at effort 1.0, plus week-to-week variation (sd 0.08). Par = median of the last 4 weekly totals, with a 0.8 × 13-week-median floor (PAR_BASELINE_PROPOSAL §3).
- **Challenge effort:** each person draws `e ~ LogNormal(median 1.05, σ 0.12)`, *the same distribution for every persona*. Effort scales amounts (continuous units) or attendance probability (sessions), and adds occasional extra sessions when e > 1.
- **Crews:** 4 distinct personas sampled uniformly from 7. Default D = 14 days.
- **Not modelled:** social influence, learning, dropout, cheating beyond the listed scenarios, device or sync errors, Crew Goal.

## 3. Models compared

| ID | Model | Formula (per participant) |
|---|---|---|
| M0 | Raw volume (minutes) | Σ minutes (persona-specific conversion) |
| M1u | % of par, uncapped | Σ min(day, cap_day) ÷ target |
| **M1** | **Par Challenge, cap 100 %** (current rule) | min(1, M1u) |
| M1b | Par Challenge, cap 120 % (E3 arm) | min(1.2, M1u) |
| M1w | Cap 100 % with a looser day cap (m = 2) plus a weekly cap of 1.25 × par | see code |
| M2 | Consistency, required days w = min(6, a) | Σ min(qualifying, required) ÷ Σ required |
| **M2p** | **Consistency with "days-par"**: w from own history | as M2 with w = clamp(floor(median weekly qualifying days, 4 wks), 1, 6) |
| M3 / M3p | Hybrid 0.7·M1 + 0.3·M2 (or M2p) | bounded in [0, 1] |
| M4 / M4p | M1, with M2 (or M2p) used only as a tiebreak | lexicographic |

Daily cap: `cap_day = min(m × par_week / a, ceiling)`, with m = 1.5 by default; count units use whole sessions (CD-026). Qualifying threshold (continuous units): `0.5 × par_week / a` by default; sessions: 1.

## 4. Results (synthetic model output)

#### T1 baseline D=14 (N=20000 crews)

| Model | walker | pilates | runner | strength | weekend | cyclist | returner | spread | tie rate | top-effort wins |
|---|---|---|---|---|---|---|---|---|---|---|
| M0 raw minutes | 0.990 | 0.016 | 0.222 | 0.261 | 0.054 | 0.202 | 0.000 | **0.990** | 0.001 | 0.331 |
| M1u % of par, uncapped | 0.223 | 0.191 | 0.294 | 0.154 | 0.356 | 0.303 | 0.231 | **0.202** | 0.013 | 0.499 |
| M1 PGR cap 100 % (current) | 0.284 | 0.266 | 0.262 | 0.256 | 0.255 | 0.238 | 0.189 | **0.095** | 0.779 | 0.401 |
| M1b PGR cap 120 % (E3 arm) | 0.250 | 0.180 | 0.309 | 0.156 | 0.332 | 0.298 | 0.229 | **0.176** | 0.263 | 0.478 |
| M1w cap 100 %, weekly cap | 0.292 | 0.256 | 0.268 | 0.253 | 0.241 | 0.243 | 0.198 | **0.095** | 0.768 | 0.399 |
| M2 Consistency, w = planned days | 0.497 | 0.258 | 0.188 | 0.253 | 0.301 | 0.174 | 0.078 | **0.419** | 0.694 | 0.378 |
| M2p Consistency, days-par | 0.337 | 0.243 | 0.227 | 0.234 | 0.251 | 0.236 | 0.221 | **0.116** | 0.930 | 0.324 |
| M3 hybrid 0.7·M1 + 0.3·M2 | 0.376 | 0.291 | 0.215 | 0.276 | 0.291 | 0.201 | 0.100 | **0.276** | 0.577 | 0.426 |
| M3p hybrid 0.7·M1 + 0.3·M2p | 0.298 | 0.269 | 0.250 | 0.256 | 0.256 | 0.234 | 0.187 | **0.111** | 0.746 | 0.401 |
| M4 M1, tiebreak M2 | 0.352 | 0.294 | 0.219 | 0.277 | 0.289 | 0.208 | 0.111 | **0.241** | 0.578 | 0.430 |
| M4p M1, tiebreak M2p | 0.294 | 0.270 | 0.250 | 0.257 | 0.257 | 0.234 | 0.188 | **0.105** | 0.746 | 0.403 |

#### T2 duration

| Model | D=7 spread / ties | D=14 spread / ties | D=28 spread / ties |
|---|---|---|---|
| M0 raw minutes | 0.971 / 0.000 | 0.990 / 0.001 | 0.995 / 0.000 |
| M1u % of par, uncapped | 0.205 / 0.042 | 0.202 / 0.013 | 0.231 / 0.005 |
| M1 PGR cap 100 % (current) | 0.114 / 0.836 | 0.095 / 0.779 | 0.117 / 0.732 |
| M1b PGR cap 120 % (E3 arm) | 0.163 / 0.357 | 0.176 / 0.263 | 0.201 / 0.226 |
| M1w cap 100 %, weekly cap | 0.083 / 0.857 | 0.095 / 0.768 | 0.128 / 0.708 |
| M2 Consistency, w = planned days | 0.261 / 0.886 | 0.419 / 0.694 | 0.606 / 0.411 |
| M2p Consistency, days-par | 0.062 / 0.981 | 0.116 / 0.930 | 0.201 / 0.795 |
| M3 hybrid 0.7·M1 + 0.3·M2 | 0.172 / 0.775 | 0.276 / 0.577 | 0.429 / 0.324 |
| M3p hybrid 0.7·M1 + 0.3·M2p | 0.115 / 0.834 | 0.111 / 0.746 | 0.179 / 0.599 |
| M4 M1, tiebreak M2 | 0.169 / 0.776 | 0.241 / 0.578 | 0.372 / 0.324 |
| M4p M1, tiebreak M2p | 0.115 / 0.834 | 0.105 / 0.746 | 0.166 / 0.599 |

#### T3 adversarial / edge scenarios

| Scenario (member 0) | M1u | M1 | M1b | M1w | M2 | M2p | M3 | M3p | M4 | M4p |
|---|---|---|---|---|---|---|---|---|---|---|
| R3_control | 0.255 | 0.253 | 0.253 | 0.251 | 0.254 | 0.254 | 0.253 | 0.253 | 0.253 | 0.253 |
| R3_sandbag_floor | 0.546 | 0.369 | 0.507 | 0.366 | 0.267 | 0.299 | 0.305 | 0.358 | 0.318 | 0.361 |
| R3_sandbag_nofloor | 0.642 | 0.378 | 0.541 | 0.378 | 0.261 | 0.287 | 0.301 | 0.358 | 0.314 | 0.360 |
| R4_effort_1.1 | 0.303 | 0.311 | 0.308 | 0.310 | 0.288 | 0.284 | 0.309 | 0.311 | 0.310 | 0.312 |
| R4_effort_1.5 | 0.687 | 0.422 | 0.595 | 0.424 | 0.432 | 0.336 | 0.481 | 0.428 | 0.483 | 0.428 |
| R5_sick_nopause | 0.016 | 0.024 | 0.017 | 0.036 | 0.005 | 0.059 | 0.006 | 0.022 | 0.010 | 0.023 |
| R5_sick_pause | 0.231 | 0.220 | 0.226 | 0.196 | 0.183 | 0.218 | 0.183 | 0.200 | 0.189 | 0.206 |
| R6_starter_par | 0.432 | 0.327 | 0.418 | 0.327 | 0.251 | 0.255 | 0.286 | 0.299 | 0.294 | 0.302 |
| R8_late_join_3days | 0.252 | 0.233 | 0.250 | 0.229 | 0.234 | 0.232 | 0.232 | 0.231 | 0.232 | 0.232 |
| R9_easy_threshold_0.2 | 0.256 | 0.251 | 0.254 | 0.252 | 0.260 | 0.256 | 0.252 | 0.254 | 0.253 | 0.253 |

#### T4 sensitivity

| Setting | M1 spread / ties | M1b spread / ties | M2 spread / ties | M2p spread / ties | M4p spread / ties |
|---|---|---|---|---|---|
| alpha=0.5 | 0.093 / 0.788 | 0.180 / 0.255 | 0.411 / 0.700 | 0.121 / 0.928 | 0.104 / 0.749 |
| alpha=0.7 | 0.094 / 0.794 | 0.176 / 0.268 | 0.419 / 0.702 | 0.112 / 0.939 | 0.107 / 0.755 |
| alpha=0.9 | 0.115 / 0.772 | 0.182 / 0.257 | 0.423 / 0.697 | 0.123 / 0.927 | 0.127 / 0.740 |
| cap120=1.1 | 0.089 / 0.775 | 0.128 / 0.463 | 0.422 / 0.675 | 0.108 / 0.925 | 0.099 / 0.742 |
| cap120=1.2 | 0.087 / 0.800 | 0.166 / 0.274 | 0.419 / 0.698 | 0.118 / 0.933 | 0.102 / 0.767 |
| cap120=1.3 | 0.097 / 0.767 | 0.176 / 0.120 | 0.438 / 0.677 | 0.118 / 0.923 | 0.110 / 0.731 |
| cons_thr_share=0.3 | 0.077 / 0.783 | 0.182 / 0.273 | 0.433 / 0.731 | 0.138 / 0.943 | 0.089 / 0.748 |
| cons_thr_share=0.5 | 0.097 / 0.775 | 0.181 / 0.261 | 0.417 / 0.692 | 0.119 / 0.929 | 0.106 / 0.744 |
| cons_thr_share=0.8 | 0.092 / 0.769 | 0.179 / 0.256 | 0.256 / 0.470 | 0.047 / 0.874 | 0.078 / 0.710 |
| effort_sigma=0.06 | 0.105 / 0.789 | 0.190 / 0.211 | 0.459 / 0.690 | 0.133 / 0.940 | 0.117 / 0.752 |
| effort_sigma=0.12 | 0.078 / 0.783 | 0.154 / 0.264 | 0.422 / 0.691 | 0.116 / 0.933 | 0.088 / 0.752 |
| effort_sigma=0.2 | 0.085 / 0.769 | 0.191 / 0.323 | 0.384 / 0.685 | 0.116 / 0.914 | 0.096 / 0.738 |
| m=1.25 | 0.137 / 0.695 | 0.201 / 0.119 | 0.426 / 0.682 | 0.117 / 0.928 | 0.139 / 0.674 |
| m=1.5 | 0.083 / 0.778 | 0.166 / 0.254 | 0.417 / 0.673 | 0.118 / 0.925 | 0.094 / 0.744 |
| m=2.0 | 0.045 / 0.817 | 0.202 / 0.340 | 0.420 / 0.703 | 0.117 / 0.930 | 0.066 / 0.779 |

Sandbagger (member 0, 50 % pre-join dip) win rate by floor factor:

| floor_factor | M1 | M1b | M2p |
|---|---|---|---|
| 0.7 | 0.372 | 0.522 | 0.290 |
| 0.8 | 0.364 | 0.497 | 0.290 |
| 0.9 | 0.344 | 0.441 | 0.298 |

#### T5 candidate m = 2.0

| Scenario | spread | tie rate | member-0 win |
|---|---|---|---|
| baseline | 0.039 | 0.813 | 0.252 |
| effort_1.1 | 0.044 | 0.860 | 0.306 |
| effort_1.5 | 0.021 | 0.927 | 0.404 |
| late_join_3days | 0.071 | 0.795 | 0.242 |
| sandbag_floor | 0.041 | 0.901 | 0.368 |
| sick_pause | 0.050 | 0.792 | 0.218 |
| starter_par | 0.082 | 0.873 | 0.327 |

Baseline win rate by persona (m = 2.0): walker 0.260, pilates 0.250, runner 0.267, strength 0.247, weekend 0.250, cyclist 0.248, returner 0.228

Days-par sandbag check (thr 0.8, M2p member-0 win): 0.347

## 5. Findings (all synthetic; each needs real-world confirmation)

**F1. Raw volume is unusable for cross-sport competition.** M0's spread is 0.990: the walker wins 99 % of crews and the returner never does. The result depends entirely on the arbitrary minutes conversion, which is exactly why P1 forbids volume ranking.

**F2. The 100 % cap is the fairest variant of the Par Challenge tested.** M1 spread is 0.095 versus 0.202 uncapped (M1u) and 0.176 at the 120 % cap (M1b). Capping removes the advantage that high-variance patterns (weekend, cyclist, runner) get from occasionally overshooting.

**F3. The 120 % arm is biased against session-count sports.** Under M1b, strength (0.156) and Pilates (0.180) win far less often than weekend (0.332) or runner (0.309). Discrete sessions plus the whole-session daily cap make it hard to exceed par, while continuous units overshoot easily. In sensitivity, a 110 % cap gives spread 0.128 and tie rate 0.463, which sits between the two.

**F4. The 100 % cap produces many ties.** M1 has 78 % co-winner crews at D = 14 (84 % at D = 7, 73 % at D = 28). This is the cost of F2.

**F5. Tiebreakers barely reduce ties, and the M2 tiebreak imports bias.** M4p (days-par tiebreak) lowers ties from 0.779 to 0.746 with similar fairness (0.105). M4 (tiebreak on user-chosen days) lowers ties to 0.578 but raises the spread to 0.241. → Supports D-033's "co-winners in v1"; no tiebreaker is recommended.

**F6. Consistency with user-chosen weekly days is strongly unfair.** M2's spread is 0.419, getting worse with duration (0.606 at D = 28). Walker 0.497 versus returner 0.078. Daily step totals almost never miss a modest threshold, while session-based patterns miss scheduled days by chance. **A history-derived days-par (M2p) cuts the spread to 0.116, and to 0.047 with a threshold of 0.8 × par / a.** Cost: M2p has very high tie rates (0.93 at D = 14, 0.874 with threshold 0.8).

**F7. The daily-cap multiplier m trades accessibility against concentration.** For M1, m = 1.25 gives spread 0.137, m = 1.5 gives 0.083 and m = 2.0 gives 0.045 (T4). The persona most hurt by a tight cap is the **returner** (irregular sessions cannot catch up). At m = 2.0 (T5) the returner's win rate rises to 0.228 versus 0.189 at m = 1.5 (T1), and none of the adversarial scenarios get worse (sandbag 0.368 vs 0.369; sick + pause 0.218 vs 0.220; starter par 0.327 vs 0.327). Cost: up to one full week's par can count on one day for a = 2 users.

**F8. A weekly cap (M1w) does not help.** Spread 0.095, the same as M1. Rejected.

**F9. Sandbagging is limited mainly by the cap, not the floor.** A member who halves their activity in the 28 days before joining wins 0.369 (with floor) or 0.378 (without), against a control of 0.253. Uncapped (M1u), the same behaviour wins 0.546 / 0.642, and at 120 % it wins 0.507 / 0.541. The 0.8 floor only partly restores par, because 0.8 × normal is still easier than normal; with floor 0.9 the win rate is 0.344. **Residual gain under M1: about +0.12 win rate.** That is meaningful, so C3 anomaly detection (A1/A2) is still needed.

**F10. Effort beyond par mainly buys reliability.** Member 0 with effort 1.5 wins 0.422 under M1, versus 0.311 at effort 1.1. The mean score barely moves (0.997 vs 0.947): extra effort only raises the chance of reaching 100 %. Under M1u / M1b, the same effort wins 0.687 / 0.595, so those models reward volume far more. Limitation: under M1, users may still train extra "to be safe".

**F11. Pause works.** A 5-day illness without pausing gives member 0 a win rate of 0.024; with pause it is 0.220, versus a 0.253 control. The small residual comes from fewer days in which to recover variance.

**F12. Starter par is too easy for active newcomers.** An honest starter-band choice wins 0.327 versus a 0.253 control, because the bands sit below the typical level of the runner, cyclist and walker personas (e.g. a runner at ~34 km/week gets 20 km). → Supports the starter-par usage limits and A3 anomaly handling; the bands' top values need calibration (§6 of SCORING_SPEC).

**F13. Late join is close to neutral.** Joining 3 days late gives 0.233 under M1 (0.242 at m = 2.0) versus a 0.253 control. That is a small disadvantage, consistent with the R-LATE-3 hypothesis being *approximately* true.

**F14. The consistency threshold barely matters to individuals.** Setting member 0's threshold to 0.2 instead of 0.5 gives a win rate of 0.260 versus 0.254: low thresholds are not an effective manipulation in this model. Days-par derived from a dipped history *is* manipulable (0.347 at threshold 0.8), so a floor analogous to par's is needed (CD-030; that floor itself was not simulated).

## 6. Counterexamples and failure cases found

| # | Case | Where |
|---|---|---|
| CE-1 | Fixed `T/D` daily cap makes 2 × 75 min/week toward 150 min impossible | C1 drafting → CD-014 |
| CE-2 | Rounding a session par drop band (4 × 0.85 = 3.4 → 3) breaks the −15 % limit | PAR proposal §3 |
| CE-3 | Continuous daily cap gives "0.9 sessions/day" | CD-026 |
| CE-4 | `a = 1` lets a whole week's par count on one day | CD-027 |
| CE-5 | Consistency with user-chosen days structurally favours daily step totals (F6) | CD-029 |
| CE-6 | Days-par derived from a dipped history rewards sandbagging (F14) | CD-030 |
| CE-7 | The 120 % arm disadvantages session sports (F3) | E3 / D-034 |

## 7. Limitations of this simulation

1. All behaviour is assumed. The persona parameters were chosen to be plausible, not fitted to data.
2. One effort distribution for everyone is the *definition* of the fairness test, not a claim that people behave the same way.
3. Effort elasticity differs by unit type by construction (attendance probability vs amount); real elasticity is unknown.
4. Crews of 4 distinct personas; real Crews may be sport-homogeneous (where cross-sport bias matters less) or larger.
5. No social dynamics, learning across challenges, dropout or multi-challenge interactions.
6. Crew Goal was not simulated (cooperative mode; its risks are carrying and freeloading, not rank fairness).
7. Perceived fairness, the key Growth risk, cannot be simulated. Only E3 can test it.

## 8. Post-approval runs (D-038 / D-039 / D-041) — synthetic model output

Configuration `ap`: m = 2.0 with the daily cap ≤ 0.5 × weekly par (D-038), days-par threshold 0.8 with floor (D-039 / CD-030), E3 arm B = 110 %. Rows below come from `results.json` keys `R11_approved`, `R12_half_factor` and `R13_days_floor_ceil`.

#### T6 approved configuration

| Scenario | M1 spread / ties / member-0 win | M1b (110 %) spread / ties / member-0 win | M2p spread / ties / member-0 win |
|---|---|---|---|
| D28 | 0.172 / 0.679 / 0.253 | 0.234 / 0.360 / 0.254 | 0.054 / 0.714 / 0.248 |
| D7 | 0.114 / 0.826 / 0.252 | 0.243 / 0.429 / 0.248 | 0.036 / 0.968 / 0.251 |
| baseline | 0.126 / 0.741 / 0.247 | 0.227 / 0.415 / 0.248 | 0.041 / 0.877 / 0.249 |
| baseline_without_half_cap | 0.040 / 0.813 / 0.248 | 0.157 / 0.534 / 0.248 | 0.037 / 0.874 / 0.246 |
| control | 0.133 / 0.737 / 0.258 | 0.224 / 0.408 / 0.257 | 0.035 / 0.877 / 0.249 |
| effort_1.1 | 0.137 / 0.795 / 0.306 | 0.229 / 0.449 / 0.304 | 0.029 / 0.906 / 0.287 |
| effort_1.5 | 0.092 / 0.890 / 0.431 | 0.177 / 0.641 / 0.538 | 0.021 / 0.949 / 0.370 |
| late_join_3days | 0.166 / 0.743 / 0.240 | 0.249 / 0.437 / 0.275 | 0.075 / 0.865 / 0.233 |
| sandbag | 0.143 / 0.842 / 0.369 | 0.248 / 0.572 / 0.441 | 0.034 / 0.931 / 0.337 |
| sandbag_without_days_floor | 0.135 / 0.842 / 0.364 | 0.237 / 0.568 / 0.434 | 0.043 / 0.937 / 0.347 |
| sick_pause | 0.169 / 0.721 / 0.225 | 0.232 / 0.404 / 0.246 | 0.075 / 0.859 / 0.217 |
| starter_par | 0.144 / 0.817 / 0.331 | 0.264 / 0.523 / 0.391 | 0.027 / 0.885 / 0.266 |

M1 baseline win rate by persona (approved config): walker 0.295, pilates 0.275, runner 0.287, strength 0.272, weekend 0.169, cyclist 0.252, returner 0.199.

#### T7 sensitivity of the D-038 factor (daily cap ≤ factor × weekly par)

| factor | M1 spread | M1 ties | weekend win | returner win | M1b (110 %) spread |
|---|---|---|---|---|---|
| 0.5 | 0.146 | 0.743 | 0.160 | 0.205 | 0.230 |
| 0.6 | 0.066 | 0.798 | 0.217 | 0.223 | 0.150 |
| 0.75 | 0.038 | 0.813 | 0.244 | 0.227 | 0.155 |
| 0.9 | 0.041 | 0.814 | 0.254 | 0.228 | 0.153 |

#### T8 days-par floor rounded up (variant of CD-030)

| Scenario | M2p spread | ties | member-0 win |
|---|---|---|---|
| baseline | 0.042 | 0.778 | 0.253 |
| control | 0.045 | 0.783 | 0.253 |
| sandbag | 0.075 | 0.834 | 0.320 |
| sick_pause | 0.108 | 0.757 | 0.220 |

### Findings from the post-approval runs (synthetic)

**F15. The 50 % condition of D-038 costs fairness, mostly for 2-day trainers.** With the condition, M1 spread is 0.126 (approved run, N = 20,000), against 0.040 without it (`baseline_without_half_cap`). The weekend persona falls to 0.169: with `a = 2` and a 50 % cap, **both** weekly sessions must reach half of par, and one short session can never be made up. This is the CD-014 counterexample coming back in a new form.

**F16. Any factor below 1.0 already meets D-038's intent.** "At least 2 active days" holds whenever one day can count less than a full weekly par. At factor **0.75**, the spread is 0.038 and the weekend persona is at 0.244, which is as fair as no condition at all, and a single day can still count at most ¾ of a week. Factor 0.6 gives 0.066. → **Proposed CD-032: factor 0.75 instead of 0.5** (needs governance decision; D-038 currently says 50 %).

**F17. The days-par floor (CD-030) barely works.** Consistency sandbag win is 0.337 with the floor versus 0.347 without it (control 0.249). Rounding the floor up gives 0.320. Most of the gain comes through the *threshold*, which is derived from a par that the dip has already lowered, not through `w`. → The floor is harmless but not effective. Residual Consistency sandbagging (+0.07 to +0.09) has to be handled by C3 detection, like the Par Challenge residual (+0.11).

**F18. The 110 % E3 arm is still less fair than 100 %.** Approved-config M1b spread is 0.227 at factor 0.5 and 0.155 at factor 0.75, versus 0.126 / 0.038 for M1. The session-sport disadvantage persists at 110 %, but smaller than at 120 %. The `unit_type` split in E3 is the right check.


#### T9 approved configuration after D-042 (m = 2.0, h = 0.75, corrected session limit CD-033) — synthetic

| Scenario | M1 spread / ties / member-0 win | M1b (110 %) spread / member-0 win | M2p spread / member-0 win |
|---|---|---|---|
| baseline | 0.040 / 0.812 / 0.248 | 0.150 / 0.246 | 0.035 / 0.249 |
| control | 0.046 / 0.813 / 0.246 | 0.165 / 0.246 | 0.039 / 0.248 |
| effort_1.5 | 0.021 / 0.928 / 0.401 | 0.146 / 0.495 | 0.022 / 0.367 |
| sandbag | 0.047 / 0.902 / 0.367 | 0.088 / 0.456 | 0.042 / 0.336 |
| sick_pause | 0.062 / 0.780 / 0.220 | 0.143 / 0.227 | 0.087 / 0.211 |
| starter_par | 0.084 / 0.872 / 0.326 | 0.156 / 0.389 | 0.029 / 0.267 |

M1 baseline win rate by persona: walker 0.268, pilates 0.246, runner 0.260, strength 0.251, weekend 0.246, cyclist 0.250, returner 0.228.

**F19.** With D-042 the Par Challenge spread is 0.040 (N = 20,000), weekend 0.246, returner 0.228. Residual sandbag win is 0.367 vs control 0.246 (Par) and 0.336 vs 0.248 (Consistency); these are C3's first target. **Counterexample CE-8 (CD-033):** for sessions, `ceil(0.75 × 2) = 2` would let a 2-session par count on one day, so the session limit is also capped at `par − 1`.

