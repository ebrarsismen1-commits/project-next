# ADR-0002: Flutter state management, navigation and API client

- **Status:** Proposed · **Date:** 2026-11-24

## Context
Flutter is approved (D-003). The app has five tab-based features, authenticated API calls, offline-tolerant logging (Track, Fuel), and needs to be testable without heavy mocking.

## Decision
- **Riverpod 3.x** for state and dependency injection. No code generation in the first iteration; `riverpod_generator` can be added later.
- **go_router** with a stateful 5-tab shell.
- **dio** HTTP client with interceptors (auth refresh, `X-Request-ID`, problem+json → typed error).
- **Hand-written DTOs** checked against the committed `openapi.json`. Re-evaluate OpenAPI code generation in Phase 3.

## Alternatives
| Option | Pros | Cons |
|---|---|---|
| **Riverpod (chosen)** | Compile-safe providers, easy overrides in tests, little boilerplate | 3.x → 4.0 migration announced upstream (version churn risk) |
| Bloc / Cubit | Explicit event flow, mature, well known | More boilerplate per feature |
| Provider | Simple | Weaker for async and scoped dependencies |
| OpenAPI-generated Dart client | Contract always in sync | Generator needs a JVM (none installed); generated code is heavy; deferred |

## Consequences
- Versions pinned in `pubspec.lock`. Riverpod major upgrades go through an ADR.
- Contract drift is caught by the OpenAPI diff in CI, not by codegen.
