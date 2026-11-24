# Risk Register — Project Next

- **Maintainer:** Governance session
- **Last updated:** 2026-11-24

Likelihood and impact: Low / Medium / High. These are qualitative judgments made at Phase 0, not measured values.

| ID | Risk | Likelihood | Impact | Mitigation | Owner | Status |
|---|---|---|---|---|---|---|
| RK-001 | Challenge mechanics reward under-eating or rapid weight loss, causing user harm and store rejection (guideline 1.4.1) | Medium | High | Resolve OQ-001; C workstream rule review against D-011 before any challenge type ships | C1 | Open |
| RK-002 | Health/nutrition data exposure or over-collection (privacy, GDPR/KVKK, Apple 5.1) | Medium | High | Privacy-by-default design in Phase 2; data minimisation; encryption; no ad-tracking of health data | E1 | Open |
| RK-003 | Multiple agents edit shared docs concurrently, causing lost or contradictory decisions | High | Medium | Single maintainer per shared doc (OQ-005); append-only decision log; git history | Governance | Open |
| RK-004 | Differentiators (Cross-Sport Challenges, Crews) unvalidated with real users | Medium | High | Resolve OQ-002; plan user research in Phase 1 without fabricating results | B1/G1 | Open |
| RK-005 | Crews introduce user-generated content and social risk (harassment, moderation) — guideline 1.2 | Medium | Medium | Reporting, blocking, moderation design before Crews ship | C/E | Open |
| RK-006 | Food database licensing and accuracy for calorie/macro tracking | Medium | High | E1 to evaluate data sources and licences in Phase 2 | E1 | Open |
| RK-007 | Scope too large for initial release (5 tabs + challenges + crews + nutrition) | Medium | High | Founder-approved v1 cut list in Phase 1 | Founder | Open |
| RK-008 | Legacy BI branding leaks into new product due to undefined boundary | Low | Medium | Resolve OQ-004 | B1 | Open |
| RK-010 | Category saturation: cross-sport scoring already offered by Montera, FitHalo, GoJoe, GymRats (B1, BRAND_STRATEGY §2.2); weak differentiation and App Review 4.3 (spam/duplicate) exposure | Medium | High | Differentiate on own-baseline scoring, transparent scoring, private integrated Fuel; validate in G1 E1/E3 | B1/G1 | Open |
| RK-011 | Baseline sandbagging: users enter a low starting baseline to win own-baseline races, undermining the fairness promise | Medium | High | Calibration period; limits on changing baseline mid-challenge; anomaly checks | C1 | Open |
| RK-009 | Prize-based challenges classified as contests/gambling (guideline 5.3) | Low | High | No real-money or prize challenges without Founder approval and legal review | C1/G1 | Open |
