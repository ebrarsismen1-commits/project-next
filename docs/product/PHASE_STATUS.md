# Phase Status — Project Next

- **Maintainer:** Governance session
- **Last updated:** 2026-11-27

## Current phase

**Phase 5 — Compliance and quality hardening** · Opened 2026-11-27 (D-070) · Gate status: `In progress`

### Objective
Make the built app review-ready: verify Apple App Store and Google Play compliance against the running app, check HealthKit/Health Connect review readiness, re-check privacy (deletion, export, minors) across Arena and Crews data, and harden quality (accessibility, RTL, anti-cheat audit, test coverage). Everything stays local; no store submission, account creation or spend without the Founder.

### Deliverables and acceptance criteria

| # | Deliverable | Owner | Acceptance criterion | Status |
|---|---|---|---|---|
| 1 | Apple compliance verification | E + B | APPLE compliance matrix rows checked against the running app; privacy manifest and HealthKit strings present | In progress: matrix has evidence per row; PrivacyInfo.xcprivacy bundled (draft, Founder confirms at submission); localized HealthKit strings done |
| 2 | Google Play compliance verification | E | GP-001…015 checked; Data safety and Health apps declaration drafts | Out of v1 scope (D-071: iOS only). Static checks and Android code kept, unverified |
| 3 | Privacy re-check across all modules | E + C | Deletion/export cover Arena, Crews, moderation; minor rules R-MIN-* tested | Done: two purge defects fixed, migration 0006 (fb361f8) |
| 4 | Anti-cheat and fairness audit | C + E | Full TEST_MATRIX mapped to tests; gaps closed or recorded | Pending |
| 5 | Accessibility and RTL sweep | B + E | AX5 and RTL captures for all v1 screens; no P0/P1 | Done: Brand A-1…A-4 closed; 89 captures (ff52c68). Join error copy pending wiring |
| 6 | Store listing text drafts | G + B | Text only, unpublished (D-022) | Draft done, App Store only (D-071) (1ae1009) |
| 7 | Phase 5 end report | Governance | D-010 | Pending |

### Carried items
See [PHASE_4_END_REPORT.md](PHASE_4_END_REPORT.md) §4. E1 evidence is required before Phase 6 (D-070).

## Phase 4 record (closed 2026-11-27, D-070)

**Phase 4 — Challenge Engine and Crews** · Opened 2026-11-26 (D-067) · Closed 2026-11-27 (D-070, E1 condition waived) · End report: [PHASE_4_END_REPORT.md](PHASE_4_END_REPORT.md)

### Objective
Build Arena: Par Challenge, Consistency Challenge and Crew Goal per CHALLENGE_RULES rules-1.1.0. Also Crews (create, invite, join, leave; no chat), scoring per SCORING_SPEC, trust/anti-cheat per ANTI_CHEAT, and the Arena UI in v1.2 Night track. All of it runs locally on the simulator.

### Deliverables and acceptance criteria

| # | Deliverable | Owner | Acceptance criterion | Status |
|---|---|---|---|---|
| 1 | Arena schema migration (DATABASE_SCHEMA §12) + scoring_versions | E + C | C re-checks the migration against DATA_MODEL | Done: 0004 + 0005; C accepted M-1…M-6 (2e1f032) |
| 2 | Challenge engine (C4): state machine, par snapshot, daily credit, caps, completion ≤ 100 %, co-winners | C + E | STATE_MACHINE, SCORING_SPEC tests; XP-12 unskipped | Done: C accepted; XP-12 unskipped (41d2848, 2e1f032) |
| 3 | Trust layer: overlap precedence, plausibility holds, late-sync marker, appeals | C + E | TEST_MATRIX ADV cases pass | Done for the engine and integration IDs C listed; CON-01 real concurrent test (2e1f032) |
| 4 | Crews: create/invite/join/leave, roles, report/block; no chat | E + C | R-022, AC-002/GP-013, minors rules | Done: no chat; minors see/show %, rank, markers only (R-MIN-2) |
| 5 | Arena API per API_CONTRACT / OpenAPI | E | Contract tests; no nutrition field reachable (D-017) | Done: ADV-23 scan; OpenAPI A-20 revised (contribution/share/capped) |
| 6 | Arena app screens (v1.2) | B + E | Brand review with no P0/P1; RTL/AX goldens | Done for the demo: Brand Round 3, no P0/P1. Before beta: starter-path join, minor's own view, AX5 result captures; share_plus; Arabic copy |
| 7 | Phase 4 end report | Governance | D-010; gate needs E1 evidence or waiver (D-056) | Done: [PHASE_4_END_REPORT.md](PHASE_4_END_REPORT.md); E1 condition waived (D-070) |

### Carried Phase 3 items
See [PHASE_3_END_REPORT.md](PHASE_3_END_REPORT.md) §3. All are waiting on Founder actions.

