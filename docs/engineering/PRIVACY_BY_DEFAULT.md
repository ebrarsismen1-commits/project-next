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
| **I — Identity** | Email, password hash, sessions, IP addresses | Owner only | `identity` schema; IP addresses kept only for a short, fixed security retention window |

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
| Account deletion (AC-004) | In-app request → immediate deactivation → hard delete of S/A/P/I data within a defined window (proposal: 30 days, so a mistaken deletion can be undone). Leaderboard entries are anonymised so challenge history stays consistent for others. Backups expire on their normal rotation. |
| Data export | User can request a machine-readable export (JSON) of their data |
| Consent revoked | Processing stops; offer to delete the affected class |
| Inactive accounts | Retention policy TBD with counsel |

## 6. Verification plan (Phase 3+)

- Authorization tests: every endpoint × {owner, friend, crew member, stranger, blocked user}.
- A log-scrubbing test proves sensitive fields never appear in logs.
- Privacy Nutrition Label and Google Play Data safety answers are generated from the data inventory, not written by hand.

## 7. Open points for Founder / governance

- Target markets: C1 proposes TR + EU and a minimum age of 18 (OQ-010, OD-06/OD-07). If approved, GDPR applies alongside KVKK, affecting the hosting region and consent design.
- Legal review budget for the privacy notice and health-data classification (spending → Founder).
- Hosting region and cross-border data transfer under KVKK (decided in E4).
