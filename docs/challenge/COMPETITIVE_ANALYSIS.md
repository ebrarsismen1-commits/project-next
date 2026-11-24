# Challenge Mechanics — Differentiation Check

| Field | Value |
|---|---|
| Document | `docs/challenge/COMPETITIVE_ANALYSIS.md` |
| Phase | C1 |
| Status | **Proposed** (input to OQ-002) |
| Date | 2026-11-24 |
| Related | `docs/growth/COMPETITOR_MATRIX.md` (market, pricing, social layer — owned by Growth; not repeated here) |

**Question:** do the three C1 modes give PROJECT NEXT meaningful differentiation from Strava, Stridekick and StepBet?
**Short answer:** **not as individual mechanics.** Each mode has a close existing equivalent. Any differentiation lies in the *combination and constraints*, and it is **unvalidated**.

## 1. Evidence (what competitors do)

Labels: **[V]** = read from the vendor's own page or app listing in this session; **[S]** = secondary source (press, review site); **[K]** = prior knowledge, not re-verified in this session.

| Competitor | Relevant mechanics | Source |
|---|---|---|
| **StepBet** (WayBetter) | Per-player **personalised step goals derived from historical step data**: an "Active" goal and a harder "Power" goal, each to hit on a set number of days per week. Goals are minimums. Money pot; winners split it. | StepBet support, "What are my step goals" [V]; moneycrashers review [S] |
| **Stridekick** | Three challenge modes: **Leaderboard, Streak, Target**. Metrics: **steps or active minutes**. Friend groups up to ~10. | App Store listing [V] |
| **Strava** | Subscriber-created **Group Challenges**. Current support page: a **Group Goal** where all activities count toward one shared time / distance / elevation target, **no leaderboard**, only individual contribution. The creator selects which sports count. The 2021 launch also had Most Activity / Fastest Effort / Longest Activity formats; the current page and old press disagree on limits. | Strava support "Group Challenges" [V]; 2021 press [S] |
| **Apple Fitness (Activity competitions)** | 7-day 1-vs-1 competitions scored by the **percentage of each person's own ring goals** reached, with a **daily points cap**. | [K] — verify before relying on it |

Primary URLs:
- <https://stepbet-support.zendesk.com/hc/en-us/articles/35820762809883-What-are-my-step-goals>
- <https://www.moneycrashers.com/stepbet-review/>
- <https://apps.apple.com/us/app/stridekick-2-0/id1484402218>
- <https://support.strava.com/hc/en-us/articles/360061360791-Group-Challenges>
- <https://www.techradar.com/news/huge-strava-update-lets-you-challenge-friends-in-mini-competitions-heres-how>

## 2. Mode-by-mode comparison

| PROJECT NEXT mode | Closest existing mechanic | What is actually different | Is the difference meaningful? |
|---|---|---|---|
| **Personal Goal Race** (completion % of own target, capped) | **Apple Activity competitions** [K] (own-goal %, daily cap); **StepBet** [V] (personalised goals) | Each participant picks a **different metric** (steps vs sessions vs km vs minutes) inside one race. Rank is capped at 100 %. Explicit "no early-finish reward". | **Possibly.** In the sources reviewed I found no case of mixed metrics *within one* competition. That is an absence of evidence, not proof of novelty. The underlying idea (compete on % of own goal) is **not new**. |
| **Consistency** (own qualifying-day rule, N days/week, ≤ 6) | **StepBet** [V] (hit goal on N days/week); **Stridekick Streak** [V] | Qualifying rule can be in any metric; built-in rest (≤ 6/week); **no streak-break**; no money. | **Weak.** The core loop matches StepBet's weekly-days structure. The differences are safety and tone, which matter ethically and maybe for retention but are hard for users to notice at first glance. |
| **Crew Goal** (cooperative shared total, no ranking) | **Strava Group Goal** [V] (shared time/distance target, multi-sport, no leaderboard) | `QUALIFYING_DAYS` unit (each member's own definition of an active day); **per-member cap**; target shrinks when people pause or leave; contributions private by default. | **Moderate at most.** The concept is the same as Strava's. The fairness mechanisms (cap, pause-adjusted target) are refinements that users may or may not value. |

## 3. Honest assessment

1. **Not novel as mechanics.** Personal-goal scoring, days-per-week consistency and cooperative group totals all exist. We should never market any of them as "unique".
2. **The plausible differentiators are combinations and constraints**, and each is a hypothesis:
   - **D1** Mixed metrics inside one competition, so a walker, a lifter and a runner can share a race. (Strava is per-sport; step apps reduce everything to steps — see Growth's matrix.)
   - **D2** Bounded, rest-respecting rules with no money and no streak loss, positioned as "fair and healthy".
   - **D3** A persistent small Crew, combined with nutrition tracking in the same app. Nutrition stays private and non-competitive (D-011, OQ-001).
   - **D4** Transparency: every target visible, and a "how was this scored" explanation.
3. **Risks to differentiation:**
   - Competitors could copy D1 or D2 cheaply; neither is a moat.
   - **D1 may be perceived as unfair.** "She hit 100 % of an easy steps goal and beat my 100 km" is the central perception risk Growth identified. Capping at 100 % with shared first place turns that complaint into "we both won", which may feel anticlimactic rather than unfair. This is untested.
   - D2's safety constraints (caps, no streaks) can reduce the excitement that drives retention elsewhere (StepBet uses money, Stridekick uses streaks).
   - Self-set targets mean trust is social rather than technical. This works only in small, high-trust Crews.

## 4. Hypotheses to test in Growth interviews / concierge test

Written so they can be tested with users **before** any scoring code is built (supports Growth E1/E3):

| ID | Hypothesis | How to test (no build required) | Signal that it fails |
|---|---|---|---|
| H1 | Mixed-sport friends find "% of your own goal" fair enough to compete on | Read §7.7 rules aloud; show two mock boards (steps vs km, both 100 %) | Majority say the walker "didn't earn it", or lose interest |
| H2 | Shared first place is acceptable | Show a co-winner result screen | Users want a single winner or a tiebreak |
| H3 | Users accept that activity above the cap "doesn't count" | Show the "counted 75 of 92 min" message | High-volume users feel penalised and would leave |
| H4 | Visible targets deter sandbagging socially | Ask: "Would you set a low goal if your Crew sees it?"; observe in concierge test | Low targets are common and the Crew doesn't object |
| H5 | Crew Goal with private contributions feels inclusive and not exploitable | Show Crew Goal with and without contribution shares | Users demand visible shares to stop freeloading |
| H6 | No-money, no-streak consistency still motivates | Concierge test: weekly-days Consistency over 2–4 weeks | Drop-off comparable to or worse than control groups |

Not done in C1: no interviews, no data. Nothing here is a validated finding.

## 5. Recommendation

- Treat Cross-Sport Challenges as **Proposed** until H1–H3 have interview evidence (aligned with OQ-002).
- Position on **D1 + D2 + D3 together** ("your Crew, your sports, your own goals, no money, rest built in"), and never claim any single mechanic is unique.
- Prioritise **H1** in Growth's next interview round. It is the main risk to the Personal Goal Race.
