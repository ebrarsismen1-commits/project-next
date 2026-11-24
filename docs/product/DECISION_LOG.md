# Decision Log — Project Next

- **Maintainer:** Governance session (Founder is the only approver)
- **Last updated:** 2026-11-24 (Founder Decision Resolution v1.0 applied)
- **Status lifecycle:** see [../README.md](../README.md#decision-status-lifecycle)

Rules: entries are append-only. To change an `Approved` decision, file a Change Request ([template](../governance/CHANGE_REQUEST_TEMPLATE.md)) and mark the old entry `Superseded by D-XXX`.

Workstream-local logs use their own prefixes and must not contradict this log: `DD-` design ([../design/DESIGN_DECISION_LOG.md](../design/DESIGN_DECISION_LOG.md)), `CD-`/`OD-` challenge ([../challenge/CHALLENGE_RULES.md](../challenge/CHALLENGE_RULES.md)), `ADR-` engineering.

## Decisions

Source for D-001 to D-013: Founder governance brief, 2026-11-24. Source for D-017 to D-022: Founder Decision Resolution v1.0, 2026-11-24.

| ID | Decision | Category | Status | Date | Notes |
|---|---|---|---|---|---|
| D-001 | Product is a challenge-first fitness and nutrition platform | Product | Approved | 2026-11-24 | |
| D-002 | Ship on iOS and Android | Product | Approved | 2026-11-24 | |
| D-003 | Mobile client built with Flutter | Architecture | Approved | 2026-11-24 | |
| D-004 | Backend built with FastAPI | Architecture | Approved | 2026-11-24 | |
| D-005 | Database is PostgreSQL | Architecture | Approved | 2026-11-24 | |
| D-006 | Core tabs: Home, Arena, Track, Fuel, Profile | Product | Approved | 2026-11-24 | Tab purposes not yet defined (PRD §2) |
| D-007 | Calorie and macro tracking mandatory for initial public release | Release | Approved | 2026-11-24 | |
| D-008 | Health and nutrition data private by default | Privacy | Approved | 2026-11-24 | Concrete defaults TBD in Phase 2 |
| D-009 | Apple compliance maintained throughout development | Compliance | Approved | 2026-11-24 | Tracked in compliance matrix |
| D-010 | Phase gate protocol and Founder final authority | Governance | Approved | 2026-11-24 | |
| D-011 | No competitive calorie restriction or rapid weight-loss mechanics | Challenge rules | Approved | 2026-11-24 | Detailed by D-017 |
| D-012 | No legacy BI branding or workflows | Brand | Approved | 2026-11-24 | Defined by D-020 |
| D-013 | Founder communication in Turkish; code, docs, identifiers, commits in English | Governance | Approved | 2026-11-24 | |
| D-014 | Shared docs use statuses Proposed / Approved / Implemented / Verified / Open / Rejected / Superseded | Governance | Proposed | 2026-11-24 | Defined in docs/README.md |
| D-015 | Governance session coordinates the workstream sessions (E, B, C, G): answers their questions and makes routine operational decisions. Escalates to Founder only: scope, brand direction, architecture, challenge rules, monetization/pricing, release requirements, spending, external communication, unresolved cross-workstream conflicts | Governance | Approved | 2026-11-24 | Founder instruction in governance session; Founder also confirmed in writing in the Growth and Brand sessions (2026-11-24) |
| D-016 | Single repository `~/Developer/project-next`. Each workstream writes only to its own folder (`docs/engineering`, `docs/design`, `docs/challenge`, `docs/growth`); shared docs are edited only by the governance session; workstream sessions do not create/switch branches or commit — governance session commits | Governance | Approved | 2026-11-24 | Decided by governance session under D-015; resolves OQ-005 |
| D-017 | **Nutrition and competition.** Nutrition data stays personal and private by default. Calories, macros, weight, calorie deficit and nutrition goals never count toward any competitive leaderboard score. No calorie-restriction or rapid-weight-loss challenges. Nutrition logging consistency MAY earn personal, non-competitive XP or badges; nutrition XP gives no competitive advantage. No mechanics that push excessive or obsessive logging | Challenge rules / Privacy | Approved | 2026-11-24 | Resolves OQ-001 |
| D-018 | **Cross-Sport Challenges and Crews are in core product scope.** Scoring, target calibration, Crew size, challenge durations and competition mechanics are not yet validated; Growth and Challenge Engine design validation experiments jointly. On negative results, revise the mechanism first; core scope changes only with Founder approval | Product | Approved scope / validation required | 2026-11-24 | Resolves OQ-002 |
| D-019 | **HealthKit and Health Connect in v1.** Data types: steps, workouts, activity duration, distance, source metadata. Manual activity logging also supported. Live GPS routes and standalone smartwatch apps not required for v1. Device-sourced data is not automatically treated as fraud-proof. Engineering must assess feasibility, permissions, device compatibility, sync, duplicate detection, privacy and Apple/Google compliance | Product / Architecture | Approved for v1 / technical feasibility required | 2026-11-24 | Resolves OQ-003 |
| D-020 | **Legacy BI is fully excluded.** Project Next is an independent product. Not carried over: brand identity, product positioning, existing UI/UX, island/coin/decoration mechanics, legacy workflows, existing database, existing Firebase backend architecture, existing user data, legacy app identity. New repository, architecture, database and product identity. General technical knowledge may be used; reuse of any standalone legacy code component requires technical review and Founder approval. Dietitian panel is out of v1 scope | Brand / Architecture / Scope | Approved | 2026-11-24 | Resolves OQ-004 |
| D-021 | **Pricing model.** Freemium retained. Core calorie, macro, activity and challenge participation features are free. Turkey monthly price hypotheses: TRY 79.90 / 99.90 / 129.90 — hypotheses, not final prices. Annual and regional pricing to be evaluated. Private Beta is free | Monetization | Approved model / price experiment required | 2026-11-24 | OQ-006 → experiment; final price still open |
| D-022 | **Growth validation (conditional).** Real user interviews and low-cost validation experiments approved. Planning cap TRY 5,000 — not spending authority; each paid experiment needs its own budget and Founder approval. Free/organic methods first. Plan 15–20 real interviews; prepare interview script and consent process; draft landing page and waitlist. Do not publish the page before brand name and data-collection terms are approved. No ads, domain purchases or external communication without Founder approval. Never fabricate interviews, results or sign-up counts | Growth / Spending | Conditional approval | 2026-11-24 | Resolves OQ-007 |

| D-023 | Engineering may build a throwaway HealthKit / Health Connect feasibility prototype before the Phase 2 gate (RK-012). Not production code; not merged into the app codebase | Engineering | Approved | 2026-11-24 | Founder answer to E Q-1 |
| D-024 | TAGEM/TürKomp licensing contact deferred; no external contact for now | Engineering / External | Approved (deferred) | 2026-11-24 | Founder answer to E Q-2; RK on reuse rights stays open |
| D-025 | Target regions: Turkey, Europe, Americas and Arab countries (global from the start) | Product / Growth | Approved | 2026-11-24 | Founder answer to E Q-3 / OD-07. Implies KVKK, GDPR, US state health-privacy laws, Gulf data-protection laws, Arabic RTL localisation; makes the "OnPar → On Bar" Arabic issue (OQ-009) relevant. Minimum age (OD-06) still open |
| D-026 | Available real test device: iPhone. No physical Android device stated | Engineering | Approved (fact) | 2026-11-24 | Founder answer to E Q-4; Health Connect testing limited to emulator until an Android device is available |
| D-027 | Minimum user age: 16+ | Product / Compliance | Approved | 2026-11-24 | Founder answer to OD-06 (Challenge proposed 18+). Age gate required; consent ages differ by region (see RK-022) |
| D-028 | Founder instructed all workstreams to resume in-phase tasks (2026-11-24). Phase 0 gate (IMPACT_REPORT_FDR_v1.md) not yet explicitly approved; no phase advance implied | Governance | Approved | 2026-11-24 | |
| D-029 | Founder approved IMPACT_REPORT_FDR_v1.md, including governance handling of OQ-005 (D-016). Phase 0 closed; Phase 1 (Product definition and validation) opened | Governance | Approved | 2026-11-24 | |
| D-030 | Founder delegated the pending Phase 1 product decisions (OQ-008, OQ-009, OQ-010) to the governance session ("sen benim yerime hallet", 2026-11-24). Delegation does not cover spending money, signing contracts or external communication: those still need the Founder to act | Governance | Approved | 2026-11-24 | Founder instruction |
| D-031 | **Positioning: option A "The Fair Race"** — everyone competes against their own baseline (par), with transparent scoring and private, integrated Fuel | Brand / Product | Approved (delegated, D-030) | 2026-11-24 | Resolves OQ-008. Rationale: only option consistent with C1 rules (par, P1/P2), G E3 design and RK-010 differentiation. Audience assumptions remain unvalidated |
| D-032 | **Working name: Evenfield** (backup: OnPar). Provisional until a professional trademark search clears it. "Par" stays the in-app scoring term, natively localised (Arabic not transliterated). B2 may start name-independent work (design system, type, colour, RTL, iconography); no logo, wordmark, domain, store listing or public use of the name before clearance. Bundle ID stays `dev.projectnext.app` | Brand | Approved (delegated, provisional) | 2026-11-24 | Partly resolves OQ-009; trademark search is a spend item awaiting Founder action |
| D-033 | **C1 challenge rules approved** (rules-1.1.0-draft → rules-1.1.0) with proposed defaults: OD-01 any member creates; OD-02 cap 10; OD-03 3 per user / 3 per Crew; OD-04 co-winners in v1, evaluate in C2; OD-08 Crew sees weekly only; OD-09 Crew Goal contributions private, opt-in; OD-10 deleted user's contributions as anonymous aggregate, subject to legal check; OD-11 flagger visible; OD-12 outsiders see final outcome only; OD-13 25 % late-join cutoff; OD-14 rename "Personal Goal Race" → "Personal Goal Challenge" (final wording by B) | Challenge rules | Approved (delegated, D-030) | 2026-11-24 | Resolves OQ-010 except OD-15. C2 may start |
| D-034 | **OD-15:** completion is capped at 100 % in the current rules; the bounded 120 % variant is tested as an A/B arm in E3 and decided on evidence | Challenge rules | Approved (delegated) / experiment required | 2026-11-24 | |
| D-035 | **OD-16:** par is system-derived from history/calibration (PAR_BASELINE_PROPOSAL.md), not a user-typed target; values remain C2 placeholders until calibrated | Challenge rules | Approved (delegated) | 2026-11-24 | Follows from D-031 |
| D-036 | **Visual direction: LEVEL** ("The line everyone can reach": pitch green + amber par line; IBM Plex Sans / Plex Sans Arabic / Plex Mono, OFL). KIT colours allowed as a secondary system for Crews only. No logo/wordmark/icon until trademark clearance (D-032) | Brand | Approved (delegated, D-030) | 2026-11-24 | docs/design/VISUAL_IDENTITY.md. Only direction whose core graphic expresses D-031; name-agnostic; free fonts |
| D-037 | **Mode names:** Par Challenge · Consistency Challenge · Crew Goal. "The Fair Race" stays an internal positioning name; public copy avoids "race" | Brand / Challenge | Approved (delegated, D-030) | 2026-11-24 | Resolves OD-14 wording (D-033); docs/design/brand/MODE_NAMING.md |

## Open questions

| ID | Question | Raised by | Options / recommendation | Blocks | Status |
|---|---|---|---|---|---|
| OQ-001 | May nutrition data feed challenges, scores or leaderboards? | Governance | — | — | **Resolved → D-017** |
| OQ-002 | Are Cross-Sport Challenges and Crews approved as primary differentiators? | Governance | — | — | **Resolved → D-018** (validation required) |
| OQ-003 | HealthKit / Health Connect in v1? | Governance | — | — | **Resolved → D-019** (feasibility required) |
| OQ-004 | What counts as "legacy BI branding or workflows"? | Governance | — | — | **Resolved → D-020** |
| OQ-005 | Which session/agent maintains each shared document? | Governance | — | — | **Resolved → D-016** (governance session, under Founder delegation D-015). Not part of Founder Decision Resolution v1.0 because it was already resolved before that list was issued. Founder may override |
| OQ-006 | Monetization model and v1 price | Governance | Model decided (D-021). Final TR price, annual plan and regional pricing pending G experiment | G, E, compliance (AC-011) | **Partly resolved → D-021**; final price Open |
| OQ-007 | G1 validation spend and external activity | G1 | — | — | **Resolved → D-022** (conditional) |
| OQ-008 | Brand positioning: A "The Fair Race" vs B "Crew Engine" vs C "Whole-Athlete System" | B1 | — | — | **Resolved → D-031** |
| OQ-009 | Brand name, and approval to pay for a professional trademark search (USPTO/EUIPO/TÜRKPATENT, classes 9/41/42/44) | B1 | **Revised 2026-11-24 for D-025 regions (NAMING_MATRIX §7):** Evenfield 76, OnPar 74, Heats 69, Crossline 67, Mixt 64 (weak; mixt.com taken). B1 now recommends **Evenfield**, alternative OnPar; keep "par" as in-app scoring term, natively localised in Arabic. Evenfield risks: "Even Field®" registered, evenfield.com on aftermarket. Earlier shortlist: OnPar 78, Evenfield 78. Known conflicts: Mayo Clinic "OnPar" + onparapp.com; "Even Field®" registered. Linguistic desk screen (docs/design/brand/LINGUISTIC_SCREEN.md): no red flags; Arabic lacks /p/, so "OnPar" may be heard as "On Bar" (relevant only if MENA is targeted); native-speaker validation needs Founder approval (external activity/spend) | B2, G landing page publication (D-022), final bundle ID | **Partly resolved → D-032** (working name; trademark search pending Founder action) |
| OQ-010 | Challenge Engine open decisions OD-01 to OD-14 (creator rights, participant cap 10, concurrency 3/3, ties, minimum age 18+, launch regions TR+EU, Crew visibility, deleted-user data, late-join cutoff, renaming "Personal Goal Race") | C1 | Proposed defaults in docs/challenge/CHALLENGE_RULES.md §14. Answered: OD-05 by D-017, OD-06 by D-027 (16+), OD-07 by D-025 (global). Remaining: OD-01..04, OD-08..14, plus OD-15 (score cap above par: 100 % vs bounded 120 %; C suggests testing in E3 first) and OD-16 (system-derived par instead of user-typed target; C suggests yes if OQ-008 option A). C1 now at rules-1.1.0-draft | C2 calibration, E data model, compliance | **Resolved → D-033–D-035** (OD-15 by experiment) |

## Change Requests

None yet.
