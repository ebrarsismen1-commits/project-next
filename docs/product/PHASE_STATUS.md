# Phase Status — Project Next

- **Maintainer:** Governance session
- **Last updated:** 2026-11-26

## Current phase

**Phase 1 — Product definition and validation** · Opened 2026-11-24 (D-029) · Gate status: `In progress`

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
| 9 | Phase 1 end report | Governance | Per D-010 end-of-phase protocol | Proposed: [PHASE_1_END_REPORT.md](PHASE_1_END_REPORT.md), awaiting Founder gate decision |

### Risks and assumptions for this phase
- Interviews cannot start until consent text is legally reviewed and outreach is approved (D-022, RK-017).
- Brand name may change after trademark search (RK-018); B2 limited to name-independent work until clearance (D-032).
- Pending Founder spend approvals: trademark search (OQ-009), Arabic+Turkish font licence for B2 (DD-014), native-speaker reviewers, interview incentives.
- Feasibility results from emulator do not prove Android device behaviour (RK-021).

### Workstream sessions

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
| 1 | 2026-11-24 | — | In progress |
