# ADR-0006: Authentication — Sign in with Apple + Google (v1)

- **Status:** Proposed — revised for **D-051 / D-054** (Founder: v1 auth is Sign in with Apple + Google only, no email/password). Final approval at the Phase 2 gate.
- **Date:** 2026-11-24; revised 2026-11-26 (first-party password proposal); revised 2026-11-27 (this version, supersedes the password design)
- **Related:** D-020 (no Firebase backend), D-025 (global regions), D-027 (16+), R-023 / AC-004 (deletion), AC-010 (4.8 login services), RK-025, PRIVACY_BY_DEFAULT §5/§7, DATABASE_SCHEMA §2, openapi-v1.draft.yaml (`/auth/*`, `/me/identities`)

> Provider behaviour below is from Apple's and Google's public developer documentation as generally known. **Every endpoint and flow detail must be re-checked against the current official docs before implementation.** Nothing has been configured: no Services ID, key, OAuth client or account has been created (needs Founder approval).

## Context
The Founder decided v1 sign-in is **Sign in with Apple (SIWA) + Google only**. Offering Google sign-in on iOS requires an equivalent privacy-focused option under App Review guideline 4.8; SIWA satisfies that. There is no email/password option, so the app stores no passwords and runs no password-reset flow.

## Decision (proposed)

### 1. Overall model
- The app gets an **ID token** from Apple or Google. The backend verifies it and then issues **our own session**: the same short-lived access JWT and rotating, hashed refresh token as before (ARCHITECTURE §4). Provider tokens never act as our session.
- Identity is keyed on the provider's stable subject (`sub`), **never on email**.
- **No password storage**: no `credentials` table, no reset tokens, no password endpoints.

### 2. Sign-in flows

| Platform | Apple | Google |
|---|---|---|
| iOS | Native `AuthenticationServices` (via a Flutter plugin). App sends the identity token, the authorization code and the raw nonce | Google Sign-In SDK; app sends the ID token and nonce |
| Android | **SIWA web flow**: browser / Custom Tab to Apple's authorize page with our **Services ID** and a return URL on our backend (`/auth/apple/callback`, `form_post`). The backend verifies the response and redirects to the app via an app link with a one-time handoff code. No native Apple SDK on Android | Credential Manager / Google Sign-In; app sends the ID token |

**Verification on the server (both providers):**
- Signature against the provider's published JWKS, cached with rotation.
- `iss`, `aud` (our bundle ID / Services ID for Apple; our OAuth client IDs for Google), `exp`, `iat`.
- `nonce`: a hash of a client nonce we issued, single use, short-lived.
- Replay protection.

**Apple specifics:**
- Exchange the **authorization code** once at `/auth/token` to obtain Apple's **refresh token**, which is needed for revocation (§5). Store it encrypted.
- Name and email are delivered only on the first authorization: the app sends the name once, and we store only a display name.
- Users may choose **Hide My Email**, giving a private-relay address. Email is optional for us and never used as an identifier.

