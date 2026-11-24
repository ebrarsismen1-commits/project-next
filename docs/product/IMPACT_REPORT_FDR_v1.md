# Impact Report — Founder Decision Resolution v1.0

- **Prepared by:** Governance session
- **Date:** 2026-11-24
- **Status:** Awaiting Founder review. No phase advances until approved.

## 1. Decisions recorded

| Founder item | Decision Log entry | Status |
|---|---|---|
| OQ-001 Nutrition and competition | D-017 | Approved |
| OQ-002 Cross-Sport Challenges & Crews | D-018 | Approved scope / validation required |
| OQ-003 HealthKit & Health Connect | D-019 | Approved for v1 / feasibility required |
| OQ-004 Legacy BI | D-020 | Approved |
| OQ-006 Pricing | D-021 | Model approved; price experiment required |
| OQ-007 Growth validation | D-022 | Conditional approval |

**OQ-005** was not in the Founder list. It exists in the docs and was already resolved before the list was issued: D-016 (single repo, per-workstream folders, governance session maintains shared docs and commits), decided by the governance session under the Founder's delegation D-015. No new decision was invented. The Founder may override D-016 at any time.

## 2. Documents changed

| File | Change |
|---|---|
| docs/product/DECISION_LOG.md | D-017–D-022 added; OQ-001/002/003/004/007 resolved; OQ-006 partly resolved; OQ-010 added (Challenge OD-01…14); MENA note on OQ-009 |
| docs/product/PRD.md | R-006 widened; R-009–R-017 added; out-of-scope table (dietitian panel, GPS, watch apps) |
| docs/product/MASTER_ROADMAP.md | Phases re-scoped; dependency table recalculated; schedule implications |
| docs/product/RISK_REGISTER.md | RK-001/003/008 downgraded (mitigated by decision); RK-007 raised to High; RK-012–RK-019 added |
| docs/compliance/APPLE_COMPLIANCE_MATRIX.md | AC-001/006/011/014 set to Applies; AC-015–AC-018 added; Google Play matrix now required |
| docs/product/PHASE_STATUS.md | Phase 0 status, workstream state, blockers |

## 3. Requirements impact per workstream

### Engineering (E)
- **New work:** HealthKit + Health Connect feasibility study (D-019): permissions, device/OS compatibility, background sync, duplicate detection across manual/device/third-party sources, privacy, Apple and Google compliance. Output expected: `docs/engineering/HEALTH_INTEGRATIONS_FEASIBILITY.md`.
- **Data model:** `track` must store source metadata (device, app bundle, HealthKit/Health Connect record IDs) for dedup and trust (D-019, RK-013, RK-014).
- **Fuel/Arena boundary:** `fuel` exposes no competitive interface. A narrow interface to `progression` (personal XP only) is now allowed (D-017). Update ARCHITECTURE.md §2 rule 5.
- **Legacy:** no Firebase, no legacy DB, no user-data migration (D-020). Any legacy code reuse → technical review + Founder approval.
- **Compliance:** create `GOOGLE_PLAY_COMPLIANCE_MATRIX.md`; own AC-006, AC-014, AC-015, AC-016.
- **Missing files:** ARCHITECTURE.md links to `PRIVACY_BY_DEFAULT.md` and `FOOD_DATA_SOURCES.md`, which are not in the repo.

### Brand & Product Design (B)
- Fuel UX: private by default and never comparative. Personal nutrition XP/badges are allowed but must not push obsessive logging: no daily streak pressure, no loss framing (D-017, RK-015).
- No island/coin/decoration mechanics or any legacy UI (D-020). Gamification must be designed fresh.
- Track UX: HealthKit/Health Connect permission flows and manual logging (D-019, AC-014).
- Paywall design deferred; the free tier must include calories, macros, activity and challenge participation (D-021).
- B2 remains blocked on OQ-008/OQ-009.

### Challenge Engine (C)
- CHALLENGE_RULES already complies with D-017 (stricter: no nutrition challenge at all). **OD-05 is now answered:** no nutrition challenges; nutrition logging consistency may give personal XP only.
- R-XP-1/2 align with D-017. Add an explicit rule: nutrition XP is excluded from any challenge-visible XP display and from all leaderboards.
- `DEVICE:*` rules become active (D-019). C3 must define trust levels; device data is not fraud-proof.
- D-018: design validation experiments jointly with G (scoring fairness, calibration, Crew size, durations).
- C1 rules draft itself is `Proposed` and needs Founder approval before C2 (scoring) starts.
- OD-01…OD-14 (except OD-05) remain Founder decisions → OQ-010.
- Inputs requested by B for par explainer copy: calibration_days, history_window, par unit per activity type, starter par, anomaly handling, worked examples. These are C2 outputs; B uses placeholders until then.