## Phase 3 record (closed conditionally 2026-11-26, D-067)

**Phase 3 — Core build** · Opened 2026-11-26 (D-056) · Gate status: `In progress`

### Objective
Build and test the v1 core that does not depend on challenge validation: accounts with age gate, Track (manual + HealthKit; Health Connect when testable), Fuel (calories/macros, optional adult target), Home, Profile (privacy, consents, deletion, export) and the personal XP ledger.

### Rules for this phase
- Code lives in this repo. Engineering writes code. Governance reviews and commits (D-016), with no branches or pushes by workstreams.
- Test-first; reported test results must come from actual runs.
- No external accounts, deployment or spend without the Founder. Provider sign-in uses local test doubles until the Founder completes Apple/Google setup (ADR-0006 approved, D-057).
- Schema follow-ups R-07, R-09…R-22 land before the first migration, and C re-checks them.

### Deliverables and acceptance criteria

| # | Deliverable | Owner | Acceptance criterion | Status |
|---|---|---|---|---|
| 1 | Backend skeleton (FastAPI modular monolith, local Postgres, migrations) | E | ADR-0001/0005; CI-style test run passes locally | Pending |
| 2 | Accounts + age gate + deletion/export | E | R-018, R-023, AC-004; age gate before account creation | Pending |
| 3 | Track: manual + HealthKit ingest, dedup/time-union | E + C | DATABASE_SCHEMA §4; ANTI_CHEAT O-1..O-6 tests | Pending |
| 4 | Fuel: calories/macros, optional adult target | E + B | R-001/002/021; no deficit fields; D-049 split bar | Pending |
| 5 | Progression: personal XP ledger | E + C | D-040/D-048 | Pending |
| 6 | Flutter app shell + Home/Track/Fuel/Profile screens | E + B | DESIGN_SYSTEM components; RTL and accessibility goldens | Pending |
| 7 | Phase 3 end report | Governance | D-010 | Done: [PHASE_3_END_REPORT.md](PHASE_3_END_REPORT.md) (D-067) |

### Founder actions affecting Phase 3
- Complete the Apple Developer and Google Cloud OAuth setup.
- Approve the Android emulator image download.
- Decide hosting (ADR-0008) before the first deployment.

### Phase 4 gate condition (D-056)
E1 interview evidence, or an explicit Founder waiver.

## Phase 2 record (closed 2026-11-26, D-056)

**Phase 2 — Architecture and design foundations** · Opened 2026-11-26 (D-047) · Gate status: `In progress`

### Objective
Produce the approved architecture, data model (incl. health-source metadata, raw samples and de-duplication), API contract between Track/Arena/Progression, privacy design, auth decision, and the name-independent design system, so that Phase 3 can be estimated and built.

### Dependencies
- Approved: D-001…D-047. Challenge rules rules-1.1.0 + CD-028…CD-035 (D-038–D-046). UX decisions D-043.
- Carried Phase 1 items (below) feed Phase 2 but do not block starting it.

### Deliverables and acceptance criteria

| # | Deliverable | Owner | Acceptance criterion | Status |
|---|---|---|---|---|
| 1 | Data model v1 (accounts, track samples + daily totals, dedup, fuel, XP ledger, challenges, Crews) | E1 + C | Schema doc covers ANTI_CHEAT O-1..O-6, time-union, R-021/022/023; reviewed by C | Pending |
| 2 | API contract (OpenAPI draft) for Track, Fuel, Arena, Progression, Profile | E1 + C | No nutrition field reaches Arena (D-017); no chat endpoint (R-022) | Pending |
| 3 | Auth decision (ADR-0006) | E1 → Founder | ADR Approved at Phase 2 gate | Revision required (D-051: social sign-in incl. Sign in with Apple) |
| 4 | Privacy design finalised (PRIVACY_BY_DEFAULT) | E1 | Data classes, retention, deletion, export mapped to tables | Proposed |
| 5 | Hosting / analytics proposal | E1 | ADR with cost estimate; no spend without Founder | Proposed; decision deferred by Founder (D-052) |
| 6 | Name-independent design system (LEVEL tokens, components, RTL) | B2 | Components cover SCREEN_INVENTORY v1; no logo/wordmark (D-032) | In progress (drafts) |
| 7 | Phase 2 end report | Governance | D-010 protocol | Done: [PHASE_2_END_REPORT.md](PHASE_2_END_REPORT.md), option A approved (D-056) |

### Phase 2 gate conditions (D-047)
The Phase 2 gate cannot close until:
- the real-device iOS HealthKit data run is recorded;
- E1 interview / E3 evidence exists, or the Founder explicitly waives it.

## Carried Phase 1 items (open)

