# ADR-0006: Authentication and session management

- **Status:** Proposed — **ready for the Phase 2 gate** (Founder approval needed) · **Date:** 2026-11-24, revised 2026-11-26
- **Related:** RK-025 (first-party auth risk), AC-010 (Sign in with Apple), D-020 (no Firebase backend), D-025 (global regions), D-027 (16+), R-023 (deletion), DATABASE_SCHEMA.md §2, openapi-v1.draft.yaml (`/auth/*`)

## Context
v1 needs registration, login, password reset, secure sessions on iOS and Android, account deletion with re-authentication, and an age gate. Health-adjacent data and global regions (KVKK, GDPR, US state laws, Gulf laws) make it important to control where identity data lives. Small team, no paid services without approval.

## Options
| Option | Pros | Cons |
|---|---|---|
| **A. First-party auth in FastAPI (recommended)** | No vendor cost or lock-in; identity data stays in our database and region; one data processor less to disclose; fits D-004/D-020 | We own security-critical code (RK-025): hashing, token rotation, reset flow, rate limiting, email delivery |
| B. Managed identity (Auth0, Firebase Auth, Supabase Auth, Cognito…) | Less security code; MFA and social login built in | Per-user cost at scale; identity data held by a third party (another transfer to justify per region); Firebase conflicts with the spirit of D-020 |
| C. Self-hosted identity server (Keycloak, Ory, Zitadel) | Full feature set, open source | Another service to run, patch and back up; heavy for a small team |

## Decision (proposed)
**Option A**, built only from well-known libraries, with these specifics:

| Area | Design |
|---|---|
| Sign-up | Email + password + `birth_year_month` (age gate 16+, D-027) + region/locale/timezone. Email verification required before joining Crews or challenges |
| Password storage | Argon2id (`argon2-cffi`), parameters tuned to ~100–250 ms on production hardware; rehash on login when parameters change. Minimum length 10; check against a breached-password list (k-anonymity range API or a local list; choice at implementation) |
| Access token | JWT, 15 min, asymmetric signing (EdDSA or ES256) with key ID (`kid`) and rotation. Claims: `sub`, `iat`, `exp`, `sid`, `is_minor`. No PII or health data in tokens |
| Refresh token | Opaque random 256-bit value, stored **hashed** in `identity.sessions`; 30-day sliding expiry; **rotated on every use**; reuse of an old token revokes the whole token family (theft detection) |
| Mobile storage | iOS Keychain / Android Keystore-backed secure storage; never in shared preferences or logs |
| Password reset | `POST /auth/password-reset` always returns 202 (no account enumeration); single-use token, 30 min expiry, stored hashed; success revokes all sessions |
| Re-authentication | Required for account deletion, email change and password change (R-023) |
| Rate limiting | Per IP and per account on login, register and reset (e.g. 5 failed logins / 15 min per account → exponential backoff). Final values set in the E2 threat model |
| Logout | Revokes the current session; "log out everywhere" revokes all |
| Social login | **Not in v1.** If added later, Sign in with Apple ships together with any other social login (Apple 4.8, AC-010) |
| MFA | Not in v1; the design leaves room for TOTP later |
| Transactional email | Needs a provider (verification, reset, deletion notices). Many have free tiers; **choice and any cost need Founder approval** before Phase 3. Local development uses a captured-mail container (no external sending) |

## Consequences
- Security-critical code is ours: an E2 threat model (`SECURITY.md`), dependency pinning, and an external security review before public launch (cost → Founder) are required. RK-025 stays open until that review.
- No per-user identity cost and no extra identity data processor.
- Account deletion, export and consent all live in one `identity` module.

## Decision needed at the Phase 2 gate
1. Approve Option A (or choose B/C).
2. Approve "no social login in v1".
3. Note that a transactional email provider must be chosen before Phase 3 (separate approval; may be a free tier).
