# PROJECT NEXT — Challenge Rules Specification

| Field | Value |
|---|---|
| Document | `docs/challenge/CHALLENGE_RULES.md` |
| Phase | C1 — Challenge Rules Specification |
| Rules version | `rules-1.1.0` |
| Status | **Approved** — D-033 (2026-11-24, delegated by the Founder under D-030). Numeric `[C2]`/`[C3]` placeholders remain placeholders until calibrated. |
| Date | 2026-11-24 |
| Companion docs | `STATE_MACHINE.md`, `COMPETITIVE_ANALYSIS.md`, `DECISION_LOG.md` |

> **Scope boundary.** This document defines *what the rules are*. It deliberately does **not** fix scoring formulas, constants, calibration, or anti-cheat thresholds. Wherever a number is needed for the rules to be complete, it is marked **`[C2]`** (to be calibrated in Phase C2 — Scoring) or **`[C3]`** (to be set in Phase C3 — Trust & Anti-Cheat) and given a *placeholder* value. Placeholders are product sanity bounds, **not medical recommendations**.

---

## 0. How to read this document

- `MUST`, `MUST NOT`, `SHOULD`, `MAY` follow RFC 2119.
- Rules are numbered `R-<area>-<n>` so the engine, tests and UI copy can reference them.
- Acceptance criteria are numbered `AC-<area>-<n>` and written as Given / When / Then.
- Decisions taken in this document are logged in `DECISION_LOG.md` as `CD-xxx`. Questions that need the Founder are listed in §14 as `OD-xx` (Open Decision).
- **Assumption** = believed but not verified. **Finding** = verified, with a source. The two are labelled explicitly.
- **Mode names (D-037):** Par Challenge = internal `PERSONAL_GOAL_RACE` / rule prefix `PGR`; Consistency Challenge = `CONSISTENCY` / `CON`; Crew Goal = `CREW_GOAL` / `CREW`. Identifiers are unchanged.
- Challenge decisions use the `CD-` prefix so they don't collide with product decisions (`D-`), open questions (`OQ-`) and risks (`RK-`) in `docs/product/`. Challenge open decisions use `OD-`.

### 0.1 Alignment with product governance (`docs/product/`, read 2026-11-24)

| Product item | Status there | How this spec complies |
|---|---|---|
| D-011 — no competitive calorie restriction or rapid weight-loss mechanics | Approved | R-SAFE-1..3; nutrition excluded from v1 challenges (CD-003). |
| OQ-001 → **D-017** — nutrition and competition | Approved | Nutrition data never counts toward any competitive score; no nutrition challenges (CD-003). Nutrition logging consistency may earn only personal, non-competitive XP, which never appears in challenge views or leaderboards (R-XP-6). |
| OQ-002 → **D-018** — Cross-Sport Challenges and Crews in core scope | Approved scope, validation required | Mechanics (scoring, calibration, Crew size, durations) stay **Proposed** until validated jointly with Growth (`COMPETITIVE_ANALYSIS.md` §4). |
| OQ-003 → **D-019** — HealthKit and Health Connect in v1 | Approved, feasibility pending (E) | `DEVICE:*` rules apply in v1 alongside `MANUAL`. Device data is **not** treated as fraud-proof (C3). |
| D-008 / R-003 — health & nutrition private by default | Approved | §10.10 visibility table; opt-in sharing only. |
| RK-001 (owner C1) — mechanics reward under-eating / rapid loss | Open | Mitigated by R-SAFE-1..3 and CD-003. Ready for governance re-assessment. |
| RK-005 — Crews UGC / harassment | Open | Dispute rate limits, moderation path (R-DISP-2, R-DISP-6); full design in C3. |
| RK-009 / Apple 5.3 — prize-based challenges | Open | No real money or prizes (P9, CD-004). |
| RK-011 (owner C) — baseline sandbagging | Open | C1 locks targets/baselines at window start, with no mid-challenge changes (R-LOCK-2), plus bounds and transparency. Calibration period and anomaly checks are designed in C2/C3 (§15.1). |
| D-027 — minimum age 16+; RK-022 | Approved / Open | §5.5 stricter defaults for 16–17 (R-MIN-1..8) as RK-022 mitigation; consent gate §5.2 item 7. |
| D-025 — global regions | Approved | §12 adds region regimes, RTL and fasting-period notes; legal review via RK-020. |
| Growth finding — perceived fairness of cross-sport scoring is the top untested risk | Reported by G | User-facing rules are written so they can be read aloud in interviews (§7.7, §8.7, §9.7); testable hypotheses are in `COMPETITIVE_ANALYSIS.md` §4. |

---

## 1. Design principles (normative)

| # | Principle | Consequence in the rules |
|---|---|---|
| P1 | **Compare goal achievement and consistency, never biological performance across sports.** | No pace, speed, heart-rate, calories-burned or body-composition metric is ever ranked. Each participant is measured against *their own* target. |
| P2 | **More is not better beyond the goal.** | Every counted quantity is bounded: per-day counting caps, per-week day caps, completion capped at 100 %. Exceeding the target never improves rank. |
| P3 | **Rest is part of the plan.** | Consistency targets cannot exceed 6 days per week. There is no streak-loss mechanic. |
| P4 | **Flexible, non-punitive participation.** | Pause for illness/injury/life; health withdrawal without loss; leaving is neutral. No public "loser" states. |
| P5 | **Transparency.** | Every participant can see the rule version, every other participant's metric and target, and an explanation of how the result was computed. |
| P6 | **Privacy by default.** | Crew sees progress *against the goal*, not raw health data. Nutrition and body data are never visible to others and never competitive. |
| P7 | **Determinism and versioning.** | Same inputs + same rule version ⇒ same result. A running challenge never changes rules underneath its participants. |
| P8 | **Trust-based first.** | v1 challenges are private, Crew-scoped and accept self-reported data. No public or "verified" leaderboard exists in v1. |
| P9 | **No money.** | No entry fees, stakes, pots, cash prizes or paid boosts in v1 (CD-004). |

---

## 2. Domain glossary

| Term | Definition |
|---|---|
| **Crew** | A persistent private group of users (intended size 3–8). Challenges in v1 belong to exactly one Crew. |
| **Challenge** | A time-boxed competition or cooperative goal inside a Crew, created from a Template, pinned to a Rule Version. |
| **Mode** | One of `PERSONAL_GOAL_RACE`, `CONSISTENCY`, `CREW_GOAL`. |
| **Template** | A pre-configured, validated combination of mode, duration options, allowed metrics and defaults. In v1 users create challenges only from templates. |
| **Participant** | A user's membership in one challenge, with their own state, metric choice, target, time zone and pauses. |
| **Metric** | What is counted (e.g. `ACTIVE_MINUTES`). See §4. |
| **Personal Target** | The participant's own goal in their chosen metric, set within bounds, locked at window start. |
| **Qualifying-Day Rule** | (Consistency / Crew Goal) The participant's own definition of an "active day", e.g. "≥ 20 active minutes". |
| **Participant Time Zone (PTZ)** | IANA time zone captured when the participant joins; locked for the challenge. |
| **Reference Time Zone (RTZ)** | Creator's time zone at creation; used only for display, invitation expiry and the late-join cutoff. |
| **Challenge Day** | A calendar day in the participant's PTZ, numbered `1..D_i` within their window. |
| **Participant Window** | `[first counted day 00:00 PTZ, end_date + 1 day 00:00 PTZ)`. Activities count only if they start inside it. |
| **Contribution** | The amount an activity adds to a participant's progress *after* attribution, de-duplication and caps. |
| **Pause** | Challenge days the participant excludes from their own evaluation (illness, injury, life). |
| **Grace Period** | Time after the last window ends during which delayed syncs and corrections are still accepted. |
| **Dispute Window** | Time after provisional results during which participants may flag entries. |
| **Rule / Scoring / Template Version** | Immutable identifiers of the rules, formulas and template a challenge was created with. |