### 3. Age gate (D-027) — kept before account creation
Neither provider supplies a reliable date of birth. The app asks **birth month and year before** showing the sign-in buttons for a new user (PRIVACY §7). The first `/auth/{provider}` call for an unknown `sub` must include `birth_year_month`, otherwise it gets `422 age_gate_required`. Under 16 gets `403 age_gate_failed` and no account is created; nothing is stored server-side. Arena takes the age band from `identity.users.birth_year_month` (Challenge's dependency).

### 4. Account linking (one person, both providers)
- `identity.user_identities (user_id, provider, provider_subject, …)` with `UNIQUE (provider, provider_subject)`. One user can have one Apple and one Google identity.
- **Explicit linking only:** a signed-in user calls `POST /me/identities/{provider}` with a fresh token from the other provider.
- **No automatic merge by email.** Apple relay addresses differ from the real address, and merging on a matching email would allow account takeover if a provider's email verification were ever weak. If a new sign-in's verified email equals an existing account's email, we do **not** merge. The app shows "This email already has an account — sign in with Apple/Google first, then link" (`409 account_exists_link_required`, no account details leaked beyond that).
- **Unlink:** `DELETE /me/identities/{provider}`, allowed only while at least one other identity remains.
- **Recovery:** if a user loses access to one provider, a linked second provider is the recovery path. Otherwise, support-assisted recovery is limited to re-proving control of the original provider account.

### 5. Account deletion (R-023, AC-004)
1. **Re-authentication** = a fresh provider sign-in (new ID token, recent `auth_time`) instead of a password.
2. Export offer → deactivation → 30-day recovery window → purge (PRIVACY §5).
3. **Apple token revocation:** at deletion request, call Apple's token **revoke** endpoint with the stored Apple refresh token, authenticated with our client secret (a short-lived JWT signed with the Apple key). Apple's account-deletion guidance expects this. If revocation fails, retry with backoff and log the failure for follow-up; deletion still proceeds.
4. **Google:** revoke our grant via Google's OAuth revoke endpoint (best effort).
5. Signing in during the recovery window cancels deletion. After revocation, a SIWA sign-in shows Apple's consent screen again; that is accepted UX.
6. **Apple server-to-server notifications** (`POST /auth/apple/notifications`): handle `consent-revoked` and `account-delete` by ending sessions, and for `account-delete` starting our deletion flow. Handle email-forwarding changes by updating the stored relay email.

### 6. Sessions (unchanged from the previous revision)
- Access JWT: 15 min, EdDSA/ES256 with `kid` rotation. Claims: `sub`, `sid`, `is_minor`; no PII.
- Refresh token: opaque, stored hashed, 30-day sliding, rotated on use; reuse revokes the family.
- Mobile storage in Keychain / Keystore. Rate limits on `/auth/*` per IP and per device.

### 7. App Review access (guideline 2.1)
Login is required to use the app, so reviewers need a way in. SIWA lets a reviewer sign in with their own Apple ID, but a **demo path must still be provided in App Review notes** (e.g. a pre-seeded demo Crew attached to a reviewer sign-in). Tracked as a compliance item; final approach in Phase 5.

## Alternatives considered
| Option | Why not (for v1) |
|---|---|
| Email/password (previous revision) | Founder decision D-054: not in v1 |
| Email magic link / OTP | Not requested; would add email delivery and its own abuse surface |
| Managed identity (Auth0, Firebase Auth, Supabase Auth, Cognito) | Extra data processor and per-user cost; Firebase conflicts with D-020. Not needed: verifying two providers' ID tokens is well documented |

## Consequences
- **RK-025 reduced:** no password hashing, no reset flow, no credential-stuffing surface. **Remaining** security-critical code: ID-token verification (JWKS, `aud`, nonce, replay), our session tokens, linking rules, the Android SIWA callback/handoff, Apple client-secret key handling, and the notification endpoint. A threat model (E2 `SECURITY.md`) and a pre-launch review are still required.
- **Dependency on Apple and Google:** if a user loses both provider accounts, recovery is hard. Mitigation: encourage linking a second provider.
- **Setup needs Founder action (not done):** Apple Developer configuration (App ID SIWA capability, Services ID, return URL domain, a Sign in with Apple key) and a Google Cloud OAuth consent screen with iOS/Android/web client IDs. Keys are secrets kept outside git.
- **Users without Google or Apple accounts** can't sign up. Accepted by D-054.
- Compliance: AC-010 → SIWA is present. AC-004 → in-app deletion with Apple revocation. Privacy disclosures must list Apple and Google as sign-in providers.

## Decisions needed at the Phase 2 gate
1. Approve this revision (SIWA + Google only, explicit linking, no email-based merge).
2. Approve the setup work in the Apple Developer account and Google Cloud when Phase 3 starts (account configuration → Founder).
3. Confirm the reviewer-access approach in Phase 5.
