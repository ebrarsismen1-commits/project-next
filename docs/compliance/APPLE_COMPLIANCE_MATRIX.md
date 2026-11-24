# Apple Compliance Matrix — Project Next

- **Maintainer:** Governance session (rows owned by the listed workstream)
- **Last updated:** 2026-11-24
- **Reference:** Apple App Store Review Guidelines and Apple developer privacy documentation. Guideline numbers below were written from working knowledge and **must be re-checked against the current published guidelines** before any row is marked Verified.

> This matrix is an engineering checklist, not legal advice. Privacy policy and health-data obligations should also be reviewed by qualified counsel before release.

Status values: `Not assessed` → `Applies` / `N/A` → `Implemented` → `Verified` (evidence link required).

| ID | Area | Guideline / requirement | Relevant features | Owner | Status | Evidence |
|---|---|---|---|---|---|---|
| AC-001 | Physical harm / health accuracy | 1.4.1 — health apps must not give inaccurate data or encourage harmful behaviour | Fuel, challenges (D-011) | C1/B1 | Not assessed | |
| AC-002 | User-generated content | 1.2 — filtering, reporting, blocking, contact info | Crews, any chat/feeds | C/E | Not assessed | |
| AC-003 | Data collection and storage | 5.1.1 — privacy policy, consent, data minimisation | All | E1 | Not assessed | |
| AC-004 | Account deletion | 5.1.1(v) — in-app account deletion if accounts can be created | Profile | E | Not assessed | |
| AC-005 | Data use and sharing | 5.1.2 — no sharing of personal data without permission | Analytics, Crews | E/G | Not assessed | |
| AC-006 | Health data | 5.1.3 — health data not for advertising/data mining; HealthKit rules | Track, Fuel (OQ-003) | E1 | Not assessed | |
| AC-007 | App Tracking Transparency | ATT prompt required before tracking across apps | Analytics, ads | G/E | Not assessed | |
| AC-008 | Privacy Nutrition Labels | App Store Connect privacy disclosures must match actual collection | All | E/G | Not assessed | |
| AC-009 | Privacy manifest | `PrivacyInfo.xcprivacy` incl. required-reason APIs and third-party SDK manifests | Flutter iOS build, plugins | E | Not assessed | |
| AC-010 | Sign in with Apple | 4.8 — required equivalent option if third-party/social login offered | Auth | E | Not assessed | |
| AC-011 | In-app purchase | 3.1.1 — digital content/subscriptions via IAP | Monetization (OQ-006) | G/E | Not assessed | |
| AC-012 | Contests / prizes | 5.3 — sweepstakes and contest rules | Arena (RK-009) | C1/G1 | Not assessed | |
| AC-013 | Minimum functionality / completeness | 2.1, 4.2 — no placeholder content, complete features at review | All | All | Not assessed | |
| AC-014 | Permission purpose strings | Info.plist usage descriptions (camera, health, location, motion) clear and accurate | Track, Fuel (barcode/photo) | E/B | Not assessed | |

Android/Google Play equivalents (Data safety form, Health Connect policy) are not in scope of this file; propose a separate matrix if needed.
