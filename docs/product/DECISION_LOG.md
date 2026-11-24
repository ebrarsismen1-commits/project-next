# Decision Log — Project Next

- **Maintainer:** Governance session (Founder is the only approver)
- **Last updated:** 2026-11-24
- **Status lifecycle:** see [../README.md](../README.md#decision-status-lifecycle)

Rules: entries are append-only. To change an `Approved` decision, file a Change Request ([template](../governance/CHANGE_REQUEST_TEMPLATE.md)) and mark the old entry `Superseded by D-XXX`.

## Decisions

Source for D-001 to D-012: Founder governance brief, 2026-11-24.

| ID | Decision | Category | Status | Date | Notes |
|---|---|---|---|---|---|
| D-001 | Product is a challenge-first fitness and nutrition platform | Product | Approved | 2026-11-24 | |
| D-002 | Ship on iOS and Android | Product | Approved | 2026-11-24 | |
| D-003 | Mobile client built with Flutter | Architecture | Approved | 2026-11-24 | |
| D-004 | Backend built with FastAPI | Architecture | Approved | 2026-11-24 | |
| D-005 | Database is PostgreSQL | Architecture | Approved | 2026-11-24 | |
| D-006 | Core tabs: Home, Arena, Track, Fuel, Profile | Product | Approved | 2026-11-24 | Tab purposes not yet defined (PRD §2) |
| D-007 | Calorie and macro tracking mandatory for initial public release | Release | Approved | 2026-11-24 | See OQ-001 |
| D-008 | Health and nutrition data private by default | Privacy | Approved | 2026-11-24 | Concrete defaults TBD in Phase 2 |
| D-009 | Apple compliance maintained throughout development | Compliance | Approved | 2026-11-24 | Tracked in compliance matrix |
| D-010 | Phase gate protocol and Founder final authority | Governance | Approved | 2026-11-24 | |
| D-011 | No competitive calorie restriction or rapid weight-loss mechanics | Challenge rules | Approved | 2026-11-24 | Interpretation: OQ-001 |
| D-012 | No legacy BI branding or workflows | Brand | Approved | 2026-11-24 | Definition: OQ-004 |
| D-013 | Founder communication in Turkish; code, docs, identifiers, commits in English | Governance | Approved | 2026-11-24 | |
| D-014 | Shared docs use statuses Proposed / Approved / Implemented / Verified / Open / Rejected / Superseded | Governance | Proposed | 2026-11-24 | Defined in docs/README.md |
| D-015 | Governance session coordinates the workstream sessions (E, B, C, G): answers their questions and makes routine operational decisions. Escalates to Founder only: scope, brand direction, architecture, challenge rules, monetization/pricing, release requirements, spending, external communication, unresolved cross-workstream conflicts | Governance | Approved | 2026-11-24 | Founder instruction in governance session |
| D-016 | Single repository `~/Developer/project-next`. Each workstream writes only to its own folder (`docs/engineering`, `docs/design`, `docs/challenge`, `docs/growth`); shared docs are edited only by the governance session; workstream sessions do not create/switch branches or commit — governance session commits | Governance | Approved | 2026-11-24 | Decided by governance session under D-015; resolves OQ-005 |

## Open questions (Founder resolution required)

| ID | Question | Raised by | Options / recommendation | Blocks | Status |
|---|---|---|---|---|---|
| OQ-001 | May nutrition data (calories, macros) feed challenges, scores or leaderboards? | Governance session | **Recommended:** nutrition data never ranks users against each other; at most private consistency/logging streaks. Alternative: no link between Fuel and Arena at all. | C1–C4 challenge rules, B design | Open |
| OQ-002 | Are Cross-Sport Challenges and Crews approved as primary differentiators, or still proposals to validate? | Governance session | Approve now / validate in Phase 1 first | PRD R-007, R-008; Phase 4 scope | Open |
| OQ-003 | Will the iOS app integrate Apple HealthKit (and Android Health Connect) in v1? | Governance session | Changes privacy policy, guideline 5.1.3 obligations and data model | E1 architecture, compliance matrix | Open |
| OQ-004 | What exactly counts as "legacy BI branding or workflows"? | Governance session | Founder to list names, assets, flows to exclude | B1 brand work | Open |
| OQ-005 | Which session/agent maintains each shared document? | Governance session | **Recommended:** one governance maintainer for shared docs; workstreams add `Proposed` entries only | All workstreams (avoids edit conflicts) | Resolved by D-016 |
| OQ-006 | Monetization model for v1 (free, subscription, other)? | Governance session | Determines Apple 3.1 obligations. G1 evidence (docs/growth/MARKET_RESEARCH.md, 2026-11-24, unverified by governance): TR App Store competitor prices ~₺30–135/month; most H&F subscriptions annual; freemium conversion ~2–4%. G1 recommends dropping ₺199 from test set | G, E, compliance | Open |
| OQ-007 | Approve G1 validation spend and external activity: ₺5,000 cap, ~6 weeks; real-person interviews (E1), manual WhatsApp Crew test (E3), public waitlist page (E2), no-payment "Founding Pro" reservation (E4) | G1 via governance | Desk research (E0) and material preparation approved by governance under D-015; spend, recruiting, publishing need Founder | G1, legal (KVKK consent) | Open |
| OQ-008 | Brand positioning: A "The Fair Race" (compete against your own baseline / "par") vs B "Crew Engine" vs C "Whole-Athlete System" | B1 via governance | B1 recommends A (docs/design/brand/BRAND_STRATEGY.md). Audience assumptions are unvalidated [A] | B2, G, PRD §1 | Open |
| OQ-009 | Brand name, and approval to pay for a professional trademark search (USPTO/EUIPO/TÜRKPATENT, classes 9/41/42/44) before B2 | B1 via governance | Shortlist: OnPar 78, Evenfield 78, Crossline 69, Heats 69, Overlap 66 (docs/design/brand/NAMING_MATRIX.md). B1 recommends OnPar. Known conflicts: Mayo Clinic "OnPar" + onparapp.com; "Even Field®" registered. Nothing legally cleared | B2, G launch | Open |

## Change Requests

None yet.
