# Privacy by Default — Technical Design

- **Maintainer:** Engineering workstream
- **Status:** `Proposed`. Implements the intent of D-008 / R-003 (Approved). Concrete defaults need Founder approval in Phase 2.
- **Related:** RK-002, AC-003 to AC-009, DD-006 (social visibility defaults), D-017 (nutrition never competitive), D-019 (health platforms in v1)
- **Last updated:** 2026-11-24

> This is an engineering design, not legal advice. Under Turkish KVKK (Law No. 6698), health-related data is generally treated as a special category of personal data, and GDPR applies if EU users are targeted. Whether calorie and macro logs count as health data, and which consent basis applies, must be confirmed by qualified counsel before launch.

## 1. Data classification

| Class | Examples | Default visibility | Storage rule |
|---|---|---|---|
| **S — Sensitive** | Nutrition logs, calorie/macro targets, body weight, height, health-platform imports, heart rate | **Owner only** — never shown to friends or crews, never used in rankings | Separate `fuel` / `track` sensitive tables; field-level encryption for body metrics (§4); excluded from analytics |
| **A — Activity** | Workout type, duration, distance, challenge progress | Owner only by default; shared with crews/friends when the user joins a challenge or opts in (DD-006) | Normal tables; challenge views expose derived progress (e.g. % of personal goal), not raw values |
| **P — Profile** | Display name, avatar, XP level, badges | Friends/crews by default (DD-006); never public by default | Normal tables |
| **I — Identity** | Email (optional, may be an Apple relay address), Apple/Google identities, sessions, IP addresses | Owner only | `identity` schema; IP addresses kept only for a short, fixed security retention window |

## 2. Rules

1. **Deny by default.** Every read endpoint checks ownership or an explicit, recorded share grant. Visibility is never inferred from friendship alone.
2. **Derived, not raw.** Shared challenge views use personal-goal-relative progress. This matches the product's own-baseline scoring and avoids exposing absolute values.
3. **Nutrition never ranks users** (D-017, RK-001). `fuel` has no interface to `arena`. Personal nutrition-logging XP (allowed by D-017) receives only "logged on day X" events, never nutrient values, and is visible only to the owner.
4. **Data minimisation.** Collect only fields that a shipped feature uses. Optional body metrics are opt-in and are not needed to sign up.
5. **No sensitive data in logs, analytics, crash reports or push notification payloads.** Enforced by a logging filter and code review, and tested.
6. **No advertising or data mining with health data** (Apple 5.1.3 / AC-006). No ad SDKs in v1 (relevant to AC-007 ATT).

## 3. Consent model

- Separate, explicit, revocable consent records (`identity.consents`: purpose, version, granted_at, revoked_at) for:
  - processing sensitive class S data
  - each health-platform data type, if OQ-003 is yes
  - optional analytics
- The privacy notice version is stored with each consent. Revoking consent stops processing and offers deletion of the affected data.

## 4. Security controls

| Control | Design |
|---|---|
| Transport | TLS only in staging/prod; HSTS |
| At rest | Managed Postgres storage encryption (E4); application-level envelope encryption for body metrics and health-platform imports, with the key outside the database |
| Mobile | Tokens in Keychain/Keystore-backed secure storage; no sensitive data in shared preferences; offline caches in the app sandbox only; privacy screen in the app switcher is a Phase 3 option |
| Access | Least-privilege DB roles; production DB access audited; no shared admin accounts |
| Secrets | gitleaks in pre-commit and CI; `.env` git-ignored |

## 5. Data lifecycle

| Event | Behaviour |
|---|---|
| Account deletion (AC-004, GP-009, D-043) | In-app request → **re-authentication** → **export offer** (JSON, same as data export) → immediate deactivation (hidden from Crews and friends, sessions revoked) → **30-day recovery window**, clearly disclosed with the exact purge date → hard delete of S/A/P/I data. Signing in during the window cancels the deletion. Leaderboard entries are anonymised so challenge history stays consistent for others. Backups expire on their normal rotation. The window length needs a legal check per region (some laws expect deletion "without undue delay"). A web deletion-request link is also provided for Google Play. |
| Data export | User can request a machine-readable export (JSON) of their data |
| Consent revoked | Processing stops; offer to delete the affected class |
| Inactive accounts | Retention policy TBD with counsel |

## 6. Verification plan (Phase 3+)