### Growth & Launch (G)
- **Allowed now:** interview script, consent process, landing page/waitlist *draft*, free/organic methods (D-022).
- **Needs Founder approval each time:** any paid experiment (incl. interview incentives ≤ TRY 500 proposed by G), ads, domain, publication, external communication, recruiting outreach.
- **Blocked:** landing page publication until brand name (OQ-009) and data-collection terms are approved; consent text needs legal review (RK-017).
- Pricing tests: TRY 79.90 / 99.90 / 129.90 monthly + annual + regional options; include platform commission and unit economics (D-021, RK-016). The earlier ₺149–199 hypotheses are superseded.
- **Conflict found and resolved operationally (RK-019):** E3 concierge scoring (minutes × RPE multiplier) ranks volume and intensity. Governance and the Challenge Engine session independently found that it contradicts CHALLENGE_RULES principle P1 (goal achievement, not physiological effort across sports) and positioning option A (own baseline). Under D-018 (joint G+C design), governance directs G to run E3 with the user-facing rules in CHALLENGE_RULES §7.7/§8.7/§9.7 and hypotheses H1–H3 in COMPETITIVE_ANALYSIS §4; the RPE formula may remain only as a labelled comparison variant.

## 4. Phase dependencies and schedule

No calendar dates were committed, so only relative effects are given (see MASTER_ROADMAP.md):
- **Scope up:** two health-platform integrations (largest increase); Google Play compliance track.
- **Scope down:** dietitian panel, live GPS, standalone watch apps, legacy migration.
- **Unblocked:** nutrition boundary in challenge rules, Engineering fuel/arena boundary, G interview preparation.
- **Critical path:** OQ-009 brand name + trademark search → B2 identity → landing page publication → final bundle ID / store registration.
- RK-007 (scope too large) raised to High; a v1 cut list is recommended before Phase 3.

## 5. Remaining blockers

| # | Blocker | Owner | Needs |
|---|---|---|---|
| 1 | Brand positioning (OQ-008) | Founder | Decision |
| 2 | Brand name + paid trademark search (OQ-009) | Founder | Decision + spend approval |
| 3 | C1 challenge rules draft + OD-01…14 (OQ-010) | Founder | Approval (defaults proposed) |
| 4 | Final price (OQ-006) | G experiment → Founder | Experiment results |
| 5 | Legal review of KVKK/GDPR consent text | Founder | Engage counsel (external, possibly paid) |
| 6 | B: free competitor research accounts (dedicated Apple ID / Google account, no purchases) | Founder | Approval (account creation) |
| 7 | B: native-speaker name validation (recruit/pay 2 reviewers per language) | Founder | Approval (external/spend); can wait for OQ-009 |
| 8 | G: interview incentives ≤ TRY 500 and recruiting outreach | Founder | Per-experiment approval (D-022) |
| 9 | `flutter doctor --android-licenses` not yet accepted | Founder | Run command (licence acceptance) |
| 10 | Missing Engineering files (PRIVACY_BY_DEFAULT.md, FOOD_DATA_SOURCES.md) | E | Copy into repo |

## 6. Handoff summary

- **E:** Start the D-019 feasibility study; update the fuel→progression boundary; add the source-metadata model; create the Google Play matrix; copy the missing files.
- **B:** Align Fuel/XP UX with D-017; no legacy mechanics. Hold B2. Account creation and native-speaker reviewers await the Founder.
- **C:** Close OD-05 per D-017; add the nutrition-XP exclusion rule; activate `DEVICE:*` trust design; co-design validation with G.
- **G:** Re-base pricing tests on D-021; align E3 with C rules; prepare free/organic recruiting; no outreach, spend or publication without approval.

## 7. Decisions requested from the Founder

1. Approve this impact report, including governance's handling of OQ-005 (D-016).
2. OQ-008 positioning and OQ-009 name; approve or decline the paid trademark search.
3. OQ-010: approve the C1 rules draft and accept the proposed defaults for OD-01…OD-14 as a batch, or name the ones to change.
4. Legal review route for consent texts.
5. Blockers 6–8: research accounts, native-speaker reviewers, interview incentives.