| Phase 1 # | Item | Waiting on |
|---|---|---|
| 5 | Interview programme with legally reviewed consent | Legal review reported done (D-053); Founder to confirm scope and approve recruiting/outreach (D-022) |
| 7 | HealthKit real-device data run; Health Connect run | iOS real-device run recorded 2026-11-26 (single source). Health Connect: Founder emulator image approval |
| 2 | Trademark search | Founder: spend |

## Phase 1 record (closed conditionally 2026-11-26, D-047)

**Phase 1 — Product definition and validation** · Opened 2026-11-24 (D-029) · Closed conditionally 2026-11-26 · End report: [PHASE_1_END_REPORT.md](PHASE_1_END_REPORT.md)

### Objective
Fix what the product is and for whom (brand positioning and name), approve the challenge rules, and gather real evidence on the riskiest assumptions (cross-sport fairness, Crews loop, pricing, health-platform feasibility) before architecture and design are locked in Phase 2.

### Dependencies
- Approved: D-001…D-029 (DECISION_LOG.md).
- Product decisions delegated and made (D-030–D-035). Remaining Founder actions (cannot be delegated): pay for trademark search; engage legal review of consent texts; approve/execute other spend.

### Deliverables and acceptance criteria

| # | Deliverable | Owner | Acceptance criterion | Status |
|---|---|---|---|---|
| 1 | Brand positioning decision | Founder / B1 | OQ-008 resolved in DECISION_LOG | Done (D-031) |
| 2 | Brand name shortlist re-scored for D-025 regions; trademark search decision | B1 / Founder | Revised NAMING_MATRIX; OQ-009 resolved or search approved | Working name set (D-032); trademark search awaits Founder action |
| 3 | C1 challenge rules approved; 16+ rules; par parameter proposal | C1 / Founder | OQ-010 resolved; CHALLENGE_RULES updated for D-027 | Done (D-033–D-035) |
| 4 | Joint G+C validation design (E3) aligned with C rules | G1 / C1 | E3 uses CHALLENGE_RULES user-facing rules; RK-019 closed | Implemented (E3_CONCIERGE_TEST.md) |
| 5 | Interview programme ready (script, screener, consent) | G1 | Consent text legally reviewed before any use (RK-017) | In progress (legal review pending) |
| 6 | Pricing research re-based on D-021 incl. regional pricing | G1 | Docs updated; no price marked Approved | Implemented (incl. regional bands, hypotheses only) |
| 7 | HealthKit / Health Connect feasibility findings | E1 | Prototype (D-023) results recorded from actual runs only; iPhone + Android emulator | Partial: iOS simulator done; real iPhone signing + install + permission prompt proven, data reads not captured (wireless debug dropped; USB re-run pending Founder); Android not run (emulator image download declined) |
| 8 | Google Play compliance matrix | E1 | File exists with Health Connect, Health apps declaration, Data safety rows | Implemented (GP-001..015) |
| 9 | Phase 1 end report | Governance | Per D-010 end-of-phase protocol | Done: [PHASE_1_END_REPORT.md](PHASE_1_END_REPORT.md), option A approved (D-047) |

### Risks and assumptions for this phase
- Interviews cannot start until consent text is legally reviewed and outreach is approved (D-022, RK-017).
- Brand name may change after trademark search (RK-018); B2 limited to name-independent work until clearance (D-032).
- Pending Founder spend approvals: trademark search (OQ-009), Arabic+Turkish font licence for B2 (DD-014), native-speaker reviewers, interview incentives.
- Feasibility results from emulator do not prove Android device behaviour (RK-021).

### Workstream sessions (state at Phase 1 close)

| Workstream | Session | Output folder | State (2026-11-24) |
|---|---|---|---|
| Engineering | PROJECT NEXT technical architecture | docs/engineering/ | Resumed: prototype, Google Play matrix, age gate |
| Brand & Product Design | PROJECT NEXT brand ve ürün tasarımı | docs/design/ | Resumed: name re-scoring, Fuel/XP copy, RTL notes |
| Challenge Engine | PROJECT NEXT Challenge Engine Design | docs/challenge/ | Resumed: 16+ rules, E3 co-design, par parameters |
| Growth & Launch | PROJECT NEXT Growth Strategy | docs/growth/ | Resumed: pricing re-base, E3 alignment, D-022 limits |

## Phase history

| Phase | Started | Closed | Outcome |
|---|---|---|---|
| 0 | 2026-11-24 | 2026-11-24 | Closed — impact report approved (D-029) |
| 1 | 2026-11-24 | 2026-11-26 | Closed conditionally (D-047); items 5 and 7 carried |
| 2 | 2026-11-26 | 2026-11-26 | Closed (D-056); E1/E3 condition moved to Phase 4 gate |
| 3 | 2026-11-26 | 2026-11-26 | Closed conditionally (D-067); partial items carried |
| 4 | 2026-11-26 | 2026-11-27 | Closed (D-070); E1 condition waived for this gate |
| 5 | 2026-11-27 | — | In progress |
