# "How Par Works" — Explainer Copy Draft (B1 refinement)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · copy draft, not final
- **Date:** 2026-11-24 (rev. 2, aligned with CHALLENGE_RULES §7 and PAR_BASELINE_PROPOSAL)
- **Depends on:** D-031 (positioning A), D-033 (rename; "race" removed from UI copy), D-034 (100 % cap), D-035 (system-derived par), RK-011, D-018, D-027 (16+)
- **Rules sources:** [../../challenge/CHALLENGE_RULES.md](../../challenge/CHALLENGE_RULES.md) §7 (Personal Goal Race, P2, R-PGR-1/2) · [../../challenge/PAR_BASELINE_PROPOSAL.md](../../challenge/PAR_BASELINE_PROPOSAL.md)
- **Related:** [BRAND_STRATEGY.md](BRAND_STRATEGY.md) §8, §11

> **Ownership.** This file defines *how we talk about* par, not *how par is calculated*. Challenge Engine (C) owns the rules; when they differ, the rules win and this copy changes (governance ruling under D-015, 2026-11-24).
> Numbers in `[C2]` brackets are C's **Proposed placeholders** until C2 calibration. They are not final and must not be shown as "Approved".
> The brand name is written `{Brand}` until OQ-009 is resolved. The term "par" works with any shortlisted name.

## 1. Copy principles

1. **One sentence first, maths second.** Users get the idea in one line; the formula is one tap away.
2. **Never promise perfect fairness.** Say "designed to be fair", not "100 % fair". Never claim that 100 % of a walking goal equals 100 % of a running goal physically (CHALLENGE_RULES §7.1).
3. **More is not better beyond par (P2).** The primary copy never praises volume above 100 %. Reaching par is the win.
4. **Activity only.** Par never involves food, calories, body weight or body shape (D-011/R-005, D-017, D-008).
5. **Par is computed from history, not typed in.** This follows PAR_BASELINE_PROPOSAL (OD-16, Proposed). If OD-16 is rejected, §3.2 and §3.7 must change.

## 2. Core definitions

| Term | Definition (user-facing) |
|---|---|
| **Par** | Your weekly standard for a challenge, worked out from your own recent activity. |
| **Par score** | How much of your par you've reached in this challenge, up to 100 %. |
| **On par** | You've reached 100 %: your own standard. |
| **Starter par** | A starting standard you pick when we don't know your activity yet. |
| **Comeback par** | A par based only on your last few weeks, for when you're returning from a break. |
| **Calibration** | The first 14 days `[C2]` (with at least 4 active days `[C2]`) when we learn your usual level. |

"Above par" is **not** a ranked state in the primary copy. It is used only in the OD-15 variant (§4).

## 3. Primary copy (current rule: score capped at 100 %, daily counting caps)

### 3.1 Onboarding: one card

> **Everyone aims for their own par.**
> Your par comes from your own recent activity, so a walker, a lifter and a runner can share the same challenge.
> [How it works] [Continue]

Alternative headline (to test): *"Reach your own standard. That's the win."*

### 3.2 "How it works" sheet

> **How par works**
> 1. **We work out your par.** It's based on your last 4 weeks `[C2]` of activity. New here? Pick a starter par, and we'll learn your real level as you go.
> 2. **Workouts that match the challenge's rules count**, up to a daily limit. So one huge day can't decide the challenge.
> 3. **Reach 100 % of your par to share the top spot.** The board ranks how close everyone is to their own par, whatever the sport.
>
> **Why can't I just pick a low par?** Your par comes from what you've actually done. It's locked when the challenge starts and only updates between challenges.
>
> **Coming back from a break?** Choose *comeback* when you join, and your par will use only your recent weeks. No reason needed.
>
> [See an example]

### 3.3 Worked example (sheet, swipeable)

Values from PAR_BASELINE_PROPOSAL §5 (synthetic histories, `[C2]`):

