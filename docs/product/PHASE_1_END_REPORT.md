# Phase 1 End Report — Product definition and validation

- **Prepared by:** Governance session
- **Date:** 2026-11-26
- **Status:** `Proposed`. Awaiting Founder decision (D-010 protocol). Phase 2 is **not** opened by this document.

## 1. Summary

Phase 1 settled what the product is:
- positioning ("The Fair Race", D-031);
- a provisional working name (Evenfield, D-032);
- approved challenge rules (rules-1.1.0, D-033–D-046);
- visual direction (LEVEL, D-036) and the UX architecture (D-043).

Most of these decisions were taken by governance under the Founder's delegation (D-030).

It did **not** produce real-world evidence. No user interview, E3 concierge test or price experiment has run, because the consent texts have not been legally reviewed (RK-017). All scoring and anti-cheat figures come from **synthetic simulations**. The health-platform feasibility study is also incomplete:
- iOS works on the simulator, and on a real iPhone the app signs, installs and shows the permission prompt;
- no real-device data has been read yet;
- Health Connect (Android) has not been run at all.

## 2. Deliverables against acceptance criteria

| # | Deliverable | Result | Met? |
|---|---|---|---|
| 1 | Brand positioning | D-031 | Yes |
| 2 | Name shortlist + trademark decision | Working name D-032; paid search awaits Founder | Partly (Founder action) |
| 3 | C1 rules, 16+ rules, par parameters | D-033–D-035, refined D-038–D-046 | Yes |
| 4 | Joint G+C validation design (E3) | E3_CONCIERGE_TEST.md; RK-019 closed | Yes (design only, not run) |
| 5 | Interview programme with legally reviewed consent | Script and screener ready; legal review not done | **No** |
| 6 | Pricing research re-based on D-021 | Regional bands and hypotheses; no price Approved | Yes |
| 7 | HealthKit / Health Connect feasibility from actual runs | iOS simulator done. Real iPhone: signing, install and permission prompt only; data not captured. Android not run | **No** |
| 8 | Google Play compliance matrix | GP-001..015 | Yes |
| 9 | Phase 1 end report | This document | Yes |

Phase 1 also produced work beyond its plan:
- C2 scoring spec and simulations;
- C3 anti-cheat and test matrix;
- B3 UX architecture and screen inventory;
- B2 visual-direction and component drafts;
- Engineering ADRs 0001–0007 and the D-043 privacy and architecture design.

All of it is `Proposed` or delegated-Approved as recorded in the decision logs.

## 3. Files created or modified

The Phase 1 commits change 93 files (about +18.7k / −0.3k lines). By area:
- **product/**: DECISION_LOG (D-028–D-046), PRD (R-018–R-023), PHASE_STATUS, RISK_REGISTER (RK-020–RK-026), MASTER_ROADMAP.
- **compliance/**: Apple matrix updates; Google Play matrix (new).
- **engineering/**: ARCHITECTURE, ADR 0001–0007, PRIVACY_BY_DEFAULT, FOOD_DATA_SOURCES, HEALTH_PLATFORM_INTEGRATION, ENVIRONMENT_ASSESSMENT, E1 plan; `prototypes/health-feasibility`.
- **design/**: brand/*, VISUAL_IDENTITY, DESIGN_TOKENS and tokens JSON, b2 HTML drafts, UX_ARCHITECTURE, SCREEN_INVENTORY, MODE_NAMING, PAR_EXPLAINER_COPY.
- **challenge/**: CHALLENGE_RULES, STATE_MACHINE, SCORING_SPEC, SCORING_SIMULATIONS, PAR_BASELINE_PROPOSAL, ANTI_CHEAT, TEST_MATRIX, simulations/*.
- **growth/**: MARKET_RESEARCH, COMPETITOR_MATRIX, VALIDATION_PLAN, EXPERIMENT_LOG, E1_INTERVIEW_KIT, E3_CONCIERGE_TEST, LANDING_PAGE_DRAFT.

The git history is the authoritative list. Nothing has been pushed.

## 4. Actual test results

| Test | Environment | Result |
|---|---|---|
| HealthKit probe | iOS simulator | Steps and workouts read with UUIDs and source IDs. Same-source overlapping steps are **not** de-duplicated by HealthKit (ratio 1.0). Distance comes from workout summaries |
| HealthKit on device | iPhone 15, iOS 26.6.2 | Signing with HealthKit entitlement succeeded; app installed and launched; status before request `shouldRequest`; Founder reports granting the three read types. **No data captured**: wireless VM service connection lost |
| Health Connect | — | Not run (emulator image download declined) |
| Scoring and anti-cheat | Python simulations, fixed seeds | Synthetic only. Examples: h = 0.75 gives a cross-sport spread of 0.038; residual sandbag advantage +0.08 to +0.13 (accepted, D-044) |
| User research / E3 / pricing | — | **Not run** (legal review pending) |

## 5. Blockers

| # | Blocker | Owner | Blocks |
|---|---|---|---|
| 1 | Legal review of KVKK/GDPR and guardian consent texts | Founder | Interviews, E3, waitlist (deliverable 5; D-018 validation) |
| 2 | Real iPhone data run over USB | Founder (connect cable) → E | Deliverable 7 (iOS) |
| 3 | Android emulator image download, later a real Android device | Founder | Deliverable 7 (Android), CD-035 Q3, RK-021 |
| 4 | Paid trademark search | Founder (spend) | Final name, logo, bundle ID, landing page |
| 5 | Other spend: font licence if non-OFL, native-speaker reviewers, interview incentives ≤ ₺500 | Founder | B2 finishing, E1 interviews |
| 6 | Research accounts for the Brand competitor audit | Founder | B competitor audit |

## 6. Decisions needed from the Founder

1. **Phase gate.** Choose one:
   - **(A) Recommended:** close Phase 1 *conditionally* and open Phase 2 (architecture and design foundations). Deliverables 5 and 7 are carried forward as open Phase 1 items. Phase 2 may define the schema and API, but its gate cannot close until the real-device iOS data run is recorded and the E3/interview evidence exists or is explicitly waived. Reason: Phase 2 work (data model, API contract, design system) does not depend on these results, while waiting would idle all four workstreams.
   - **(B)** Keep Phase 1 open until blockers 1–3 are resolved.
2. Blockers 1, 3, 4, 5 and 6. These involve money, contracts or accounts, so governance cannot decide them under D-030.

## 7. Handoff (if option A)

- **Engineering:** run the USB iPhone data probe when connected. Draft the Phase 2 data model: track samples and daily totals, the dedup tables and server-side time-union, and the XP ledger. Also draft the API contract with Challenge, and an auth decision for the Phase 2 gate (ADR-0006).
- **Challenge:** turn SCORING_SPEC and ANTI_CHEAT into the schema/API contract with Engineering. C4 (engine code) stays in Phase 4.
- **Brand & Design:** build the name-independent design system from LEVEL tokens and the components; no logo until trademark clearance.
- **Growth:** hold until legal review; then run E1 interviews and E3 per VALIDATION_PLAN with per-experiment Founder approval (D-022).
