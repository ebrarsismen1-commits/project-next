# Engineering handover — Phase 3 slice (2026-11-27)

The previous Engineering session ran out of context. Check git for what is committed.

## State
- **Backend** `services/api`: FastAPI + Postgres 18 (Docker, 127.0.0.1:54329). `uv run pytest -q` → 67 passed, 1 skipped (XP-12 waits for Phase 4 arena). Ruff clean.
  - Consent enforced on WRITES only: step samples (HEALTH_STEPS), device activities (HEALTH_WORKOUTS, + HEALTH_DISTANCE when distance sent), fuel logs (SENSITIVE_DATA_PROCESSING) → 403 `consent_required`.
  - Backdate 48 h rolling (D-059); `fuel_target_kcal_min` is NULL → target endpoint refuses; flag `PN_FEATURE_FUEL_REFERENCE` off.
  - Last additions (may be uncommitted): `/home/summary` has `typical_daily_steps` (28-day median) and `active_days_7d`; `/me` has `initials`.
- **App** `app`: `flutter analyze` clean, `flutter test` 8 passed. Numbers in Plex Sans tabular; per-sport icons; no chevron on sign-out (may be uncommitted).
- **Simulator** iPhone 18 Pro (8247F590-27C7-40C8-9BE5-AE3385D29FF9): EN build installed, signed out.

## Next, in order
1. Reset demo data (it predates consent enforcement): `make db-reset && make migrate && make seed-demo`.
2. ~~Consent on READ endpoints~~ DONE (2026-11-27): `/track/daily-steps`, `/fuel/logs`, `/fuel/summary` → 403; `/track/daily-summary` steps and `/home/summary` fuel + typical steps → null without consent. App: Fuel shows a neutral state linking to consent settings. Backend 69 passed, 1 skipped.
3. ~~DEV sign-in release test~~ DONE: app tests 10 passed (devAuthEnabled false by default; no DEV button).
4. Implement Brand's REDESIGN_V1_1 on Home, Track, Fuel, Profile (use the new Home fields for the reference line and the Profile identity header).
5. Brand P1s from `docs/design/phase3/SCREEN_REVIEW.md`.
6. Round-2 screenshots → `docs/engineering/screenshots/v1_1/` (light + dark TR; primer + consent-off states).
7. Leave the app on the simulator signed in as `demo-founder` on Home (`make app-run`). The simulator keychain survives uninstall: `xcrun simctl keychain <udid> reset` signs out.

## Gotchas
- Port 5432 belongs to another local container; Project Next uses 54329.
- The GateGuard hook asks for facts before each new file; answer them.
- Integration tests use "yesterday" dates because of the 48 h backdate rule.
