# Apple Compliance Matrix — Project Next

- **Maintainer:** Governance session (rows owned by the listed workstream)
- **Last updated:** 2026-11-24 (Founder Decision Resolution v1.0 applied)
- **Reference:** Apple App Store Review Guidelines and Apple developer privacy documentation. Guideline numbers below were written from working knowledge and **must be re-checked against the current published guidelines** before any row is marked Verified.

> This matrix is an engineering checklist, not legal advice. Privacy policy and health-data obligations should also be reviewed by qualified counsel before release.

Status values: `Not assessed` → `Applies` / `N/A` → `Implemented` → `Verified` (evidence link required).

| ID | Area | Guideline / requirement | Relevant features | Owner | Status | Evidence |
|---|---|---|---|---|---|---|
| AC-001 | Physical harm / health accuracy | 1.4.1 — health apps must not give inaccurate data or encourage harmful behaviour | Fuel, challenges, personal nutrition XP (D-011, D-017); see CHALLENGE_RULES §12 | C1/B1 | Applies | |
| AC-002 | User-generated content | 1.2 — filtering, reporting, blocking, contact info | Crews, any chat/feeds | C/E | Not assessed | |
| AC-003 | Data collection and storage | 5.1.1 — privacy policy, consent, data minimisation | All | E1 | Not assessed | |
| AC-004 | Account deletion | 5.1.1(v) — in-app account deletion if accounts can be created | Profile | E | Not assessed | |
| AC-005 | Data use and sharing | 5.1.2 — no sharing of personal data without permission | Analytics, Crews | E/G | Not assessed | |
| AC-006 | Health data | 5.1.3 — health data not for advertising/data mining; no HealthKit data in iCloud; HealthKit rules | Track (HealthKit, D-019), Fuel | E1 | Applies | |
| AC-007 | App Tracking Transparency | ATT prompt required before tracking across apps | Analytics, ads | G/E | Not assessed | |
| AC-008 | Privacy Nutrition Labels | App Store Connect privacy disclosures must match actual collection | All | E/G | Not assessed | |
| AC-009 | Privacy manifest | `PrivacyInfo.xcprivacy` incl. required-reason APIs and third-party SDK manifests | Flutter iOS build, plugins | E | Not assessed | |
| AC-010 | Sign in with Apple | 4.8 — required equivalent option if third-party/social login offered | Auth | E | Not assessed | |
| AC-011 | In-app purchase | 3.1.1 — digital content/subscriptions via IAP; 3.1.2 auto-renewable subscription disclosures | Freemium premium tier (D-021); not needed for free Private Beta | G/E | Applies (post-beta) | |
| AC-012 | Contests / prizes | 5.3 — sweepstakes and contest rules | Arena (RK-009); see CHALLENGE_RULES §12 (no prizes, P9/CD-004) | C1/G1 | Applies | |
| AC-013 | Minimum functionality / completeness | 2.1, 4.2 — no placeholder content, complete features at review | All | All | Not assessed | |
| AC-014 | Permission purpose strings | Info.plist usage descriptions (`NSHealthShareUsageDescription`, camera, motion) clear and accurate | Track (HealthKit read), Fuel (barcode/photo) | E/B | Applies | |
| AC-015 | HealthKit entitlement and capability | HealthKit capability enabled; request only the D-019 data types (steps, workouts, duration, distance); app must handle denied/partial authorization (read status is not disclosed by iOS) | Track | E1 | Applies (new, D-019) | |
| AC-016 | HealthKit as a primary feature | 2.5.1 / HealthKit guidance — HealthKit used only for health/fitness purposes, clearly disclosed in the app's marketing text and UI | Track, store listing | E1/G | Applies (new) | |
| AC-017 | Sharing health-derived data with other users | Explicit, specific, revocable consent before Crew members see health-derived progress (5.1.1, 5.1.3) | Crews, challenges (CHALLENGE_RULES §5.4 step 5) | C/E | Applies (new) | |
| AC-018 | Age rating and minors | Age rating questionnaire; health + social + competition; minimum age decision OQ-010/OD-06 | All | G/C | Not assessed (new) | |

**Google Play is now required** because D-019 brings Health Connect into v1: Play Console Health Connect permission declaration, Health apps declaration and Data safety form. A separate `GOOGLE_PLAY_COMPLIANCE_MATRIX.md` is needed (owner: E1); not created yet.
