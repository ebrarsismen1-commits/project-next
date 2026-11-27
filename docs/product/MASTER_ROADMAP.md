# Master Roadmap — Project Next

- **Maintainer:** Founder (drafting support: governance session)
- **Document status:** `Proposed`. Phase structure is a draft for Founder approval. No calendar dates are committed.
- **Last updated:** 2026-11-26 (Phase 4 opened, D-067)

## Phase gate protocol (Approved — D-010)

Each phase starts with: read approved docs → dependencies → objective → deliverables and acceptance criteria → risks and assumptions → approval for consequential changes.

Each phase ends with: summary → files created/modified → actual test results → blockers → decisions needing approval → handoff → wait for Founder approval.

## Proposed phases

| Phase | Name | Objective | Lead | Status |
|---|---|---|---|---|
| 0 | Governance setup | Shared docs, decision lifecycle, repo baseline, first Founder decisions | Governance | Closed 2026-11-24 (D-029) |
| 1 | Product definition and validation | Brand positioning and name (OQ-008/009); challenge OD decisions (OQ-010); G+C joint validation experiments (D-018, D-022); HealthKit/Health Connect feasibility study (D-019) | Founder, B1, C1, G1, E1 | Closed conditionally 2026-11-26 (D-047); items 5, 7 carried |
| 2 | Architecture and design foundations | Approved architecture, data model incl. health-source metadata and dedup, privacy design, brand identity and design system (B2) | E1, B1–B2 | Closed 2026-11-26 (D-056) |
| 3 | Core build | Accounts, Track (manual + HealthKit/Health Connect), Fuel (calories/macros), Home, Profile, personal XP ledger | E1–E4, B2–B4 | Closed conditionally 2026-11-26 (D-067) |
| 4 | Challenge Engine and Crews | Arena, Cross-Sport Challenges, Crews, scoring per validated C2 model, trust/anti-cheat (C3) | C1–C4, E | Closed 2026-11-27 (D-070); E1 condition waived for this gate |
| 5 | Compliance and quality hardening | Apple + Google Play compliance verification, HealthKit/Health Connect review readiness, privacy/legal review, testing | All | In progress (opened 2026-11-27, D-070) |
| 6 | Free Private Beta and launch | Free Private Beta (D-021), price experiments, store listings, launch plan | G1–G4 | Proposed |

## Dependencies (recalculated 2026-11-24)

| Dependent work | Depends on | Status of dependency |
|---|---|---|
| B2 visual identity | OQ-008 positioning, OQ-009 name + trademark search | Open — **critical path** |
| G landing page / waitlist publication | OQ-009 name, approved data-collection terms (KVKK consent legal review) | Open |
| G interviews with real people | Interview script + consent process ready (D-022); legal review of consent | In preparation |
| C2 scoring calibration | OQ-010 (OD-02 cap, OD-13 late join, etc.); G+C validation results (D-018) | Open |
| E data model (track module) | D-019 data types — now known; feasibility study | Can start (Phase 1) |
| E fuel→arena boundary | D-017 — fuel exposes no competitive interface; personal XP interface only | Unblocked |
| Final bundle ID / App Store Connect registration | OQ-009 | Open |
| Premium tier design (paywall, IAP) | OQ-006 final price; G experiment | Open; not on v1 critical path because Private Beta is free |
| Phase 5 compliance verification | HealthKit/Health Connect entitlements and permission flows implemented (Phase 3) | Future |

## Schedule implications of Founder Decision Resolution v1.0

No calendar was committed, so these are relative effects only:

- **Added work:** HealthKit + Health Connect (D-019) adds a feasibility study in Phase 1, integration and dedup work in Phase 3, and extra review items in Phase 5. This is the largest scope increase.
- **Removed work:** Dietitian panel out of v1 (D-020); no live GPS or standalone watch apps (D-019); no legacy migration (D-020).
- **Unblocked:** Challenge rules and the Engineering fuel/arena boundary can proceed under D-017 without waiting.
- **Critical path now:** brand name and trademark clearance (OQ-009) → B2 identity → landing page publication and final bundle ID.