- Authorization tests: every endpoint × {owner, friend, crew member, stranger, blocked user}.
- A log-scrubbing test proves sensitive fields never appear in logs.
- Privacy Nutrition Label and Google Play Data safety answers are generated from the data inventory, not written by hand.

## 7. Age gate (D-027: 16+)

| Item | Design |
|---|---|
| Collection | Date of birth (month + year is enough) asked **before** account creation and before any health or nutrition data is entered. No pre-filled default, no hint of the "right" answer |
| Under 16 | Sign-up is refused with a neutral message. Only a non-identifying flag and a timestamp are kept on the device, so the screen can't be retried immediately with another date. No account and no server-side record of the refused birth date |
| Storage | Store `birth_year_month` only (class I). The age is not shown to other users |
| 16–17 (proposal, per RK-022) | Stricter defaults: no discovery by strangers (invite-only Crews), nutrition logging without calorie targets or deficit framing, no marketing consent pre-selected. Rules owned by C/B, enforced server-side by an `is_minor` derived flag |
| Regional consent age | Where the local digital-consent age for processing health-type data is above 16, or parental consent is required for minors, either raise the regional minimum or block sign-up there. **Needs counsel per region** (RK-020, RK-022) |
| Stores | Apple age rating and Google Play target audience / IARC answers must match 16+ (AC-018, GP-010) |
| Limits | Self-declared age can't be verified. The gate meets the "reasonable steps" bar only with counsel's sign-off |

## 8. Multi-region privacy (D-025: TR, Europe, Americas, Arab countries)

Design for the strictest common baseline, then add regional switches. The legal mapping below is an engineering starting list, not legal advice; each row needs counsel.

| Region | Laws to assess (non-exhaustive) | Engineering impact |
|---|---|---|
| Turkey | KVKK; cross-border transfer rules | Explicit consent for special-category data; transfer mechanism if hosting is outside Turkey; data controller registration (VERBİS) to check |
| EU / EEA, UK | GDPR / UK GDPR | Art. 9 explicit consent for health data; DPIA; data subject rights (access, export, erasure, objection); EU representative if no EU establishment; transfer safeguards |
| United States | State consumer-health-data laws (e.g. Washington My Health My Data Act), state privacy laws, FTC Health Breach Notification Rule; COPPA does not apply at 16+ but age assurance matters | Separate consumer-health-data consent and privacy notice; no sale of health data; breach-notification process |
| Canada, Latin America | PIPEDA / provincial laws; Brazil LGPD and others | Consent records and data subject rights already covered by the baseline; check local representative or registration duties |
| Gulf / Arab countries | e.g. Saudi PDPL, UAE PDPL, Qatar, Bahrain laws; possible data-localisation rules for health data | Hosting region and transfer rules may require in-region storage for some markets. Decision before E4 hosting choice |

Technical consequences:
1. **Region attribute per account** (`identity.users.data_region`, set at sign-up from store country + user confirmation). Consent texts, minimum age and feature flags are selected per region.
2. **Versioned, per-region consent records** (§3) so one account can prove which notice it accepted.
3. **Data residency option:** keep the schema region-agnostic so a second database region can be added if a market requires localisation. Until counsel confirms, one primary region plus documented transfer safeguards.
4. **Data subject rights endpoints** (export, delete, correct, withdraw consent) built once, available in every region.
5. **Localisation:** all consent and privacy screens are translatable, including Arabic RTL. Legal texts are versioned documents, not hard-coded strings.
6. **Store availability:** the Founder can launch region by region (RK-020 mitigation). The backend enforces the allowed-regions list.

## 9. D-043 requirements (Proposed technical design)

| Item | Design |
|---|---|
| Optional personal calorie/macro target | Adults only (server rejects it when `is_minor`). Off by default; stored as class S in `fuel.targets`, owner-only. **Lower bound** is a server-side validation constant, proposed jointly with C and set only after the health-safety review (RK-026). No value is chosen by Engineering alone. No deficit, "remaining" or "over" fields in the API, so the UI can't show that framing |
| Crew communication | **No free-text chat in v1.** The API offers only structured interactions (e.g. fixed reactions), so there is no UGC message store to moderate. Display names and Crew names remain UGC and need reporting/blocking (AC-002, GP-013) |
| Account deletion | 30-day recovery window, re-auth and export offer (§5) |
| Permission purpose strings | iOS: `NSHealthShareUsageDescription` (read-only) and `NSCameraUsageDescription` (barcode scanning) only. **No** `NSHealthUpdateUsageDescription` and **no** `NSMotionUsageDescription`. Android: Health Connect read permissions only, plus `CAMERA`. The `health` plugin README asks for both Health keys; the production app must confirm that omitting the update key is accepted when no write access is requested (to verify in Phase 3; the prototype included it only for simulator seeding) |

