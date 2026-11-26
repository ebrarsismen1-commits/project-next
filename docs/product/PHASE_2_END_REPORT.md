# Phase 2 End Report — Architecture and design foundations

- **Prepared by:** Governance session
- **Date:** 2026-11-26
- **Status:** `Proposed`. Awaiting Founder decision (D-010). Phase 3 is **not** opened by this document.

## 1. Summary

Phase 2 produced the technical and design foundations for the build:
- **Data model v1:** signed off by Challenge after two review rounds.
- **OpenAPI draft:** 0.4.0, with all Challenge contract items A-01 to A-20 closed and checked in the file.
- **Auth design:** Apple + Google only (D-054).
- **Privacy:** a privacy map for every table.
- **Hosting:** a hosting/analytics proposal, deferred by the Founder (D-052).
- **Design system:** a name-independent LEVEL design system covering all 95 v1 screens.

The real-iPhone HealthKit data run also took place during this phase. It was the carried Phase 1 item 7 for iOS.

Everything is documentation. No production code was written. No accounts, spend or external communication happened outside the approved E1 recruiting plan (D-055).

## 2. Deliverables against acceptance criteria

| # | Deliverable | Result | Met? |
|---|---|---|---|
| 1 | Data model v1 | DATABASE_SCHEMA.md. C sign-off recorded in docs/challenge/DATA_MODEL.md (R-01…R-06, R-08 verified in file). R-07, R-09…R-22 tracked; they must land before the Phase 3 migrations | Yes |
| 2 | API contract | openapi-v1.draft.yaml 0.4.0. Spec validator OK; no nutrition fields reachable from Arena (D-017); no chat paths (R-022); completion max 1 (D-034). C confirmed A-01…A-20 against API_CONTRACT.md | Yes |
| 3 | Auth decision (ADR-0006) | Rewritten for Apple + Google: no passwords, explicit account linking, Apple token revocation on deletion, SIWA web flow on Android, age gate before account creation | Ready for Founder approval |
| 4 | Privacy design | PRIVACY_BY_DEFAULT §11 table map. Retention periods are proposals pending legal confirmation | Yes (Proposed) |
| 5 | Hosting / analytics | ADR-0008. Providers named; costs are unverified estimates | Deferred (D-052) |
| 6 | Design system | DESIGN_SYSTEM.md, SCREEN_COMPONENT_MAP.md, board HTML, tokens. DD-029…033 approved (D-049) | Yes (DD-028 final at this gate) |
| 7 | Phase 2 end report | This document | Yes |

## 3. Actual test results (observed only)

| Test | Result |
|---|---|
| Real iPhone 15 HealthKit run, 30 days | 1,160 step samples, all from one source (the phone). Median 37 samples/day, max 53. Same-source overlap 0; platform total / raw sum = 1.0. 0 workouts. UUIDs stable on re-read. C sizing: about 0.44 MB per user at 60-day retention (one user, not a population estimate) |
| Not observed | Apple Watch, third-party sources, workouts recorded on a device, revision frequency, background sync |
| Android / Health Connect | Not run (no emulator image approved, no device) |
| OpenAPI | `openapi-spec-validator` OK; scripted checks for D-017 / R-022 passed |
| Design board | Checked in a browser at 375 and 1280 px, LTR and RTL. No overflow; fonts load |

Limits of the iPhone result: it is one person's phone-only data. It confirms the pipeline works on a real device, but it says nothing about multi-source de-duplication in real use. The 2-source scenarios remain the planning case.

## 4. Gate conditions from D-047

| Condition | Status |
|---|---|
| Real-device iOS HealthKit data run recorded | **Met** (§3) |
| E1 interview / E3 evidence exists, or is explicitly waived by the Founder | **Not met.** E1 recruiting was approved today (D-055) and takes about 4 weeks. E3 is not approved |

## 5. Open items and blockers

| # | Item | Owner | Needed before |
|---|---|---|---|
| 1 | Approve ADR-0006 (Apple + Google auth) | Founder | Phase 3 accounts work |
| 2 | Apple Developer setup (Services ID, Sign in with Apple key) and a Google Cloud OAuth client. Each is an account/configuration action | Founder | Phase 3 auth integration |
| 3 | Hosting / analytics decision and spend (ADR-0008) | Founder | First deployment (local development can start without it) |
| 4 | Health Connect run: emulator image download, later a real Android device | Founder | Phase 3 Android Track work (RK-021) |
| 5 | E1 pre-flight items (D-055 §8), then interviews | Founder → G | Phase 4 gate (recommended) |
| 6 | Counsel's written approval on file (D-053/D-054) | Founder | E1 day 2 |
| 7 | Trademark search (OQ-009); native Arabic copywriter | Founder (spend) | Logo/name; Arabic copy |
| 8 | Data-model follow-ups R-07, R-09…R-22 | E (C re-checks) | Phase 3 migrations |

## 6. Decisions needed from the Founder

1. **Phase gate.** Choose one:
   - **(A) Recommended:** close Phase 2 and open Phase 3 (core build). Waive the E1/E3 condition **for this gate only**, and move it to the Phase 4 gate (Challenge Engine and Crews). Reason: Phase 3 builds what v1 needs whether or not the differentiators validate: accounts, Track, Fuel (calories/macros), Home, Profile and the personal XP ledger. Cross-Sport Challenges and Crews, which E1/E3 are meant to validate, are built only in Phase 4.
   - **(B)** Keep Phase 2 open until the E1 interviews finish (about 4 weeks).
2. **ADR-0006** (Apple + Google auth): approve or request changes.
3. Items 2, 3 and 4 in §5. These involve accounts, spend or downloads, so governance cannot decide them under D-030.

## 7. Handoff (if option A)

- **Engineering:**
  - set up the backend skeleton (FastAPI modular monolith, ADR-0001) and the local Postgres (ADR-0005);
  - land the R-07/R-09…R-22 schema revisions before the first migrations;
  - work on accounts with the age gate, Track (manual + HealthKit), Fuel and the XP ledger, test-first;
  - wait for item 2 before real provider sign-in, and develop the auth flows locally against test doubles until then.
- **Brand & Design:** Flutter component specs and goldens from DESIGN_SYSTEM.md, plus content for Fuel, Track and Profile screens. No logo.
- **Challenge:** re-check the schema revisions; Phase 4 prep only (no engine code).
- **Growth:** support the Founder through E1 using E1_FOUNDER_CHECKLIST.md. Synthesis only from real interview notes.
