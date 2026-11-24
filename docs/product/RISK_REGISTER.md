# Risk Register — Project Next

- **Maintainer:** Governance session
- **Last updated:** 2026-11-24 (Founder Decision Resolution v1.0 applied)

Likelihood and impact: Low / Medium / High. Qualitative judgments, not measured values.

| ID | Risk | Likelihood | Impact | Mitigation | Owner | Status |
|---|---|---|---|---|---|---|
| RK-001 | Challenge mechanics reward under-eating or rapid weight loss, causing user harm and store rejection (guideline 1.4.1) | Low | High | D-017 now binding; CHALLENGE_RULES R-SAFE-1..3 and CD-003; copy review of words-to-avoid list | C1 | Mitigated by decision; verify in C2 and copy review |
| RK-002 | Health/nutrition data exposure or over-collection (privacy, GDPR/KVKK, Apple 5.1) | Medium | High | Privacy-by-default design in Phase 2; data minimisation; encryption; no ad-tracking of health data. Scope grows with D-019 | E1 | Open |
| RK-003 | Multiple agents edit shared docs concurrently, causing lost or contradictory decisions | Medium | Medium | D-016 single maintainer; append-only decision log; git history | Governance | Mitigated |
| RK-004 | Differentiators (Cross-Sport Challenges, Crews) unvalidated with real users | Medium | High | D-018: G+C joint validation; revise mechanism first on negative results | G1/C1 | Open |
| RK-005 | Crews introduce user-generated content and social risk (harassment, moderation) — guideline 1.2 | Medium | Medium | Reporting, blocking, moderation design (CHALLENGE_RULES R-DISP-*; C3) before Crews ship | C/E | Open |
| RK-006 | Food database licensing and accuracy for calorie/macro tracking | Medium | High | E1 to evaluate data sources and licences in Phase 2 | E1 | Open |
| RK-007 | Scope too large for initial release | High | High | Raised from Medium: D-019 adds two platform health integrations. Offsets: no dietitian panel, GPS or watch apps. Founder-approved v1 cut list needed before Phase 3 | Founder | Open |
| RK-008 | Legacy BI branding or components leak into new product | Low | Medium | D-020 defines the boundary; any legacy code reuse needs technical review + Founder approval | B1/E1 | Mitigated by decision |
| RK-009 | Prize-based challenges classified as contests/gambling (guideline 5.3) | Low | High | No real-money or prize challenges without Founder approval and legal review | C1/G1 | Open |
| RK-010 | Category saturation: cross-sport scoring already offered by Montera, FitHalo, GoJoe, GymRats; weak differentiation and App Review 4.3 exposure | Medium | High | Differentiate on own-baseline scoring, transparent scoring, private integrated Fuel; validate in G+C experiments | B1/G1 | Open |
| RK-011 | Baseline sandbagging: users set low baselines/targets to win own-baseline challenges | Medium | High | C1 locks targets at window start (R-LOCK-2); C2/C3 calibration period, change limits, anomaly checks | C1 | Open |
| RK-012 | HealthKit / Health Connect feasibility: permission denial rates, device/OS fragmentation, background sync limits, Health Connect availability on older Android | Medium | High | E1 feasibility study in Phase 1 before committing build estimates; manual logging as fallback (D-019) | E1 | Open (new, D-019) |
| RK-013 | Duplicate activity counting across sources (manual + HealthKit + Health Connect + third-party apps writing to them) inflates challenge scores | High | High | Source metadata retained (D-019); raw rows kept with `merged_into_id`; precedence rules decided jointly by E1 and C3; overlap merging (CHALLENGE_RULES ACTIVE_MINUTES) | E1/C3 | Open (new) |
| RK-014 | Device data treated as trustworthy when it can be spoofed or written by other apps | Medium | Medium | D-019: device data not automatically fraud-proof; C3 trust model | C3 | Open (new) |
| RK-015 | Personal nutrition XP drifts into compulsive-logging incentives (daily streaks, loss framing) | Medium | High | D-017 prohibits it; daily XP cap; no streak-loss mechanics (CHALLENGE_RULES R-CON-6, R-XP-4/5); B copy review | C1/B1 | Open (new) |
| RK-016 | Freemium unit economics: generous free tier + 2–4% expected conversion + store commission may not sustain costs | Medium | High | G pricing experiments (D-021) incl. platform fees and unit economics before public launch | G1 | Open (new) |
| RK-017 | Interview and waitlist data collected without valid KVKK/GDPR consent | Medium | High | Consent text drafted (E1_INTERVIEW_KIT.md) but legal review required before use; no publication before data terms approved (D-022) | G1 | Open (new) |
| RK-018 | Brand name conflict (Mayo Clinic "OnPar", "Even Field®") forces late rename after identity work | Medium | High | Trademark search before any B2 spend (OQ-009) | B1 | Open |
| RK-020 | Multi-region launch (D-025) multiplies privacy/health-data law obligations (KVKK, GDPR, US state laws e.g. health-data statutes, Gulf PDPLs) and localisation work (Arabic RTL) | High | High | Region-by-region legal review before launch; phased store availability option; localisation built into design system from B2 | Founder/G1/E1 | Open (new) |
| RK-021 | No physical Android device: Health Connect behaviour verified only on emulator | Medium | Medium | Acquire or borrow an Android test device before Phase 5 (needs Founder approval if purchased) | E1 | Open (new) |
| RK-022 | 16+ minimum age (D-027) with health data and social competition: digital-consent age varies by region (GDPR member states 13–16; US COPPA <13; KVKK and Gulf laws may require parental consent for minors' special-category data); Apple age rating impact | Medium | High | Age gate at signup; per-region legal check; consider stricter defaults for 16–17 (no public Crew discovery, nutrition features without targets) | E1/C1/Founder | Open (new) |
| RK-023 | TürKomp reuse rights unknown; best Turkish generic-food source may be commercially unusable (contact deferred, D-024) | Medium | High | Own curated TR core as fallback; request permission when Founder approves contact | E1 | Open (from E P-1) |
| RK-024 | Open Food Facts ODbL share-alike obligations if a derived database is made public | Low | Medium | Keep OFF data in a separate table, attribute, legal check | E1 | Open (from E P-2) |
| RK-025 | First-party auth: we own security-critical code (password reset, tokens, rate limiting) | Medium | High | Threat model in E2; standard libraries only; security review; auth decision ADR-0006 at Phase 2 gate | E1 | Open (from E P-3) |
| RK-019 | Growth E3 concierge scoring (minutes × intensity) contradicts Challenge Engine principle P1 (goal achievement, not volume), so experiment results don't transfer to the product | High | Medium | Governance directed G to align E3 with CHALLENGE_RULES modes (D-018 joint validation) | G1/C1 | Open (new) |