## 11. Data map: class, retention, export and deletion per table (Phase 2 deliverable 4)

Tables are from DATABASE_SCHEMA.md. Retention periods are **proposals** pending legal review per region (§8). "Purge" = the 30-day post-deletion purge (§5).

| Table | Class | Visible to | Retention while account active | In export | On account purge |
|---|---|---|---|---|---|
| `identity.users` | I | Owner | Account lifetime | Yes (minus internal flags) | Delete |
| `identity.user_identities` | I | Owner (linked providers list) | Account lifetime; Apple refresh token until revoked at deletion | Provider names + linked dates (no tokens) | Revoke Apple/Google grant, then delete |
| `identity.sessions` | I | Owner (device list) | Expiry + 30 days; `last_ip` 30 days | Device labels only | Delete |
| `identity.auth_nonces` | I | Nobody | ~10 min, then deleted | No | Expires |
| `identity.apple_notifications` | I | Nobody | 90 days | No | Delete rows for the user |
| `identity.consents` | I | Owner | Account lifetime + legally required proof period (TBD with counsel) | Yes | Keep minimal proof record only if counsel requires; else delete |
| `identity.data_exports` | I | Owner | File 7 days, row 30 days | — | Delete |
| `social.profiles` | P | Friends / Crew | Account lifetime | Yes | Delete |
| `social.friendships`, `blocks` | P | Owner (+ counterpart for friendship) | Account lifetime | Yes | Delete |
| `social.crews` | P | Members | While ≥ 1 member | Crews created by user | Ownership transfers; crew deleted when empty |
| `social.crew_members`, `invitations`, `reactions` | P | Members | Invitations: expiry + 30 days | Yes | Delete |
| `track.activities`, `activity_versions` | A | Owner; goal-relative progress to challenge participants | Account lifetime (user can delete any time) | Yes | Delete |
| `track.step_samples` | A | Owner | 60 days (engine need: grace snapshot, DATA_MODEL §3.3) | Yes | Delete |
| `track.daily_steps` | A | Owner; derived progress in challenges | Account lifetime (par needs ≥ 180 days) | Yes | Delete |
| `fuel.food_logs`, `custom_foods` | S | **Owner only** | Account lifetime (user can delete any time) | Yes | Delete |
| `fuel.nutrition_targets` | S | **Owner only** | Until disabled | Yes | Delete |
| `fuel.nutrition_log_days` | S | Owner; read by `progression` service only | Account lifetime | Yes | Delete |
| `arena.participants`, `contributions`, `results` | A | Challenge participants (goal-relative) | Challenge history kept for the account lifetime | Yes (own rows) | **Anonymise** (pseudonym per challenge, OD-10; legal check) |
| `arena.disputes` | A | Parties to the dispute | Challenge FINAL + 90 days | Own disputes | Anonymise |
| `arena.engine_audit` | A | Internal (hashed payloads) | 13 months | No | Already pseudonymous; keep |
| `progression.xp_ledger`, `xp_daily`, `user_badges` | P | Owner; level visible to friends/Crew | Account lifetime | Yes | Delete |
| `moderation.reports`, `moderation_actions` | P | Moderators | 12 months after resolution | Own reports | Reporter link removed; content kept for safety record |
| `core.idempotency_keys` | I | Nobody | 24 h | No | Expires |
| Application logs | — | Engineers | 30 days; no health, nutrition or token values (§2 rule 5) | No | Expire |
| Backups | all | Nobody (encrypted) | Rolling (proposal 30 days) | No | Expire; purge list re-applied on restore |

**Export format:** one JSON archive per user with one file per module, produced by the `/me/exports` job (openapi-v1.draft.yaml) and offered before deletion (R-023).

## 12. Open points for Founder / governance

- Legal review per region for health-data consent, minimum age and transfer rules (RK-020, RK-022). External and possibly paid → Founder.
- Hosting region strategy (single region vs per-region) before E4.
- Whether to launch all D-025 regions at once or in phases.
- Legal review budget for the privacy notice and health-data classification (spending → Founder).
- Hosting region and cross-border data transfer under KVKK (decided in E4).
