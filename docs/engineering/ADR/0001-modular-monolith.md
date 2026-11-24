# ADR-0001: Modular monolith backend

- **Status:** Proposed · **Date:** 2026-11-24 · **Deciders:** Founder (approval), Engineering (proposal)

## Context
Five product areas (Home, Arena, Track, Fuel, Profile) plus identity, social and moderation. Small team, no paid infrastructure for local development, FastAPI + PostgreSQL already approved (D-004, D-005). Challenge scoring needs transactional consistency with activity data and the XP ledger.

## Decision
One FastAPI deployable with modules `identity`, `social`, `track`, `fuel`, `arena`, `progression`, `moderation` and a shared `core`. One PostgreSQL database with one schema per module. Boundaries are enforced by `import-linter` (ARCHITECTURE.md §2).

## Alternatives
| Option | Pros | Cons |
|---|---|---|
| **Modular monolith (chosen)** | One deploy, local ACID transactions (XP + progress), cheap to run, simple local setup | Discipline needed to keep boundaries; scales as one unit |
| Microservices | Independent scaling and deploys | Distributed transactions for scoring, much higher ops cost, premature for a pre-launch product |
| Backend-as-a-Service (e.g. Firebase/Supabase) as primary | Fast auth/storage | Conflicts with D-004; vendor lock-in; health data handling harder to control |

## Consequences
- Modules can later be extracted along schema lines if one needs independent scaling.
- Cross-module reads must go through service interfaces, which costs slightly more code now.