---

## 3. Challenge categories and templates

### 3.1 Categories (v1)

| Category | In v1 | Notes |
|---|---|---|
| **Movement** | ✅ | Active minutes, sessions, steps, distance. |
| **Habit / Consistency** | ✅ | Qualifying active days per week. |
| **Nutrition** | ❌ **Not in v1** | Nutrition tracking stays a personal feature. No nutrition metric can be a challenge objective in v1 (CD-003). Resolved by D-017: no nutrition challenges; logging consistency may earn personal XP only (R-XP-6). |
| **Body / Weight** | ❌ **Never** | Weight, BMI, body fat, calorie deficit and "rapid loss" are permanently prohibited as objectives (R-SAFE-1). |

### 3.2 Template catalogue (v1)

Templates are data, not code. Each has `template_id`, `template_version`, mode, allowed durations, allowed metrics, defaults and bounds.

| Template ID | Mode | Durations (days) | Allowed metrics | Default |
|---|---|---|---|---|
| `pgr.move_your_way` | Par Challenge | 7, 14, 21, 28 | Any metric in §4.1 except `QUALIFYING_DAYS` (each participant picks their own) | 14 days |
| `pgr.minutes_only` | Par Challenge | 7, 14, 21, 28 | `ACTIVE_MINUTES` only | 14 days |
| `cons.active_days` | Consistency | 14, 21, 28, 42 | Qualifying-day rule on any metric | 28 days, 3 days/week |
| `crew.active_days_together` | Crew Goal | 14, 21, 28 | `QUALIFYING_DAYS` (each member's own rule) | 28 days |
| `crew.minutes_together` | Crew Goal | 7, 14, 21, 28 | `ACTIVE_MINUTES` | 14 days |

- **R-TPL-1** Durations are whole days. The allowed set is per template; global bounds are 7 ≤ D ≤ 42 `[C2]`.
- **R-TPL-2** Custom (template-less) challenges are **not** supported in v1 (CD-010), so every live configuration has been checked in advance.
- **R-TPL-3** Templates are versioned. Changing a template creates a new `template_version`; existing challenges keep theirs.

---

## 4. Metric catalogue (v1)

### 4.1 Allowed metrics

| Metric | Unit | Source of truth | Attribution | Notes |
|---|---|---|---|---|
| `ACTIVE_MINUTES` | minutes | Sum of **workout session durations** (any activity type), overlaps merged `[C3]` | Session start time | Device "exercise minutes" rings are *not* used in v1, to avoid double counting with sessions (CD-012). |
| `SESSIONS` | count | Workout sessions with duration ≥ 10 min `[C2]` | Session start time | Sport-agnostic; suits strength, Pilates, yoga. |
| `STEPS` | steps | Daily step total from one declared source per participant | Calendar date in PTZ | Daily aggregate. |
| `DISTANCE_WALK_RUN` | km | Walk/run/hike sessions | Session start time | |
| `DISTANCE_CYCLE` | km | Cycling sessions (indoor only if distance reported) | Session start time | |
| `DISTANCE_SWIM` | km | Swim sessions | Session start time | |
| `QUALIFYING_DAYS` | days | Derived: days on which the participant's qualifying-day rule is met | Challenge day | Consistency and Crew Goal only. |

### 4.2 Permanently excluded from competition

`ACTIVE_ENERGY` (calories burned: a device estimate that scales with body mass and rewards volume), `CALORIES_CONSUMED`, any macro, `BODY_WEIGHT`, `BMI`, `BODY_FAT`, pace, speed, power, VO₂max, heart-rate zones, elevation. Rationale: they measure biological performance (P1), are unreliable estimates, or create unhealthy incentives (R-SAFE-1..3).

### 4.3 Metric choice rules

- **R-MET-1** In cross-sport templates each participant chooses **one** metric for the whole challenge and cannot mix metrics.
- **R-MET-2** Metric choice is editable until the participant's target lock (R-LOCK-1) and immutable afterwards.
- **R-MET-3** A participant's chosen metric and target are visible to all participants of that challenge (P5, CD-008).
- **R-MET-4** For `STEPS`, the participant declares one data source (phone *or* watch) at join; only that source counts `[C3]`.

---

## 5. Creation, eligibility, invitations and participation

### 5.1 Creation

| Field | Required | Validation |
|---|---|---|
| `crew_id` | ✅ | Creator is an active Crew member. |
| `template_id` | ✅ | Template active and allowed in the creator's region (regions: D-025). |
| `name` | ✅ | 3–40 characters; passes content moderation; no URLs. |
| `start_date` | ✅ | Calendar date, **≥ tomorrow** and ≤ 30 days ahead in RTZ (CD-006: no same-day start). |
| `duration_days` | ✅ | In the template's allowed set. |
| `late_join_allowed` | ✅ | Boolean, default `true`. |
| `max_participants` | ✅ | 2 ≤ n ≤ 10 `[C2]`, default = Crew size (OD-02). |
| Crew Goal only: `pledge_per_member_per_week` | ✅ | §9.2. |
| Consistency only: `default_weekly_target_days` | optional | 1–6; a suggestion only — each participant picks their own. |

- **R-CRE-1** Any active Crew member may create a challenge (OD-01).
- **R-CRE-2** The creator is automatically enrolled as a participant in `JOINED` and may leave like anyone else.
- **R-CRE-3** On publish the challenge is pinned to `rules_version`, `scoring_version` and `template_version` (R-VER-1).
- **R-CRE-4** A Crew may have at most 3 challenges in `SCHEDULED`/`ACTIVE` at once; a user may be in at most 3 concurrent challenges `[C2]` (OD-03).
- **R-CRE-5** RTZ = creator's time zone at creation. RTZ is **never** used to attribute a participant's activities.

### 5.2 Eligibility

A user may join if **all** of the following hold:

1. Active member of the challenge's Crew.
2. Is **16 or older** (D-027). Users aged 16–17 get the stricter defaults in §5.5 (CD-023).
3. Has accepted the pinned rule-version summary (one tap at join).
4. Has granted the data permissions needed for the chosen metric, *or* chooses manual entry.
5. Is below the concurrent-challenge limit (R-CRE-4).
6. Is not `REMOVED` from, and has never `LEFT`, this challenge (R-LEAVE-3).
7. Has every consent their region requires for sharing health-derived progress with other users. For 16–17-year-olds this may include guardian consent where local law requires it (`consent_status = SATISFIED`, determined by E/legal per region — RK-022). This is the **progress-sharing** consent. It is **never** the Fuel / food-logging purpose (`SENSITIVE_DATA_PROCESSING`), and no nutrition consent is needed to join (D-017, D-072). The in-app sharing acknowledgement is taken at setup (§5.4 step 5, A-09), not at join.

### 5.3 Invitations

- **R-INV-1** Publishing creates an invitation for every active Crew member except the creator.
- **R-INV-2** Users who join the Crew later are invited automatically while the challenge is joinable.
- **R-INV-3** Invitation states: `PENDING → ACCEPTED | DECLINED | EXPIRED | REVOKED`.
  - `EXPIRED` when the challenge stops being joinable (start, if no late join; otherwise the late-join cutoff).
  - `REVOKED` when the user leaves the Crew or the challenge is cancelled.
- **R-INV-4** `DECLINED` is not final: the user may still accept while joinable. Declining only stops reminders.
- **R-INV-5** At most 2 reminders per invitation `[C2]`, never between 21:00 and 08:00 in the recipient's local time. No guilt-based copy (§13).

### 5.4 Joining and personal setup

Accepting creates the participant in `JOINED`. Setup:

| Step | Mode | Content |
|---|---|---|
| 1 | All | Confirm time zone (PTZ, pre-filled from device). |
| 2 | PGR, Consistency | Choose metric (cross-sport templates). |
| 3 | PGR | Review the **system-derived par** (D-035): choose the unit, optionally declare a comeback. No typed target. Consistency: set Qualifying-Day Rule + Weekly Target Days. Crew Goal (`QUALIFYING_DAYS`): set Qualifying-Day Rule. |
| 4 | PGR | Declare planned active days per week (2–7, CD-027), used for the daily counting cap (§7.4). |
| 5 | All | Acknowledge the rule summary and **what the Crew will see** (this is the explicit data-sharing consent, §12). |

Setup complete ⇒ `READY`.

- **R-JOIN-1 (D-035)** PGR targets are system-derived: `T_i = par_week_i × D_i / 7`, where par is computed from the participant's own history, a starter par, or a comeback par per `PAR_BASELINE_PROPOSAL.md` (values `[C2]`). Participants choose the unit and may declare a comeback; they cannot type a target.
- **R-JOIN-2 (D-035)** Hard bounds (§7.2) still clamp par. Sandbagging countermeasures are the par floor, change band, starter-par limits and anomaly handling (`PAR_BASELINE_PROPOSAL.md` §3–4), plus transparency (R-MET-3). This replaces the earlier "participant may choose a target below the suggestion" rule; its accessibility purpose is now served by the comeback par.
- **R-JOIN-3** A participant still `JOINED` (setup incomplete) when their window would start does not start. They may complete setup as a late joiner until the late-join cutoff, then become `EXPIRED` (one reminder at most, no penalty).

---

### 5.5 Participants aged 16–17 (Proposed, RK-022 mitigation)

These defaults apply while the user is under 18 **on the participant's join date**. They stay in force for that challenge even if the user turns 18 during it (same lock principle as R-LOCK-1) and stop applying from the next challenge.

| ID | Rule | Rationale |
|---|---|---|
| R-MIN-1 | Join only by **direct invitation** to a Crew. No public or searchable discovery of Crews, challenges or profiles that contain a 16–17-year-old, now or in any future discovery feature. | Contact by strangers is the main social risk for minors. |
| R-MIN-2 | **Opt-in sharing is locked off.** The activity list (§10.10) and Crew Goal individual contribution are never shown to others, and the user cannot turn them on. Only progress %, rank, outcome and the transparency markers (`STARTER`, `COMEBACK`, `LATE_JOIN`, `DISPUTED`, `STEPPED_BACK`; never `SELF_CONFIRMED`, R-MIN-5) are shown to others. Par, unit, metric, weekly target, pause count and late-join day are not (D-069). | Data minimisation for minors' special-category data. |
| R-MIN-3 | **Lower competitive upper bounds:** PGR upper target bounds × 0.75 `[C2]`; Consistency `w_i` and Crew Goal `p` max **5 days per week**; Crew Goal per-member cap `c` = 1.25 `[C2]`. These are product limits on what counts, **not medical guidance**. | Counted competitive volume stays conservative for adolescents. |
| R-MIN-4 | **No nutrition XP or badges visible anywhere**, including to the user in challenge contexts. Recommend to E/B: Fuel for 16–17 without calorie targets or deficit framing (RK-022 note). | D-017; eating-disorder risk peaks in adolescence. |
| R-MIN-5 | **Disputes involving a minor:** flags on a 16–17-year-old's activity are shown only to the flagged user, not to the creator, and the flagger's identity is not revealed to them. A minor may receive at most 3 flags per challenge `[C3]`; further flags go to platform moderation. | Protects against pile-on and harassment. |
| R-MIN-6 | **Notifications:** no challenge notifications 21:00–09:00 PTZ, and at most 1 challenge notification per day. | Sleep and school; avoids pressure. |
| R-MIN-7 | A 16–17-year-old **cannot create** a challenge whose other participants are all adults they are not already in a Crew with. In v1 Crews are invite-only, so in practice this only restricts future features. | Prevents use as a contact vector. |
| R-MIN-8 | The age band is derived from the date of birth at the signup age gate (E). The challenge engine stores only `age_band ∈ {MINOR_16_17, ADULT}` per participant, never the date of birth. | Data minimisation. |

Open for legal review (RK-022, RK-020): whether any target region requires guardian consent for 16–17-year-olds to share health-derived progress (KVKK, Gulf PDPLs, some US state laws). If so, the eligibility gate in §5.2 item 7 blocks joining until consent is recorded.

## 6. Time model

### 6.1 Start, end and windows

- **R-TIME-1** `end_date = start_date + D − 1`.
- **R-TIME-2** Each participant is evaluated in **their own PTZ**. An on-time participant's window is `[start_date 00:00 PTZ, end_date + 1 00:00 PTZ)`, so every on-time participant gets exactly `D` local calendar days regardless of time zone (CD-005).
- **R-TIME-3** PTZ is captured at join and **locked**. Travel does not change it. An activity is attributed to the challenge day containing its start instant converted to PTZ.
- **R-TIME-4** DST: challenge days are calendar days; a 23- or 25-hour day is still one day.
- **R-TIME-5** An activity that starts before the window does **not** count, even if it ends inside. One that starts inside and ends after counts fully. Activities spanning local midnight are attributed entirely to their start day, without splitting (CD-013).
- **R-TIME-6** The challenge enters `ACTIVE` at the earliest participant window start and `GRACE` when the latest participant window ends.

### 6.2 Grace period

- **R-GRACE-1** Grace lasts **48 h** `[C3]` after the latest participant window ends.
- **R-GRACE-2** During grace the engine accepts device syncs, manual entries, edits and deletions **for activities whose start instant is inside the participant's window**.
- **R-GRACE-3** Manual entries remain subject to the backdating limit (R-ACT-3).
- **R-GRACE-4** At grace end the contribution set is **snapshotted**. Later changes to the personal activity log do not affect this challenge (except R-DISP-5).

### 6.3 Late joining

- **R-LATE-1** If `late_join_allowed`, users may join until the **late-join cutoff** = end of challenge day `ceil(0.25 × D)` in RTZ `[C2]`. D=7 → day 2; D=14 → day 4; D=28 → day 7.
- **R-LATE-2** A late joiner's window starts at **00:00 PTZ of the day after they complete setup** (CD-007). Activities on the join day do not count. This stops someone joining right after a big session and setting a target they have already met.
- **R-LATE-3** Late joiners' targets are set for **their own window length** `D_i`; suggestions and caps scale to `D_i`. Comparison is on completion rate. Whether shorter windows are neutral is a **hypothesis** to be tested in C2 simulations.
- **R-LATE-4** Late joiners show a factual "joined day k" marker.

---

## 7. Mode 1 — Par Challenge (internal ID `PERSONAL_GOAL_RACE`, rule prefix `PGR`)

### 7.1 Concept

Each participant gets a system-derived weekly **par** in their own unit (D-035). Everyone works toward **100 % of their own par**. The board ranks completion percentage, capped at 100 %. A walker (steps), a Pilates practitioner (sessions), a runner (km) and a lifter (active minutes) can share one race.

> **What this is not:** it does not claim that 100 % of a walking goal equals 100 % of a running goal physiologically. It claims only that each person achieved what they committed to (P1). Note also OD-14: "Race" suggests speed, which is not rewarded.

### 7.2 Inputs

| Input | Type | Validation |
|---|---|---|
| `metric` | enum §4.1 except `QUALIFYING_DAYS` | Allowed by template. |
| `target_total` (`T_i`) | positive number in metric unit | Bounds below × window length. |
| `planned_active_days_per_week` (`a_i`) | int **2–7** `[C2]` (CD-027) | Used only for the daily counting cap. |
| `ptz` | IANA tz | Valid zone. |

**Hard target bounds (placeholders `[C2]`):**

| Metric | Min | Max |
|---|---|---|
| `ACTIVE_MINUTES` | 5 /day avg | 90 /day avg |
| `SESSIONS` | 1 /week | 6 /week |
| `STEPS` | 1,000 /day avg | 20,000 /day avg |
| `DISTANCE_WALK_RUN` | 0.5 km /day avg | 15 km /day avg |
| `DISTANCE_CYCLE` | 1 km /day avg | 50 km /day avg |
| `DISTANCE_SWIM` | 0.1 km /day avg | 3 km /day avg |

`min_total = min × D_i` (per-week bounds × `D_i/7`), rounded up to unit precision; `max_total` analogous, rounded down. Upper bounds keep the *competitive* objective out of high-volume territory (P2). They are not medical limits: people may train more, it just doesn't count.

### 7.3 Validations

- **V-PGR-1** `T_i` within bounds; rounded to unit precision (minutes 1, steps 100, km 0.1, sessions 1).
- **V-PGR-2** Metric allowed by template.
- **V-PGR-3** Edits after lock are rejected with `TARGET_LOCKED`.
- **V-PGR-4** `a_i ∈ [2,7]` (CD-027). The score ceiling is the same for every `a_i`, because completion is capped and there is no time tiebreak. `a_i` changes only how concentrated activity may be: the minimum number of active days needed to reach 100 % in D days is `D × a_i / (7 × 1.5)` (a=2 → 2.67 of 14 days; a=7 → 9.33). `a_i = 1` would let a whole week's par count in one day, so it is excluded.

### 7.4 Counting rules

- **R-PGR-1 (daily counting cap).** On each challenge day the counted contribution is at most
  `cap_day_i = min( m × T_i × 7 / (D_i × a_i), ceiling_metric )`
  with **`m = 2.0` (D-038)**, never more than **75 % of the weekly par per day** (D-038 as amended by D-042 → at least 2 active days per weekly par; count units: `max(1, min(⌈m·par/a⌉, ⌈0.75·par⌉, par − 1))` sessions for par ≥ 2 — never the whole weekly par on one day (CD-033); par 1 ⇒ 1), and absolute ceilings `[C2]` (placeholders: 180 active min, 4 sessions, 35,000 steps, 30 km walk/run, 120 km cycle, 6 km swim).
  - *Why `a_i`:* counterexample found while drafting. With a cap based on `T_i / D` alone, a "weekend warrior" doing 2 × 75 min per week toward a 150 min/week goal would be capped at ~32 min/day (`1.5 × 150/7`) and could **never** reach 100 %. Scaling by planned active days fixes this (CD-014). Residual risk: a participant may declare `a_i = 1` to raise their own cap. That only increases how much one day can count, never beyond the ceiling, and C2 will quantify it.
  - **Count units** (`SESSIONS`): `cap_day = max(1, ceil(m × T_i × 7 / (D_i × a_i)))` whole sessions, because a fractional session cap cannot be explained and can drop below one session (counterexample in `PAR_BASELINE_PROPOSAL.md` §5.1, CD-026).
  - User-facing cap values are rounded down to display precision, and the join screen shows the resulting daily cap next to the `a_i` choice.
  - Excess above the cap is shown to the participant only ("counted 75 of 92 min today").
- **R-PGR-2 (completion).** `progress_i = min(1, Σ counted_i / T_i_eff)` where `T_i_eff` accounts for pauses (R-PAUSE-3). Placeholder formula; final form `[C2]`.
- **R-PGR-3** The goal is **met** when `progress_i = 1`. Tracking continues but rank cannot change.

### 7.5 Outputs

| Output | Visibility |
|---|---|
| `progress_i` (0–100 %) | Crew |
| `goal_met` + `goal_met_on_day` | Crew |
| Rank (standard competition ranking, ties shared) | Crew |
| Counted vs uncounted amount per day | Participant only |
| Paused-days count | Crew (count only, never reason) |

### 7.6 Ranking and ties

- **R-PGR-4** Rank by `progress_i` descending, compared at 0.01 % precision (round half-up to 4 decimals of the fraction).
- **R-PGR-5** Equal values share a rank using **standard competition ranking** ("1, 1, 3") (CD-009).
- **R-PGR-6** **No time-to-completion tiebreak.** Finishing earlier is not rewarded, because that would reward cramming (P2). Everyone at 100 % is a co-winner. Whether C2 introduces a *bounded* secondary criterion is OD-04.
- **R-PGR-7** Participants with zero counted contribution are shown as "no activity yet / no activity" and are **not ranked**. If fewer than 2 participants are rankable at finalization, there is no ranking (`NO_RESULT` for the challenge); individual `GOAL_MET` outcomes still stand.

### 7.7 User-facing rules (draft copy, to be localised)

1. Pick what you'll count (steps, minutes, sessions or distance). Your par for the challenge is set from your own recent activity.
2. Your goal locks when the challenge starts for you.
3. Everyone is ranked by how much of *their own* goal they've completed. 100 % is the top, and going over doesn't move you up.
4. Each day counts only up to a limit based on your plan, so spreading activity out works better than one huge day.
5. Feeling unwell or injured? Pause days. Your goal shrinks to match.
6. Everyone who reaches 100 % shares first place.

### 7.8 Edge cases (resolved)

| # | Case | Resolution |
|---|---|---|
| E-PGR-1 | Participant reaches 100 % on day 2 | Allowed. Within daily caps this implies a small target, which the Crew can see. No early-finish bonus. |
| E-PGR-2 | Changes metric after start | Rejected (R-MET-2). |
| E-PGR-3 | Identical progress | Shared rank (R-PGR-5). |
| E-PGR-4 | Everyone at 100 % | Everyone rank 1. Valid. |
| E-PGR-5 | Nobody logs anything | No ranking; challenge finalises `NO_RESULT` (R-PGR-7). |
| E-PGR-6 | Only one participant still active | Continues; no ranking if < 2 rankable (R-PGR-7). |
| E-PGR-7 | Day-1 session syncs on day 3 | Counted on day 1, subject to day-1 cap. |
| E-PGR-8 | Device revises a daily steps total | Latest value before grace end wins (idempotent upsert keyed by source + date) `[C3]`. |
| E-PGR-9 | Swim session for a walk/run distance metric | Not counted. |
| E-PGR-10 | Late joiner with 21 of 28 days | Target, bounds and caps use 21 days; compared on completion %. |
| E-PGR-11 | Target at the minimum bound | Allowed; visible to the Crew. Anti-gaming in C3. |
| E-PGR-12 | `SESSIONS` metric with two sessions on one day | Both count, up to the daily cap. |

### 7.9 User stories

- **US-PGR-1** As a beginner walker, I want a steps goal that fits me, so I can compete with my runner friend without being outmatched on distance.
- **US-PGR-2** As an experienced runner, I accept that the race is about hitting my goal, not being fastest, and I want that to be clear up front.
- **US-PGR-3** As a strength-training enthusiast, I want to count sessions so that short, heavy workouts aren't penalised by a minutes metric.
- **US-PGR-4** As any participant, I want to see why a day was only partially counted.

### 7.10 Acceptance criteria

- **AC-PGR-01** Given `STEPS`, `D_i = 14`, when the target is 7,000 total, then the API rejects with `TARGET_OUT_OF_BOUNDS` (min 14,000).
- **AC-PGR-02** Given the window has started, when the participant edits target or metric, then the API rejects with `TARGET_LOCKED` and nothing is persisted.
- **AC-PGR-03** Given `T = 150 min`, `D_i = 7`, `a_i = 2`, `m = 1.5`, when 120 min are logged on day 1, then `cap_day = min(1.5 × 150 × 7 / (7 × 2), 180) = 112.5`, so 112.5 min are counted and 7.5 min are shown as uncounted to the participant only.
- **AC-PGR-04** Given two participants reach 100 % on different days, then both are rank 1 and the next participant is rank 3.
- **AC-PGR-05** Given a participant exceeds their goal by 40 %, then displayed progress is 100 % and rank equals that of a participant at exactly 100 %.
- **AC-PGR-06** Given a session from 23:50 PTZ on day 3 to 00:40 on day 4, then 50 min are attributed to day 3.
- **AC-PGR-07** Given a session starting 23:30 PTZ the day before `start_date`, then it contributes 0.
- **AC-PGR-08** Given a late joiner completes setup on day 2 at 10:00 PTZ, then day-2 activities contribute 0 and day-3 activities count.
- **AC-PGR-09** Given identical inputs and versions, two independent recalculations produce identical results.
- **AC-PGR-10** Given exactly one participant has counted contribution > 0 at finalization, then no ranking is produced.

---

## 8. Mode 2 — Consistency Challenge

### 8.1 Concept

Each participant defines what an **active day** means for them (a qualifying-day rule) and how many active days per week they aim for (1–6). The score is how reliably they hit that weekly number. Extra days don't count, so rest days are never a disadvantage.

### 8.2 Inputs

> **D-039 (approved, supersedes the user-chosen threshold and days below):** the qualifying threshold and weekly days are **system-derived** ("days-par", `SCORING_SPEC.md` §5): threshold = 1 session or `0.8 × par / a`; `w_i` = floor of the median weekly qualifying days of the last 4 weeks, floor 0.8 × 13-week median (CD-030, provisional), clamped 1–6, at most 1 day down vs the previous challenge unless comeback. The participant chooses only the unit. Rows marked ~~struck~~ are superseded.

| Input | Validation (placeholders `[C2]`) |
|---|---|
| `qualifying_rule.metric` | `ACTIVE_MINUTES`, `SESSIONS`, `STEPS`, or any `DISTANCE_*` |
| ~~`qualifying_rule.threshold`~~ | ~~Active min 10–90; sessions = 1 (fixed); steps 2,000–15,000; walk/run 1–10 km; cycle 3–40 km; swim 0.2–2 km~~ → system-derived (D-039) |
| ~~`weekly_target_days` (`w_i`)~~ | ~~user-chosen~~ → system-derived days-par, still 1–6 (D-039, CD-015) |
| `ptz` | Valid IANA tz |

### 8.3 Validations

- **V-CON-1** Threshold and `w_i` are computed at join and immutable after lock (D-039).
- **V-CON-2** `w_i ∈ [1,6]`.
- **V-CON-3** Template durations are multiples of 7 (14, 21, 28, 42). Partial weeks arise only from late joining and pauses (R-CON-3).

### 8.4 Counting rules

- **R-CON-1 (challenge weeks).** Weeks are **participant-window-relative**, not calendar weeks: week 1 = the participant's challenge days 1–7, and so on. The last week may be partial for late joiners.
- **R-CON-2 (qualifying day).** A day qualifies if the sum of that day's activities in the chosen metric meets the threshold. Several activities can combine (two 10-min walks meet a 20-min rule). A day qualifies at most once.
- **R-CON-3 (required days).** For week `k`: `available_k` = days of that week inside the window and not paused; `required_k = floor(w_i × available_k / 7 + 0.5)` (round half-up), minimum 0. Example: `w = 4`, 3 available days → `floor(2.214) = 2`.
- **R-CON-4 (credited days).** `credited_k = min(qualifying_k, required_k)`. Extra qualifying days are shown ("+2 extra active days") and earn no score.
- **R-CON-5 (consistency rate).** `consistency_i = Σ credited_k / Σ required_k`. If `Σ required_k = 0` the participant is `NOT_RANKABLE`. Placeholder formula `[C2]`.
- **R-CON-6 (no streak penalty).** No streak that "breaks". The UI MAY show "weeks on target" as a positive count and MUST NOT show broken-streak or loss messaging (§13).
- **R-CON-7 (qualifying days on paused days).** Activity on a paused day does not create a qualifying day (keeps pause neutral, R-PAUSE-3).

### 8.5 Outputs

| Output | Visibility |
|---|---|
| `consistency_i` (%) | Crew |
| Weeks on target `x / K` | Crew |
| Qualifying rule (metric + threshold) and `w_i` | Crew |
| Per-day qualifying calendar | Participant; Crew sees per-week ✓/✗ only (OD-08) |
| Rank (shared ties) | Crew |

### 8.6 Ranking and ties

- **R-CON-8** Rank by `consistency_i` descending (0.01 % precision), standard competition ranking. Ties will be frequent and are shared; no secondary tiebreak in v1 (OD-04). R-PGR-7's "fewer than 2 rankable ⇒ no ranking" applies.

### 8.7 User-facing rules (draft)

1. Pick what you'll count. We set what an active day means for you, and how many you aim for each week, from your own recent weeks.
2. Your weekly number is never more than 6. Rest is part of the plan.
3. Each week you hit your number, you're on target. Extra days are good for you but don't add points.
4. Pausing removes days from your week, and your weekly number shrinks to match.
5. Your score is the share of your required active days that you hit.

### 8.8 Edge cases (resolved)

| # | Case | Resolution |
|---|---|---|
| E-CON-1 | `w = 6` with threshold at max | Allowed; scores no higher than `w = 3` at 100 %. |
| E-CON-2 | Week fully paused | `required_k = 0`; excluded from the denominator. |
| E-CON-3 | Activity at 23:55 on day 7, synced next morning | Counts for day 7 (start-time attribution). |
| E-CON-4 | Two 8-min sessions vs 15-min threshold | 16 ≥ 15 → qualifies. |
| E-CON-5 | Steps from two devices | Only the declared source counts (R-MET-4). |
| E-CON-6 | Late joiner | Their week 1 starts at their window start; last week partial. |
| E-CON-7 | Rounding gives `required_k = 0` (1 available day, `w = 3`: `floor(0.93) = 0`) | That day is free. Documented and accepted. |
| E-CON-8 | Everyone `w = 1` and at 100 % | Valid; co-winners. Low targets are visible. |

### 8.9 User stories

- **US-CON-1** As a Pilates practitioner with 3 classes a week, I want a challenge that rewards showing up, not volume.
- **US-CON-2** As someone with a demanding job, I want rest days to never cost me.
- **US-CON-3** As a participant who got sick, I want to pause without "losing my streak".

### 8.10 Acceptance criteria

- **AC-CON-01** Given `w_i = 7`, then the API rejects with `WEEKLY_TARGET_OUT_OF_BOUNDS`.
- **AC-CON-02** Given `w = 3` and 5 qualifying days in week 1, then `credited_1 = 3` and "+2 extra active days" is shown to the participant.
- **AC-CON-03** Given `w = 4` and 3 non-paused days in a week, then `required = 2`.
- **AC-CON-04** Given a fully paused week, then it contributes 0 to numerator and denominator.
- **AC-CON-05** Given a 20 active-min threshold and sessions of 12 and 9 min on one day, then the day qualifies.
- **AC-CON-06** Given a missed week, then no "streak lost" / "failed" wording is rendered (copy test, §13).
- **AC-CON-07** Given D = 28 for an on-time participant, then exactly 4 weeks of 7 PTZ days are evaluated.
- **AC-CON-08** Given a paused day with a 60-min session, then that day is not qualifying.

---

## 9. Mode 3 — Crew Goal

### 9.1 Concept

Cooperative mode: the Crew works toward one shared total. There is **no individual ranking**. The outcome is "reached" or "not reached (x %)". Cross-sport fairness comes from either a sport-agnostic metric (`QUALIFYING_DAYS`, each member's own rule) or `ACTIVE_MINUTES` with per-member caps, so that one high-volume member cannot carry the group.

### 9.2 Inputs

| Input | Validation |
|---|---|
| `metric` | `QUALIFYING_DAYS` or `ACTIVE_MINUTES` (template-defined) |
| `pledge_per_member_per_week` (`p`) | `QUALIFYING_DAYS`: 1–6; `ACTIVE_MINUTES`: 30–420 `[C2]` |
| Member's qualifying-day rule | As §8.2 (for `QUALIFYING_DAYS`) |

**Crew target:** `G = Σ_i p × D_i_eff / 7` over participants who reach `ACTIVE`, where `D_i_eff` = window days minus paused days (for members who left: days up to leaving, R-CREW-2).
Example: 5 on-time members, `p = 3` days, `D = 28` ⇒ `G = 5 × 3 × 4 = 60` active days.

### 9.3 Validations

- **V-CREW-1** `p` within bounds; set by creator; immutable once `ACTIVE`.
- **V-CREW-2** At least 2 participants `READY` at start, else automatic cancellation (R-CANC-3).

### 9.4 Counting rules

- **R-CREW-1 (per-member cap).** A member's counted contribution is at most `c × p × D_i_eff / 7`, with `c = 1.5` `[C2]`. For `QUALIFYING_DAYS`, also at most **6 per member per week**. For `ACTIVE_MINUTES`, the per-day ceiling from R-PGR-1 also applies. No single member can supply more than 1.5× their share, so one person cannot carry the goal and over-training doesn't help.
- **R-CREW-2 (dynamic target).** `G` is recomputed when membership or pauses change. A late joiner adds their share; a pause removes the paused share; a member who leaves or withdraws removes **the share for their remaining days**, while their counted contributions so far **remain** (CD-016). Leaving never makes the goal harder for those who stay.
- **R-CREW-3 (progress).** `crew_progress = min(1, Σ counted / G)`; if `G = 0`, outcome `NO_RESULT`.
- **R-CREW-4 (reaching early).** If `crew_progress` hits 1 before the end, the challenge stays `ACTIVE`, shows "Goal reached on day k" and runs to the end date. The final outcome uses end-of-grace values. A late joiner can raise `G` and revert the banner; the 25 % late-join cutoff limits how often (E-CREW-4).

### 9.5 Outputs

| Output | Visibility |
|---|---|
| `crew_progress`, `G` | Crew |
| Outcome `REACHED` / `NOT_REACHED` / `NO_RESULT` | Crew |
| Each member's status (participating / paused / stepped back / left) | Crew |
| Member's own contribution amount and share | **Member only by default** (CD-017, OD-09) |
| "Counted up to cap" notice | Member only |

### 9.6 Ties

Not applicable (no ranking).

### 9.7 User-facing rules (draft)

1. The Crew shares one goal. Everyone pledges the same number of active days (or minutes) per week.
2. Each person counts up to 1.5× their share, so reaching the goal takes the whole Crew and nobody has to overdo it.
3. If someone pauses or leaves, the goal shrinks to match. Nobody is penalised for taking care of themselves.
4. Your individual contribution is private unless you choose to share it.

### 9.8 Edge cases (resolved)

| # | Case | Resolution |
|---|---|---|
| E-CREW-1 | One member contributes 3× their share | Counted up to `c × share`; excess shown only to them. |
| E-CREW-2 | 3 of 5 members leave on day 10 | `G` reduced by their remaining-day shares; their contributions remain. |
| E-CREW-3 | All members leave | If counted contributions exist → finalise with `NO_RESULT`, else cancel (R-CANC-4). |
| E-CREW-4 | Late joiner pushes progress from 100 % to 92 % | Allowed; banner reverts. |
| E-CREW-5 | Member deletes account mid-challenge | Treated as leave; contributions kept as an **anonymous aggregate** with no link to the person (OD-10, legal check). |
| E-CREW-6 | Mixed qualifying rules (2,000 steps vs 45-min run) | Intended: each member's own definition of an active day. |
| E-CREW-7 | Exactly 2 members, one inactive all challenge | Max reachable = (1.5 × share) / (2 × share) = 75 % → `NOT_REACHED`. Intended: a Crew Goal needs the Crew. Displayed neutrally. |

### 9.9 User stories

- **US-CREW-1** As a Crew organiser, I want a goal we reach together, so beginners feel they help rather than drag down a ranking.
- **US-CREW-2** As a beginner, I don't want others to see that I contributed less.
- **US-CREW-3** As a very active member, I want my effort to help, and I understand it's capped.

### 9.10 Acceptance criteria

- **AC-CREW-01** Given 4 on-time members, `p = 3` days, `D = 14`, then `G = 24`.
- **AC-CREW-02** Given a member with 10 qualifying days in 14 (6 in week 1, 4 in week 2) and `p = 3`, then counted = `min(6 + 4, 1.5 × 3 × 2) = 9`.
- **AC-CREW-03** Given a member of a 14-day goal leaves after day 7 with 4 counted days, then `G` decreases by `3 × 7/7 = 3` and the 4 days remain counted.
- **AC-CREW-04** Given the Crew board, then no member sees another's contribution amount unless that member opted in.
- **AC-CREW-05** Given progress reaches 100 % on day 9, then the challenge remains `ACTIVE` and the outcome is evaluated after grace.
- **AC-CREW-06** No individual rank, "MVP" or top-contributor badge is computed or displayed.

---

## 10. Cross-mode rules

### 10.1 Goal locking

- **R-LOCK-1** Metric, target, qualifying rule, weekly target, planned active days and PTZ lock at **the participant's window start** (on-time: `start_date 00:00 PTZ`; late: R-LATE-2).
- **R-LOCK-2** After lock, the only adjustments are **pauses** (§10.2) and **health withdrawal** (§10.3). No raising or lowering of targets (CD-018). Mid-challenge target edits are the easiest manipulation vector and would make the ranking meaningless. Pauses keep the per-day requirement unchanged, so they are neutral to completion rate.
- **R-LOCK-3** Crew Goal `p` locks when the challenge becomes `ACTIVE`.

### 10.2 Rest days and pauses

Rest days are built in: PGR has no daily requirement (only caps); Consistency caps the weekly target at 6; Crew Goal caps at 6 qualifying days per member-week.

- **R-PAUSE-1** A participant may pause **today (only if nothing has been counted today) or future days**. No retroactive pausing (CD-019), which would let users erase their weak days.
- **R-PAUSE-2** Total paused days ≤ `floor(0.3 × D_i)` `[C2]` (14 days → 4; 28 → 8). Future pause days can be cancelled.
- **R-PAUSE-3** Effects: PGR `T_i_eff = T_i × (D_i − paused_i) / D_i` (the daily cap keeps using `T_i / D_i` so it is unaffected); Consistency reduces `available_k`; Crew Goal reduces `D_i_eff`. Activity on paused days **does not count** in any mode.
- **R-PAUSE-4** No reason required. The Crew sees only "paused" and a count. A reason, if entered, is private free text, never stored as a health category (P6).
- **R-PAUSE-5** Pauses are available in all modes and never presented negatively.

### 10.3 Health withdrawal

- **R-HW-1** At any time before `PROVISIONAL`, a participant may choose **health withdrawal**, for example when they need more than the pause limit.
- **R-HW-2** Effect: `WITHDRAWN_HEALTH`; removed from ranking; shown neutrally as "stepped back"; in Crew Goal treated like leaving (R-CREW-2). No loss, no negative XP, no "did not finish".
- **R-HW-3** The UI shows a non-diagnostic message suggesting a professional when appropriate; no medical claims (R-SAFE-5).
- **R-HW-4** The system cannot verify the reason and does not try; health withdrawal is functionally identical to leaving except for its neutral label and copy.

### 10.4 Leaving

- **R-LEAVE-1** A participant may leave at any time before `PROVISIONAL`.
- **R-LEAVE-2** Effect: `LEFT`; removed from ranking and from that challenge's achievements; PGR/Consistency progress hidden from the board; Crew Goal contributions remain (CD-016).
- **R-LEAVE-3** No rejoining after leaving (prevents reset-and-retarget). Read-only view remains.
- **R-LEAVE-4** Leaving the Crew leaves all its non-final challenges.

### 10.5 Removal

- **R-REM-1** Before start, the creator may remove a participant (`REMOVED`).
- **R-REM-2** After start, removal only via platform moderation (ToS). The creator cannot remove someone mid-challenge, for instance to get rid of the leader.

### 10.6 Cancellation

- **R-CANC-1** Creator may cancel any time in `DRAFT` / `SCHEDULED`.
- **R-CANC-2** In `ACTIVE`, the creator may cancel only within **24 h** of `ACTIVE` starting (setup mistakes). After that, the challenge runs to the end.
- **R-CANC-3** Automatic cancellation at start if < **2** participants are `READY` (`INSUFFICIENT_PARTICIPANTS`).
- **R-CANC-4** Automatic cancellation in `ACTIVE` if no participant remains active and no contribution has been counted (`NO_PARTICIPANTS`); otherwise run to the end and finalise.
- **R-CANC-5** Platform may cancel/void for integrity or safety before `FINAL`; after `FINAL` see R-FIN-5.
- **R-CANC-6** Cancelled challenges produce no ranking and no challenge achievements. Activity-level XP already earned is unaffected (§11).

### 10.7 Activities: entry, editing, deletion

- **R-ACT-1** Each activity carries `source` (`MANUAL` / `DEVICE:<provider>`), `source_id`, `start`, `end`, `type`, values, `created_at`, `updated_at`. Trust levels (self-reported / device-sourced / verified / flagged) are defined in C3. **All v1 challenges accept self-reported and device-sourced data** (P8).
- **R-ACT-2** One activity counts in every concurrent challenge it is eligible for; activities are not "spent" (CD-020).
- **R-ACT-3** Manual entries may be backdated at most **48 h** `[C3]` relative to `created_at`, and never before the participant's window start.
- **R-ACT-4** Edits and deletions during `ACTIVE` and `GRACE` trigger recomputation of affected days.
- **R-ACT-5** After grace, the snapshot is final for the challenge (R-GRACE-4).
- **R-ACT-6** Manual entry rate limits `[C3]`.
- **R-ACT-7** Overlapping or duplicate activities (same run from watch and phone) are merged per C3 before counting.

### 10.8 Completion and finalization

- **R-FIN-1** At grace end the engine computes **provisional results** (`PROVISIONAL`).
- **R-FIN-2** Dispute window: **72 h** `[C3]` after provisional results.
- **R-FIN-3** At dispute-window end with no open disputes, results become `FINAL`. With open disputes, finalization waits for resolution, but at most **7 days** after provisional; then it finalises with "disputed" markers.
- **R-FIN-4** Final results are immutable and versioned (`result_version = 1`).
- **R-FIN-5** Post-final correction only by platform integrity action: a new `result_version = n + 1` with a reason code, and participants are notified. Granted achievements are revoked only for confirmed fraud (C3).
- **R-FIN-6** Finalization is idempotent.

**Outcomes:**

| Mode | Values |
|---|---|
| PGR | `GOAL_MET`, `GOAL_PARTIAL(progress)`, `NO_ACTIVITY` |
| Consistency | `ON_TARGET` (100 %), `PARTIAL(consistency)`, `NO_ACTIVITY`, `NOT_RANKABLE` |
| Crew Goal (crew level) | `REACHED`, `NOT_REACHED(progress)`, `NO_RESULT` |
| Any (participant, unranked) | `LEFT`, `WITHDRAWN_HEALTH`, `REMOVED`, `EXPIRED` |

### 10.9 Disputes (lifecycle only; policy in C3)

- **R-DISP-1** Any `ACTIVE`/`PAUSED`/`FINISHED` participant may flag another participant's **activity contribution** or **target**, from `ACTIVE` until dispute-window end, with a reason (`IMPLAUSIBLE`, `DUPLICATE`, `WRONG_TYPE`, `OTHER`) and optional note.
- **R-DISP-2** Max 5 flags per user per challenge `[C3]`. A flag is visible to the flagged participant and the creator. Flagger identity is shown to the flagged participant (OD-11).
- **R-DISP-3** States: `OPEN → OWNER_RESPONDED → RESOLVED_{WITHDRAWN_BY_OWNER | KEPT_BY_OWNER | DISMISSED_BY_FLAGGER | EXPIRED}`.
- **R-DISP-4** v1 private challenges have **no third-party adjudication**. The owner may remove/edit the activity, or keep it with a response. Kept-but-disputed items carry a neutral "disputed" marker in results.
- **R-DISP-5** An owner may remove a disputed activity during the dispute window even after the grace snapshot. This is the only post-grace change and triggers recomputation.
- **R-DISP-6** Platform moderation handles abuse (flag harassment, ToS) separately.

### 10.10 Data visibility

| Data | Self | Crew (same challenge) | Crew (not in challenge) | Public |
|---|---|---|---|---|
| Display name, avatar | ✅ | ✅ | ✅ | ❌ |
| Metric, target / rule, `w_i`, `p` | ✅ | ✅ | ❌ | ❌ |
| Progress %, rank, outcome | ✅ | ✅ | Final outcome only (OD-12) | ❌ |
| Paused-days count | ✅ | ✅ | ❌ | ❌ |
| Pause reason | ✅ | ❌ | ❌ | ❌ |
| Activity list (type, time, amount) | ✅ | Opt-in, default off | ❌ | ❌ |
| Location, routes, heart rate, calories burned | ✅ | ❌ | ❌ | ❌ |
| Nutrition, weight, body measurements | ✅ | ❌ **never** | ❌ | ❌ |
| Crew Goal individual contribution | ✅ | Opt-in, default off | ❌ | ❌ |
| Counted vs uncounted detail | ✅ | ❌ | ❌ | ❌ |
| Dispute flags | Involved parties + creator | ❌ | ❌ | ❌ |

- **R-VIS-1** No public leaderboards in v1 (P8). Any future public or verified board requires C3 integrations first.

### 10.11 Rule versioning

- **R-VER-1** Each challenge stores `rules_version`, `scoring_version`, `template_version` at publish; they never change for that challenge.
- **R-VER-2** Semver: MAJOR = different outcomes for identical inputs; MINOR = new options not affecting existing configurations; PATCH = clarifications/bug fixes with identical documented outputs.
- **R-VER-3** If a bug produces results that contradict the documented rule in a running challenge, a PATCH that *restores the documented rule* is applied, the engine recalculates, the change is recorded and participants are notified. This is the only case where a running challenge's computation changes.
- **R-VER-4** Participants can open "How this challenge is scored" showing the pinned version's user-facing rules.
- **R-VER-5** All historical scoring versions must remain executable for recalculation (C4).

---

## 11. XP, leaderboard and achievements — separation contract (detail in C2)

- **R-XP-1** **XP** is a personal, append-only ledger. It may reward healthy behaviours (logging, goal completion, participation).
- **R-XP-2** XP, level or history **MUST NOT** influence any rank, bound, cap or challenge result. No XP multipliers or boosts.
- **R-XP-3** **Leaderboards** are per-challenge only and derived solely from that challenge's progress/consistency values.
- **R-XP-4** **Achievements** have explicit criteria and MUST NOT be awarded for volume beyond goal, weight change, calorie deficits, or unbroken daily streaks without rest.
- **R-XP-5 (D-048, CD-036)** **Behaviour XP** (active days, nutrition logging, any future per-day source) is capped at 50 per day, so unlimited exercise cannot produce unlimited XP. Challenge XP (finished, par met / on target, Crew Goal reached) is not subject to the daily cap; it is bounded per challenge (≤ 60) and by the 3-concurrent-challenge limit (R-CRE-4). The UI never shows XP the user does not receive.
- **R-XP-6** Nutrition-logging XP and badges (D-017) are personal only. They MUST NOT appear in any challenge view, leaderboard, Crew board or result screen, and MUST NOT affect any challenge computation. No mechanic may reward excessive or obsessive logging.

---

## 12. Safety and compliance

| ID | Rule |
|---|---|
| R-SAFE-1 | No objective, metric, achievement or XP source based on body weight, BMI, body fat, calorie intake, calorie deficit, or rate of weight change. |
| R-SAFE-2 | All competitive quantities are bounded (caps, ≤ 6 required days/week, completion ≤ 100 %). |
| R-SAFE-3 | Calories burned are never competitive. |
| R-SAFE-4 | Pause and health withdrawal are always available and non-punitive. |
| R-SAFE-5 | No medical claims. Suggestions are labelled "based on your recent activity", not health advice. |
| R-SAFE-6 | Before the first challenge join, a short "listen to your body; consult a professional if unsure" notice. |
| R-SAFE-7 | No real-money stakes, prizes or paid advantages (CD-004). |

**Apple / platform considerations.** Guideline numbers are cited from prior knowledge and were **not re-verified** in this phase. Check them against the current App Review Guidelines before submission.

- **Health data (5.1.3 + HealthKit terms):** no advertising use or sale of HealthKit data; no HealthKit data in iCloud; showing health-derived progress to *other users* requires explicit, specific, revocable consent → §5.4 step 5.
- **Medical claims (1.4.1):** suggestions and copy must not promise health outcomes.
- **Physical harm (1.4):** must not encourage risky activity → caps, ≤ 6 days/week, pauses.
- **Contests (5.3):** if prizes are ever introduced: official rules, sponsor disclosure, Apple-not-a-sponsor statement; real-money gaming has separate requirements. Out of scope (CD-004).
- **Minors:** minimum age 16 (D-027). 16–17 defaults in §5.5. Apple age rating and Google Play target-audience declarations must reflect 16+ users and the social features (E1 compliance matrix).
- **Account deletion (5.1.1(v)):** must work mid-challenge (E-CREW-5).
- **Turkey — KVKK / EU — GDPR:** health data is special-category data needing explicit consent; the same consent screen must satisfy both. Legal review required (OD-10).
- **Regions (D-025): Turkey, Europe, Americas, Arab countries.** Additional regimes to review: US state health-data laws (e.g. Washington My Health My Data Act), Gulf data-protection laws (e.g. Saudi PDPL, UAE PDPL), Brazil LGPD. Named from prior knowledge, **not verified** in this phase; legal review required (RK-020).
- **Localisation:** user-facing rules (§7.7, §8.7, §9.7) must work in Arabic (RTL), including numerals and percent formatting. Because challenge weeks are participant-relative (R-CON-1), regions with Friday–Saturday weekends need no special week logic.
- **Ramadan and other fasting periods:** no rule change. Pauses (§10.2) cover reduced activity, templates must not schedule food-related prompts, and suggestions must not penalise a fasting-month dip in history (handled by the par floor in `PAR_BASELINE_PROPOSAL.md`).

---

## 13. Gamification copy rules (anti-manipulation)

- **R-COPY-1** No loss framing ("you broke your streak", "you failed", "your Crew is disappointed").
- **R-COPY-2** No notifications that shame inactivity or compare a user negatively to a named person.
- **R-COPY-3** No notifications 21:00–08:00 PTZ; no countdown pressure on rest days.
- **R-COPY-4** Pause and step-back actions are as visible as "keep going"; no dark patterns.
- **R-COPY-5** Every result screen links to "How was this calculated?" (R-VER-4).

---

## 14. Open decisions for the Founder

| ID | Question | Proposed default | Why it matters |
|---|---|---|---|
| ~~OD-01~~ | **D-033:** any member creates | — | — |
| ~~OD-02~~ | **D-033:** cap 10 | — | — |
| ~~OD-03~~ | **D-033:** 3 per user / 3 per Crew | — | — |
| ~~OD-04~~ | **D-033:** co-winners in v1; evaluated in C2 (`SCORING_SIMULATIONS.md`) | — | — |
| ~~OD-05~~ | Resolved by **D-017** (2026-11-24) | — | — |
| ~~OD-06~~ | Resolved by **D-027**: 16+ (2026-11-24); 16–17 defaults in §5.5 | — | — |
| ~~OD-07~~ | Resolved by **D-025**: TR, Europe, Americas, Arab countries | — | — |
| ~~OD-08~~ | **D-033:** weekly only | — | — |
| ~~OD-09~~ | **D-033:** private, opt-in | — | — |
| ~~OD-10~~ | **D-033:** anonymous aggregate, subject to legal check | — | — |
| ~~OD-11~~ | **D-033:** flagger visible | — | — |
| ~~OD-12~~ | **D-033:** final outcome only | — | — |
| ~~OD-13~~ | **D-033:** 25 % | — | — |
| ~~OD-14~~ | **D-033:** rename; Brand proposes wording. Internal ID `PERSONAL_GOAL_RACE` unchanged | — | — |
| ~~OD-15~~ | **D-034 / D-041:** 100 % cap; E3 arms 100 % vs 110 % (120 % dropped) | — | — |
| ~~OD-16~~ | **D-035:** par is system-derived (R-JOIN-1/2) | — | — |

---

## 15. Known limitations (stated, not hidden)

1. **Self-set targets can be set low.** Bounds, transparency and suggestions mitigate but do not prevent it. A pure completion-rate race is only as fair as its targets. C2 may add bounded difficulty weighting; C3 adds detection.
2. **"Fair" is a design intent, not a validated property.** No simulation or user research has been run yet.
3. **Locked PTZ** can misattribute days for travellers.
4. **Start-day attribution** of cross-midnight sessions can push one day over its cap.
5. **Co-winner ties** will be common, especially in Consistency.
6. **Crew Goal caps** can make very motivated members feel extra effort "doesn't count".
7. **Self-reported data** makes all v1 results trust-based; device data is not fraud-proof either (C3).
8. **Declared `a_i`** in PGR is self-reported and can be chosen to loosen one's own daily cap (bounded by absolute ceilings).
9. **All numeric bounds are placeholders** until C2 calibration.

### 15.1 Handover to C2/C3 — baseline sandbagging (RK-011)

C1 already fixes: (a) targets and baselines lock at window start and cannot be changed mid-challenge (R-LOCK-2); (b) hard bounds; (c) visibility of every target to the Crew; (d) late joiners cannot count their join day (R-LATE-2). C2/C3 must still design: a **calibration period** (how many days of history before a suggestion counts as a baseline, and what "starting point" mode uses meanwhile), **baseline-change limits between challenges** (e.g. a baseline cannot drop faster than X % per period without a pause/health reason), and **anomaly checks** (targets far below one's own recent history; a pattern of low activity before a challenge followed by a spike). None of these are specified here. A first parameter proposal (Proposed, C2 placeholders) is in `PAR_BASELINE_PROPOSAL.md`.
