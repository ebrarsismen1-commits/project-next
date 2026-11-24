# Product Requirements Document — Project Next

- **Maintainer:** Founder (drafting support: governance session)
- **Document status:** Draft skeleton. Only items marked `Approved` are binding.
- **Last updated:** 2026-11-24

> This PRD currently contains only what the Founder's governance brief (2026-11-24) states. Every section marked `TBD` must be proposed by the owning workstream and approved by the Founder. No user research, market data or metrics have been collected yet; none are stated here.

## 1. Product summary

| Item | Status | Source |
|---|---|---|
| Challenge-first fitness and nutrition platform | Approved | D-001 |
| Target platforms: iOS and Android | Approved | D-002 |
| Proposed primary differentiators: Cross-Sport Challenges and Crews | **Open** — the brief calls them "proposed" | OQ-002 |

Target users, problem statement and positioning: `Proposed` draft in [../design/brand/BRAND_STRATEGY.md](../design/brand/BRAND_STRATEGY.md) §3–4 (owner: B1/G1). Pending OQ-008; audience assumptions not yet validated by interviews.

## 2. Core navigation

| Tab | Purpose (draft wording, to be approved) | Status |
|---|---|---|
| Home | Personal overview and entry point to active challenges | Approved (tab exists); purpose `Proposed` |
| Arena | Challenges and competition, incl. Cross-Sport Challenges | Approved (tab exists); purpose `Proposed` |
| Track | Workout and activity logging | Approved (tab exists); purpose `Proposed` |
| Fuel | Nutrition logging: calories and macros | Approved (tab exists); purpose `Proposed` |
| Profile | Account, Crews, privacy and settings | Approved (tab exists); purpose `Proposed` |

Source: D-006.

## 3. Initial public release (v1) requirements

| ID | Requirement | Status | Owner |
|---|---|---|---|
| R-001 | Calorie tracking | Approved | E/B |
| R-002 | Macro tracking (protein, carbohydrate, fat) | Approved (macro set `Proposed`) | E/B |
| R-003 | Health and nutrition data private by default | Approved | E/B |
| R-004 | Apple App Store compliance throughout development | Approved | All |
| R-005 | No competitive calorie restriction or rapid weight-loss mechanics | Approved | C/B |
| R-006 | No legacy BI branding or workflows | Approved (definition **Open**, OQ-004) | B |
| R-007 | Cross-Sport Challenges | **Open** (OQ-002) | C |
| R-008 | Crews | **Open** (OQ-002) | C/E |

Further requirements (onboarding, accounts, notifications, food database, wearable integrations, monetization): `TBD`.

## 4. Technical constraints

| Item | Status | Source |
|---|---|---|
| Mobile client: Flutter | Approved | D-003 |
| Backend: FastAPI | Approved | D-004 |
| Database: PostgreSQL | Approved | D-005 |

Hosting, authentication provider, food data source, analytics: `TBD` (owner: E1).

## 5. Out of scope / prohibited

- Competitive calorie restriction (e.g. "who eats least" challenges, calorie-deficit leaderboards). R-005
- Rapid weight-loss mechanics. R-005
- Legacy BI branding or workflows. R-006

## 6. Success metrics

`TBD`. Do not add targets without a stated basis.

## 7. Open questions

See `DECISION_LOG.md` → Open Questions.
