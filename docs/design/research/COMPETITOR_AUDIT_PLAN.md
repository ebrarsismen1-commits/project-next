# Competitor Hands-on Audit Plan (B1 refinement → input for B3)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · plan only, nothing has been executed
- **Date:** 2026-11-24
- **Related:** [../brand/BRAND_STRATEGY.md](../brand/BRAND_STRATEGY.md) §2.3 · RK-010

## 1. Purpose

BRAND_STRATEGY §2.3 lists UX patterns that are still assumptions **[A]**. This audit turns them into recorded observations before B3 wireframes, using timed tasks on real devices. The goal is research, not copying: we record *patterns and problems*, never screen layouts to reproduce.

## 2. Approvals needed before running (via governance, D-015)

| Item | Why it needs approval |
|---|---|
| Creating free accounts on each competitor app | External account creation (Founder brief: "no external accounts without approval") |
| Any paid trial or subscription | Spending; trials auto-renew. **Default plan: free tiers only.** Paywalls are observed, never purchased. |
| A test Apple ID / Google account dedicated to research | External account; keeps the Founder's personal data out of competitor apps |

Until these are approved, only public material is used: App Store listings, help centers, official sites.

## 3. Scope

| App | Platform | Focus |
|---|---|---|
| Strava | iOS | Challenges, clubs, feed, subscription screen |
| Nike Run Club | iOS | Onboarding, guided-run voice, progress |
| Hevy | iOS | Set-logging speed, social privacy defaults |
| MyFitnessPal | iOS | Food search, barcode paywall, macro dashboard |
| YAZIO | iOS | Meal logging, portion UI, nutrition history |
| Stridekick | iOS | Challenge modes, invites |
| GymRats | iOS | Group point systems, check-in proof |
| FitHalo | iOS | Cross-sport unified score explanation |
| Montera | iOS (if available) | "Universal effort" score, leagues |

StepBet is **excluded** from hands-on testing (real-money wagering, 17+). Public listing review only.

## 4. Standard test tasks (timed, tap-counted)

| # | Task | Measures |
|---|---|---|
| T1 | Sign up and reach the home screen | Steps, permission requests (timing and honesty), forced data collection |
| T2 | Log a 30-minute Pilates session manually | Taps, time, whether non-GPS sports feel first-class |
| T3 | Log one barcode food + one searched food + "copy yesterday's breakfast" | Taps, time, paywall encounters |
| T4 | Create a challenge with 3 friends who do different sports | Steps, clarity of rules, invite flow |
| T5 | Find out *how* the score or winner is calculated | Seconds to find it; can a user explain it afterwards? |
| T6 | Make your profile and activities private | Default visibility, number of settings |
| T7 | Report or block another user | Findability (App Review 1.2) |
| T8 | Find and start account deletion (stop before confirming) | Findability (App Review 5.1.1(v)) |
| T9 | Open the subscription screen and read the terms | Price clarity, trial and renewal disclosure, dark patterns |

## 5. Rubric (1–5 per task, with evidence)

- **Speed:** taps and seconds against the best observed value.
- **Clarity:** could a first-time user predict the result?
- **Accessibility:** Dynamic Type at the largest accessibility size (no truncation or overlap), VoiceOver labels on primary actions, visible focus, colour not the only signal.
- **Privacy:** defaults for activity, nutrition and profile visibility.
- **Honesty (dark-pattern checklist):** pre-selected annual plans, hidden close buttons, confirm-shaming, fake urgency or countdowns, misleading "free" claims, deceptive social proof.
- **Inclusiveness:** does the least-fit or non-endurance user have a visible way to win?

## 6. Evidence rules

- Screenshots go to `docs/design/research/audit/<app>/`. They are for internal research only, never published or reused in our designs (copyright).
- No personal data in screenshots. Use the research account only; blur other users' names and avatars.
- Each finding records the app version, OS version, date and region. Pricing is regional.
- Findings are labelled `[Observed]`. Interpretations stay `[A]`.
- Output: `docs/design/research/COMPETITOR_AUDIT_FINDINGS.md`, one table per task across apps, plus "patterns to adopt / avoid / differentiate".

## 7. Effort estimate

About 1.5–2 hours per app × 9 apps on one iPhone, plus Android spot checks for Hevy, MyFitnessPal and Strava. This is an estimate, not a commitment.
