# Google Play Compliance Matrix — Project Next

- **Maintainer:** Engineering workstream (E1), file created with governance permission (2026-11-24). Rows owned by the listed workstream.
- **Last updated:** 2026-11-24
- **Reference:** Google Play Developer Policy Center, Play Console Help and Android Health Connect publishing docs, as read on 2026-11-24 (sources below). Policy text changes often: **re-check every row against the live policy before marking it Verified.**
- **Scope driver:** D-019 (Health Connect in v1: steps, workouts, duration, distance; read-only), D-017, D-021 (freemium), D-025 (global regions), D-027 (16+).

> Engineering checklist, not legal advice. Privacy policy and health-data obligations need review by qualified counsel.

Status values: `Not assessed` → `Applies` / `N/A` → `Implemented` → `Verified` (evidence link required).

| ID | Area | Requirement (summary) | Relevant features | Owner | Status | Evidence |
|---|---|---|---|---|---|---|
| GP-001 | **Health apps declaration** | Every app on Google Play (closed, open and production tracks) completes the Health apps declaration under Policy → App content, even with no health features. Project Next declares fitness/activity and nutrition features | All | E1/G1 | Applies | |
| GP-002 | **Health Connect permissions declaration** | The Health Connect questions in the Health apps declaration list each requested Health Connect data type with a justification. Planned v1 read permissions: steps, exercise (workouts), distance. Re-file whenever a data type is added or removed | Track (D-019) | E1 | Applies | |
| GP-003 | Health Connect data minimisation | Request only data types needed for core features. No heart rate or sleep, and no write-back in v1 (HEALTH_PLATFORM_INTEGRATION.md §3) | Track | E1 | Applies | |
| GP-004 | Health Connect privacy-policy surface | The privacy policy linked in the store listing must be the one shown from Health Connect. App provides the permissions-rationale activity / intent required by Health Connect | Track, Profile | E1/G1 | Applies | |
| GP-005 | Health Connect history and background access | Reading data older than 30 days needs the history permission; background reads need the background permission. v1 plan: foreground sync only, no history permission unless the feasibility study shows a need | Track | E1 | Applies | |
| GP-006 | Activity Recognition / Body Sensors | Separate from Health Connect and declared separately if used. v1 plan: not used | Track | E1 | N/A (planned) | |
| GP-007 | **Data safety section** | Declare all collected and shared data (health & fitness, personal info, app activity, identifiers), encryption in transit, and deletion option. Answers generated from the data inventory (PRIVACY_BY_DEFAULT.md §6) | All | E1/G1 | Applies | |
| GP-008 | User Data policy: personal and sensitive data | Health Connect data is personal and sensitive user data. Prominent disclosure and consent before collection; no sale; limited use | Track, Fuel | E1 | Applies | |
| GP-009 | Account deletion | Apps with account creation offer in-app deletion and a web link to request deletion; the link is declared in Play Console | Profile | E1 | Applies | |
| GP-010 | Target audience and age | Target audience declared as 16+ (D-027). App not designed for children, so the Families policy should not apply. Confirm the content rating questionnaire (IARC) | All | G1/C1 | Applies | |
| GP-011 | Health and medical claims | No medical claims or medical device functionality. Watch the announced EU medical-device-related policy updates | Fuel, Track, store listing | B1/G1 | Applies | |
| GP-012 | Payments | Digital subscriptions through Google Play Billing, subject to regional alternative-billing programs (D-021) | Monetization | G1/E1 | Applies | |
| GP-013 | User-generated content | Crews and invitations: reporting, blocking, moderation, terms against objectionable content | Crews | C/E | Applies | |
| GP-014 | Target API level | New apps and updates must target the API level Google currently requires. The `health` plugin (v14) already needs compileSdk 37 and AGP 9.1 (stated in its changelog) | Build | E1 | Applies | |
| GP-015 | Real-device verification | No physical Android device (D-026, RK-021). Health Connect behaviour not yet verified, so release readiness needs a real device before Phase 5 | Track | E1/Founder | Open | |

## Sources (read 2026-11-24)

- [Health apps declaration — Play Console Help](https://support.google.com/googleplay/android-developer/answer/14738291)
- [Health Connect policy requirement FAQs](https://support.google.com/googleplay/android-developer/answer/12991134)
- [Publish your health app on Google Play — Android Developers](https://developer.android.com/health-and-fitness/health-connect/publish)
- [Declare access to Health Connect data types — Android Developers](https://developer.android.com/health-and-fitness/guides/health-connect/publish/declare-access)
- [Health Connect policy (Play Console Help)](https://support.google.com/googleplay/android-developer/answer/13996367)
