# "How Par Works" — Explainer Copy Draft (B1 refinement)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · copy draft, not final
- **Date:** 2026-11-24
- **Depends on:** OQ-008 (positioning A), OQ-002 (Cross-Sport Challenges / Crews), RK-011 and the C1 scoring rules (Challenge Engine owns *how* par is calculated)
- **Related:** [BRAND_STRATEGY.md](BRAND_STRATEGY.md) §8, §11

> **Ownership.** This file defines *how we talk about* par, not *how par is calculated*. Every `{placeholder}` must come from the Challenge Engine (C) workstream's approved rules. If C's rules differ from a sentence below, C wins and this copy changes.
> Brand name is written as `{Brand}` until OQ-009 is resolved. The term "par" works with any shortlisted name.

## 1. Copy principles

1. **One sentence first, maths second.** Users get the idea in one line; the formula is one tap away.
2. **Never promise perfect fairness.** We say "designed to be fair", not "100% fair".
3. **Activity only.** Par never involves food, calories, body weight or body shape (D-011/R-005, D-008).
4. **The par is earned from history, not typed in.** This copy assumes C adopts a history- or calibration-based par (RK-011). If C allows a self-declared par, §3 must change.

## 2. Core definitions

| Term | Definition (user-facing) |
|---|---|
| **Par** | Your personal standard for a challenge, based on your own recent activity. |
| **Par score** | How you did compared with your par. 100% = you hit your own standard. |
| **Above par** | You did more than your own standard. |
| **On par** | You matched it. |
| **Calibration** | The first {calibration_days} days, when we learn your usual level. |

## 3. Surfaces and copy

### 3.1 Onboarding: one card

> **Everyone races their own par.**
> Your par is set from your recent activity, so a walker and a lifter can race for the same win.
> [How it works] [Continue]

Alternative headline (to test): *"Win by beating your own standard."*

### 3.2 "How it works" sheet

> **How par works**
> 1. **We find your par.** It comes from your activity over the last {history_window}. New here? We learn it during your first {calibration_days} days.
> 2. **You race against it.** Every workout in the challenge counts towards your par score.
> 3. **Highest par score wins.** 120% beats 105%, whatever the sport.
>
> **Why can't I just set a low par?** Your par comes from what you've actually done, and it can't change during a race. That keeps it fair for everyone.
>
> [See an example]

### 3.3 Worked example (sheet, swipeable)

> **Ana** walks. Par: {example_par_walk}. This week: {example_actual_walk} → **{example_score_walk}%**
> **Deniz** lifts. Par: {example_par_strength}. This week: {example_actual_strength} → **{example_score_strength}%**
> Ana is ahead. Different sports, same race.

*(Example values come from C1; avoid examples where the beginner always wins or always loses.)*

### 3.4 Challenge detail: scoring line

> Scored on **par**: everyone is measured against their own standard. [How?]

### 3.5 Leaderboard row breakdown (tap a row)

> **Deniz · 112% of par**
> Par: {par_value} {unit}/week · Done: {actual_value} {unit}
> Counted: {counted_activities} · Not counted: {excluded_reason}

### 3.6 In-race nudges

| State | Copy |
|---|---|
| Behind | "{days_left} days left. {one_session} puts you back on par." |
| On par | "On par. Anything more is a bonus." |
| Above par | "{score}% of par. You're setting the pace." |
| Calibrating | "Still learning your par. Keep logging as usual: no need to hold back or overdo it." |

### 3.7 Edge cases

| Case | Copy |
|---|---|
| Not enough history | "We need a few more workouts to set your par. You'll join on a starter par of {starter_par} until then." *(only if C approves starter pars)* |
| Par changed after a race | "Your par is now {new_par}, based on your last {history_window}. It applies to your next race." |
| Activity not counted | "This {activity_type} doesn't count in this race. Its rules count {allowed_types}." |
| Suspected anomaly | "We couldn't verify this workout, so it's on hold for this race. [Why?]" *(tone: neutral, no accusation; mechanism owned by C1)* |

## 4. Words to avoid around par

"Handicap" (can read as ability-shaming), "easy mode", "cheat", "weak", "beginner penalty", any weight or body reference, any food reference.

## 5. Localization notes

- Turkish: decide in B3 whether to keep "par" as a loanword (recommended: the golf usage is known) or translate it as "kendi çıtan" (literally "your own bar"). Test both.
- Percentages: follow locale formatting (TR writes "%112").
- **Arabic (D-025):** do not transliterate "par" (it becomes "bar"). Use a native term such as "معيارك" (*your standard*), written natively by an Arabic copywriter; mirror the worked example and leaderboard layouts for RTL; use the user's numeral preference (Western Arabic 0–9 vs Eastern Arabic ٠–٩).
- **16+ (D-027):** examples use neutral names and activities; no body, weight or appearance references.

## 6. Open items for C1 (sent via governance)

`{calibration_days}`, `{history_window}`, par unit per activity type, mid-race par lock, starter par yes/no, anomaly handling, worked-example values.
