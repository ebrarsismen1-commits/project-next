# ADR-0006: Authentication approach (options for Phase 2)

- **Status:** Proposed — **decision needed at the Phase 2 gate** (the PRD lists the auth provider as TBD, owner E1) · **Date:** 2026-11-24

## Options
| Option | Description | Pros | Cons |
|---|---|---|---|
| **A. First-party auth in FastAPI (recommended)** | Email + password (Argon2id), short-lived access JWT (≈15 min) and rotating opaque refresh tokens stored hashed in `identity.sessions`; email-based password reset | No vendor cost or lock-in; full control of data location (KVKK); fits D-004 | We own security-critical code: rate limiting, breach checks, email delivery |
| B. Managed identity (e.g. Auth0, Firebase Auth, Supabase Auth) | Provider issues tokens; backend verifies them | Less security code to write; social login built in | Cost at scale; user data held by a third party; extra privacy disclosures |
| C. Self-hosted identity server (e.g. Keycloak) | Separate open-source service | Full feature set | Heavy to run and operate for a small team |

## Apple 4.8 implication
If any third-party or social login (Google, Facebook…) is offered, Apple requires an equivalent privacy-focused login option such as Sign in with Apple (AC-010; re-check against the current guideline text). Email/password only avoids that requirement, but adds sign-up friction.

## Recommendation
Option A with email/password in v1. Sign in with Apple and Google are added together if the Founder wants social login. Transactional email needs a provider. Free tiers exist, but the choice and any cost need Founder approval in Phase 2.
