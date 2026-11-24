# Product Requirements Document — Project Next

- **Maintainer:** Founder (drafting support: governance session)
- **Document status:** Draft. Only items marked `Approved` are binding.
- **Last updated:** 2026-11-24 (Founder Decision Resolution v1.0 applied)

> This PRD contains only Founder-stated decisions and clearly labelled proposals. No user research has been conducted yet; audience statements are assumptions.

## 1. Product summary

| Item | Status | Source |
|---|---|---|
| Challenge-first fitness and nutrition platform | Approved | D-001 |
| Independent product; nothing from legacy BI carried over | Approved | D-020 |
| Target platforms: iOS and Android | Approved | D-002 |
| Cross-Sport Challenges and Crews in core scope | Approved scope / validation required | D-018 |

| Positioning: "The Fair Race" — compete against your own baseline (par) | Approved (delegated) | D-031 |
| Working name: Evenfield (provisional, pending trademark clearance) | Approved (provisional) | D-032 |

Target users and problem statement: `Proposed` draft in [../design/brand/BRAND_STRATEGY.md](../design/brand/BRAND_STRATEGY.md) §3–4. Audience assumptions not yet validated by interviews.

## 2. Core navigation

| Tab | Purpose (draft wording, to be approved) | Status |
|---|---|---|
| Home | Personal overview and entry point to active challenges | Approved (tab exists); purpose `Proposed` |
| Arena | Challenges (Par Challenge, Consistency Challenge, Crew Goal) and Crews (D-043) | Approved (tab exists); purpose `Proposed` |
| Track | Workout and activity logging: manual + HealthKit / Health Connect | Approved (tab exists); purpose `Proposed` |
| Fuel | Personal nutrition logging: calories and macros; never competitive | Approved (tab exists); purpose `Proposed` |
| Profile | Account, privacy, consents, health connections and settings | Approved (tab exists); purpose `Proposed` |

Source: D-006.

## 3. Initial public release (v1) requirements

| ID | Requirement | Status | Source | Owner |
|---|---|---|---|---|
| R-001 | Calorie tracking (free tier) | Approved | D-007, D-021 | E/B |
| R-002 | Macro tracking (free tier; macro set `Proposed`: protein, carbohydrate, fat) | Approved | D-007, D-021 | E/B |
| R-003 | Health and nutrition data private by default | Approved | D-008, D-017 | E/B |
| R-004 | Apple App Store compliance throughout development | Approved | D-009 | All |
| R-005 | No competitive calorie restriction or rapid weight-loss mechanics | Approved | D-011, D-017 | C/B |
| R-006 | No legacy BI brand, positioning, UI/UX, island/coin/decoration mechanics, workflows, database, Firebase architecture, user data or app identity | Approved | D-020 | All |
| R-007 | Cross-Sport Challenges | Approved scope / validation required | D-018 | C/G |
| R-008 | Crews | Approved scope / validation required | D-018 | C/E/G |
| R-009 | Nutrition data never counts toward competitive leaderboard scores (calories, macros, weight, deficit, nutrition goals) | Approved | D-017 | C/E |
| R-010 | Nutrition logging consistency MAY earn personal, non-competitive XP/badges; no competitive advantage; no mechanics that push excessive or obsessive logging | Approved | D-017 | C/B |
| R-011 | Apple HealthKit integration: steps, workouts, activity duration, distance, source metadata | Approved for v1 / feasibility required | D-019 | E |
| R-012 | Android Health Connect integration: same data types | Approved for v1 / feasibility required | D-019 | E |
| R-013 | Manual activity logging | Approved | D-019 | E/B |
| R-014 | Device-sourced data is not treated as automatically fraud-proof | Approved | D-019 | C/E |
| R-015 | Free tier includes core calorie, macro, activity and challenge participation features | Approved | D-021 | G/E/B |
| R-016 | Private Beta is free | Approved | D-021 | G |
| R-020 | Challenge rules per CHALLENGE_RULES rules-1.1.0 (completion capped at 100 %; par system-derived) | Approved (delegated) | D-033–D-035 | C/E |
| R-021 | Optional personal calorie/macro target for adults only: off by default, neutral display, safe minimum bound, no deficit framing | Approved (delegated) | D-043 | E/B/C |
| R-022 | No free-text chat in Crews in v1 | Approved (delegated) | D-043 | C/E/B |
| R-023 | Account deletion ≤ 3 taps from Profile with a disclosed 30-day recovery window and data export offer | Approved (delegated) | D-043, AC-004 | E/B |
| R-018 | Minimum user age 16+, enforced by age gate | Approved | D-027 | E/C |
| R-019 | Target regions: TR, Europe, Americas, Arab countries; Arabic RTL support | Approved | D-025 | All |
| R-017 | Premium tier contents and price | `TBD` — price hypotheses TRY 79.90 / 99.90 / 129.90 per month under test | D-021, OQ-006 | G |

Further requirements (onboarding, accounts, notifications, food database): `TBD`.

## 4. Technical constraints

| Item | Status | Source |
|---|---|---|
| Mobile client: Flutter | Approved | D-003 |
| Backend: FastAPI | Approved | D-004 |
| Database: PostgreSQL | Approved | D-005 |
| New repository, new architecture, new database; no legacy Firebase backend | Approved | D-020 |
| Reuse of any standalone legacy code component needs technical review + Founder approval | Approved | D-020 |

Proposed architecture: [../engineering/ARCHITECTURE.md](../engineering/ARCHITECTURE.md). - Auth provider: `Proposed` first-party auth, [ADR-0006](../engineering/ADR/0006-authentication-approach.md) — Founder decision at Phase 2 gate.
- Food data source: `Proposed` layered model, [FOOD_DATA_SOURCES.md](../engineering/FOOD_DATA_SOURCES.md).
- Hosting, analytics: `TBD` (owner: E1).

## 5. Out of scope for v1 / prohibited

| Item | Type | Source |
|---|---|---|
| Competitive calorie restriction; calorie-deficit or weight leaderboards | Prohibited | D-011, D-017 |
| Rapid weight-loss mechanics | Prohibited | D-011, D-017 |
| Mechanics that encourage excessive/obsessive logging | Prohibited | D-017 |
| Anything from legacy BI (see R-006) | Prohibited | D-020 |
| Dietitian panel | Out of v1 | D-020 |
| Live GPS routes | Not required for v1 | D-019 |
| Standalone smartwatch apps | Not required for v1 | D-019 |
| Real-money or prize challenges | Prohibited pending Founder + legal review | RK-009 |

## 6. Success metrics

`TBD`. Do not add targets without a stated basis.

## 7. Open questions

See `DECISION_LOG.md` → Open questions (OQ-006 final price; OQ-009 trademark clearance).
