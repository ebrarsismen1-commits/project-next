# ADR-0004: API versioning and error format

- **Status:** Proposed · **Date:** 2026-11-24

## Context
Mobile clients stay on old builds for months, so the API must remain backward compatible and fail predictably.

## Decision
1. **Versioning:** URL path prefix `/api/v1`. Within a version only additive changes are made (new endpoints, new optional fields). Breaking changes create `/api/v2`, and v1 is kept until active app builds no longer use it. The backend can return `426`/`upgrade_required` to force an app update when needed.
2. **Errors:** RFC 9457 `application/problem+json`:
   ```json
   {"type": "https://errors.projectnext.dev/validation", "title": "Validation failed",
    "status": 422, "detail": "…", "code": "validation_failed",
    "request_id": "01J…", "errors": [{"field": "email", "code": "invalid_format"}]}
   ```
   The `code` field is stable and is what the client uses for logic and localized messages. `detail` is never shown to users verbatim. The `type` domain is a placeholder until the brand name is decided (OQ-009).
3. **Request IDs:** the client sends `X-Request-ID`, or the server generates one. It is echoed in responses and logs.

## Alternatives
| Option | Why not chosen |
|---|---|
| Header or media-type versioning | Harder to debug and cache; less visible in logs |
| Custom error envelope | Non-standard; RFC 9457 already covers the need |
| FastAPI default `{"detail": …}` | Inconsistent shape between validation and application errors |