> **Ana** walks. Par: 39,300 steps a week. Challenge week: 44,000 → **100 %**, on par.
> **Mert** runs. Par: 23.0 km a week. Challenge week: 25.3 km → **100 %**, on par.
> **Deniz** lifts. Par: 3 sessions a week. Challenge week: 3 → **100 %**, on par.
> **Selin** does Pilates and walks. Par: 150 active minutes a week. Challenge week: 120 → **80 %**.
> Ana, Mert and Deniz reached their own standard, so they share first place. Selin is 4th, 30 minutes short of her par. Different sports, same challenge.

*(Values: PAR_BASELINE_PROPOSAL §5, synthetic script output `[C2]`. This is a constructed illustration, not data on how often ties happen.)*

**Brand note on ties.** Under the 100 % cap the board behaves more like "did you reach your par?" than a race (C's own observation, OD-04). The copy leans into that: "share the top spot", "on par". If ties feel flat in E3, that is evidence for OD-14 (the word "race") and OD-15 (cap), not something copy should hide.

### 3.3a Join screen: planned active days and daily limit

The daily counting cap depends on the planned active days the user picks (R-PGR-1). Always show the resulting cap next to the choice:

> **How many days a week do you plan to be active?**
> ( 2 )  ( 3 )  ( 4 )  (**5**)  ( 6 )  ( 7 )
> With 5 active days, up to **15,700 steps a day** count in this challenge.
> *Pick what fits your normal week. Rest days are part of the plan.*

Examples from PAR_BASELINE_PROPOSAL §5.1 `[C2]`:

| Person | Par | Planned days | Daily limit shown |
|---|---|---|---|
| Ana | 39,300 steps/week | 5 | "up to 15,700 steps a day count" (a=7 → 11,200; a=2 → 29,400, where the 75 % limit applies) |
| Deniz | 3 sessions/week | 3 | "up to 2 sessions a day count" |
| Mert | 23.0 km/week | 4 | "up to 11.5 km a day count" |
| Selin | 150 min/week | 3 | "up to 100 minutes a day count" |

Values: C's script output for D-038 (m = 2.0) + D-042 (at most 75 % of weekly par per day); source SCORING_SPEC §8, PAR_BASELINE_PROPOSAL §5.1 `[C2]`. Copy rule: one day can never count the whole week's par, so "at least 2 active days always count" is a true statement and may be used. With a 2-session par, at most 1 session a day counts. The choice range is **2–7** days (floor a ≥ 2, CD-027 `Proposed`). Sessions are always whole numbers (CD-026): never show "0.9 sessions". Copy must not suggest picking fewer days to raise the daily limit.

### 3.4 Challenge detail: scoring line

> Scored on **par**: everyone aims for 100 % of their own standard. Daily limits apply. [How?]

### 3.5 Leaderboard row breakdown (tap a row)

> **Deniz · 100 % · On par**
> Par: 3 sessions/week · Counted: 3 sessions
> Counted: {counted_activities} · Not counted: {excluded_reason}
> *(Markers when they apply: "Starter par" · "Comeback" · "Joined day {k}")*

Behind par:

> **Can · 67 % of par**
> Par: 3 sessions/week · Counted: 2 sessions · {days_left} days left

The row never shows a raw percentage above 100 %. Activity over par is listed factually (e.g. "Logged: 44,000 steps") with no extra rank or praise (P2).

### 3.6 In-challenge nudges

| State | Copy |
|---|---|
| Behind | "{days_left} days left. {one_session} gets you to {next_pct} % of par." |
| On par | "You're on par. That's the top spot. Rest days count too." |
| Daily limit reached | "Today's count is full. Anything more won't count in this challenge, so rest up." |
| Calibrating | "Still learning your par. Train the way you usually do: no need to hold back or push extra." |

No nudge encourages training beyond par or beyond the daily limit.

### 3.7 Edge cases

| Case | Copy |
|---|---|
| No history yet | "We don't know your level yet. Pick a starter par: *Getting started*, *Sometimes active* or *Regularly active*. You can join challenges on it for up to 2 challenges or 28 days `[C3]`." |
| Starter par period ending | "From your next challenge, your par comes from your real activity." |
| Comeback declared | "Comeback par set. It uses your last few weeks only. You can choose comeback once every 90 days `[C3]`." |
| Par uses longer history (floor) | "Your par uses your longer history." *(neutral; never mention a "dip" or suspicion)* |
| Par changed after a challenge | "Your par is now {new_par}, based on your last 4 weeks `[C2]`. It applies to your next challenge." |
| Activity not counted | "This {activity_type} doesn't count in this challenge. This challenge counts {allowed_types}." |
| Activity on hold | "We couldn't confirm this workout yet, so it's on hold for this challenge. You can edit or confirm it. [Why?]" |
| Pause days | "Feeling unwell or injured, or life got in the way? Pause days. Your goal for this challenge shrinks to match. No reason needed." *(C user-facing rule, CHALLENGE_RULES §7; R-PAUSE-3)* |
| Late join | "You joined on day {k}. Your par is scaled to your days in the challenge." |

## 4. Variant for the E3 B arm: 110 % cap (D-041) — **NOT current rule**

> ⚠️ **Variant copy only.** Use only if the Founder picks a bounded cap under OD-15, or inside the E3 A/B test arm that tests it. Never ship it next to the primary copy.

| Surface | Variant copy |
|---|---|
| §3.2 step 3 | "**Highest par score wins**, up to 110 %. 108 % beats 104 %, whatever the sport." |
| §3.3 example | Ana 110 % (capped from 112 %) and Mert 110 % share 1st · Deniz 100 % (3rd) · Selin 80 % (4th) |
| §3.5 row | "**Ana · 112 % of par** · above par" |
| §3.6 above par | "{score} % of par. Above par counts up to 110 %." |
| Definition | **Above par:** you went past your own standard; it counts up to the cap. |

Brand note on the **110 % variant** (OD-15 → D-041, E3 test arm): the variant makes "par" feel more competitive and gives clearer winners. It also rewards up to 10 % extra volume, which pulls against P2. The copy in the variant deliberately avoids hype words ("crushing it", "setting the pace").

## 5. Words to avoid around par

"Handicap" (can read as ability-shaming), "easy mode", "cheat", "sandbagging", "suspicious", "weak", "beginner penalty", "push harder", "go beyond", any weight, body or food reference. Per D-033 (OD-14), "race" is not used in product UI because it suggests speed, which is not rewarded. Use "challenge". The brand-level metaphor ("The Fair Race", taglines) is a separate question; see MODE_NAMING.md §3.

## 6. Localization notes

- **Turkish:** decide in B3 whether to keep "par" as a loanword or use "kendi çıtan" (*your own bar*). Test both. Percentages: TR writes "%100".
- **Arabic (D-025):** do not transliterate "par" (it becomes "bar"). Use a native term such as "معيارك" (*your standard*), written natively by an Arabic copywriter. Mirror the example and leaderboard layouts for RTL; use the user's numeral preference (0–9 or ٠–٩). Comeback copy must also suit fasting months (PAR_BASELINE_PROPOSAL §3.2).
- **16–17-year-olds (D-027, R-MIN-*):** use the same par copy, but no nutrition XP or badge copy anywhere (R-MIN-4). Starter-par values may be clamped by R-MIN-3; the copy shows the value without commenting on age.

## 7. Values now supplied by C (Proposed, `[C2]` / `[C3]`)

| Placeholder | Value | Source |
|---|---|---|
| `{history_window}` | 28 days | PAR_BASELINE_PROPOSAL §1 |
| `{calibration_days}` | 14 days, ≥ 4 active days | §1 |
| Par lock | At window start; updated only between challenges | §1, R-LOCK-1/2 |
| Starter par | Yes; 3 levels; max 2 challenges / 28 days | §3.1 |
| Comeback | Once per 90 days; no reason asked | §3.2 |
| Score cap | 100 % (R-PGR-2) · 110 % variant tested as an E3 arm (D-041) | CHALLENGE_RULES §7, PAR_BASELINE_PROPOSAL §5, §8 |
| Daily caps | R-PGR-1; per-person examples in §3.3a; sessions whole numbers, `max(1, min(ceil(2.0 × par / a), ceil(0.75 × par), par − 1))`, and par 1 → 1 (D-042, CD-033; whole numbers CD-026) | PAR_BASELINE_PROPOSAL §5.1 |

Nothing further needed from C for this draft. Values remain `Proposed` until C2 calibration.
