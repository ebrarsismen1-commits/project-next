# ADR-0008: Hosting, observability and analytics

- **Status:** Proposed (Phase 2 deliverable 5) · **Date:** 2026-11-26
- **Constraint:** no spend and no account creation without Founder approval. Nothing here has been purchased or signed up for.
- **Related:** ADR-0001 (modular monolith), ADR-0005 (local dev), PRIVACY_BY_DEFAULT.md §8 (multi-region) and §11 (retention), D-020 (no Firebase backend), D-025 (global regions), RK-020

> **Every cost in this ADR is an estimate, unverified.** Figures come from general knowledge of the named providers' typical list-price levels. No live price page was checked, no account was used and nothing was signed up for (governance instruction, 2026-11-26). Each figure must be confirmed on the provider's public pricing page before the Founder decides. Currency: USD/month, excluding VAT.

## 1. Requirements

| Need | v1 requirement |
|---|---|
| API runtime | One container (FastAPI) + one background worker (purge, time-union, recompute jobs); ≥ 2 instances for zero-downtime deploys after beta |
| Database | PostgreSQL 18, managed, daily backups + point-in-time recovery, encryption at rest, private networking |
| Object storage | Data exports (encrypted, 7-day expiry), avatars, dispute attachments |
| Region | One primary region near the first users (TR/EU). An EU region simplifies GDPR; KVKK cross-border transfer and Gulf localisation need counsel (PRIVACY §8) |
| Observability | Structured logs (30 days), metrics, error/crash reporting **with PII and health-value scrubbing** |
| Product analytics | Minimal and consent-based; no health or nutrition values; no third-party advertising SDKs |

## 2. Hosting options

| Option | Providers compared | Monthly cost, private beta (≤ 1k users) — **estimate, unverified** | At ~10k MAU — **estimate, unverified** | Pros | Cons |
|---|---|---|---|---|---|
| **A. PaaS + managed Postgres (recommended for beta)** | (A1) Fly.io Machines + Fly Managed Postgres; (A2) Render Web Service + Render Postgres; (A3) Railway service + Railway Postgres; Neon as an alternative managed Postgres for any of them | ~20–60 (estimate, unverified) | ~100–300 (estimate, unverified) | Fast setup, managed TLS, deploy from CI, EU regions available | Vendor-specific config; PITR and private networking vary by plan |
| B. EU VPS + self-managed Postgres | Hetzner Cloud (Germany/Finland) VMs running Docker Compose or k3s | ~10–30 (estimate, unverified) | ~40–120 (estimate, unverified) | Cheapest; full control; EU data centres | We operate backups, PITR, patching, failover: high ops risk for a small team handling health data |
| C. Hyperscaler managed services | (C1) AWS ECS Fargate + Amazon RDS for PostgreSQL; (C2) Google Cloud Run + Cloud SQL for PostgreSQL | ~50–150 (estimate, unverified) | ~200–600 (estimate, unverified) | Most regions (incl. Gulf), compliance certifications, easiest later data localisation | Highest cost and complexity |

**Recommendation:** Option A for private beta in an EU region, with the database on a plan that includes PITR and encryption at rest. Keep everything containerised and Postgres-standard, so a move to C (e.g. for Gulf data localisation) needs no code changes. Final provider decided in E4 after legal input on regions.

## 3. Observability and crash reporting

| Option | Cost — **estimate, unverified** | Notes |
|---|---|---|
| **Sentry (hosted, free developer tier at first)** | 0 at beta volume; paid tiers later | Flutter + Python SDKs; scrubbing rules and an EU data region. Requires account creation (Founder) |
| GlitchTip (self-hosted, Sentry-compatible) | Hosting cost only | Keeps data in our infrastructure; more ops work |
| Firebase Crashlytics | 0 | D-020 excludes Firebase **backend** architecture; adding Firebase SDKs still adds a data processor and App Privacy / Data safety entries. Not recommended |

Logs and metrics: start with the platform's built-in logs (30-day retention) and OpenTelemetry-compatible instrumentation in code, so a vendor can be chosen later.

**Rules for all tools:** no request bodies, no health or nutrition values, no tokens; user IDs pseudonymised; crash reports sent only after diagnostics consent where a region requires it.

## 4. Product analytics

| Option | Cost — **estimate, unverified** | Notes |
|---|---|---|
| **First-party event table (recommended for v1)** | 0 (runs in our Postgres) | ~20 named events (sign-up completed, challenge joined, day logged…), no health values, pseudonymous IDs, 13-month retention; queried with SQL. Enough for G's beta metrics |
| PostHog (cloud EU or self-hosted) | Free tier, then usage-based | Funnels and dashboards; a new data processor; consent gating needed |
| Google Analytics for Firebase, Mixpanel, Amplitude | Free tiers exist | More tracking surface, possible ATT implications, more disclosures; not recommended for a privacy-first, health-adjacent app |

No advertising or attribution SDKs in v1 (AC-007 ATT stays N/A).

## 5. Cost summary — all figures are estimates, unverified

| Item | Beta (≤ 1k users), estimate, unverified | ~10k MAU, estimate, unverified |
|---|---|---|
| Hosting + managed Postgres (Option A) | 20–60 | 100–300 |
| Object storage | 0–5 | 5–20 |
| Error reporting (Sentry free → paid) | 0 | 0–30 |
| Transactional email (ADR-0006) | 0 (free tier) | 0–20 |
| Analytics (first-party) | 0 | 0 |
| **Total (estimate, unverified)** | **~20–65** | **~105–370** |
| One-off / yearly | Apple Developer Program USD 99/yr; Google Play USD 25 once (published fees as generally known; re-check before paying) | |

## 6. Decisions needed (Founder, later in Phase 2 / E4)
1. Approve the direction: PaaS + managed Postgres, EU region first; first-party analytics; Sentry-class crash reporting with scrubbing.
2. Approve account creation with the chosen providers when Phase 3 needs a staging environment.
3. Region strategy for Gulf markets after counsel review (may require Option C for those users).
