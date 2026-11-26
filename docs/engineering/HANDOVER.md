# Engineering handover — Phase 3 slice (updated 2026-11-26 by Engineering 2)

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


## Engineering 2 update (2026-11-26) — all uncommitted, for governance review
- **Done:** 1 demo reset (`make db-reset && make migrate && make seed-demo`; seed now has 35 days of HealthKit-style history + device workouts, display name "Deniz Yıldız"). 4 + 5 + 6 + 7 below.
- **Backend:** `/home/summary` adds `steps_par_week` (CD-043 / D-062: median of 4 blocks ending yesterday, floor after 56 days, half-up to 100, clamp 7k–140k, minors ×0.75; null under 28 days or < 4 recorded days in the last 14), `par_days_left`, `steps_history_days`, `calibration_days`; `typical_daily_steps` only with ≥ 4 days. `/me` adds `member_since`. Tests: `tests/unit/test_par_baseline.py` (HP-1..5 + clamp, verified by Challenge), one integration test. **78 passed, 1 skipped.**
- **App = REDESIGN_V1_2 "Night track" (D-064/D-065) on the v1.1 layout (D-061):** `tokens.g.dart` regenerated from level.tokens.json v1.2 (generator ROLE_MAP extended); `LevelColors` v1.2 roles; `FuelScope` (volt-free Fuel subtree incl. its sheets); pill buttons + `LvButton.neutral`; `LvListGroup`; no content cards; `LvParHero` (dark: no block, light: ink block, glowing amber line), `LvStatStrip`, `LvWeekChart` (calendar week by locale, today accent, Rest, par ÷ 7 amber line / dashed average), `LvSourceRow`, `LvActivityRow`, `LvProfileHeader`. ARBs synced from docs/design/phase3/l10n (364 keys).
- **Fixes found on device:** 15-min token expiry had no handling → `Api` now retries once after a DEV re-auth (DEV builds) or signs out cleanly (release); strength_training label; Fuel pull-to-refresh; consent changes refetch Home/Track/Fuel; status bar follows theme.
- **Brand P1:** 1/2/3/4/7 done; 5 (Health note banner) and 6 (deletion outside the tab shell, route `/delete`) done; 8 (back on S-014) not done — the account exists at S-014 so the router sends it straight back; needs a product call. 9: the built flow really ends at S-014, so "3/3" is accurate today.
- **Captures:** `docs/engineering/screenshots/v1_2/` (24) — S-100/300/400/500 × dark_tr, light_tr, dark_tr_ax5, dark_ar; S-100 scrolled; S-400 consent-off; S-001 dark/light; S-002; deletion S-531, S-533, S-534 (dialog cancelled, nothing deleted).
- **Onboarding/deletion v1.2:** Welcome as list rows + mini par illustration (ink block in light); `LvStepHeader` (label + 3 px progress) on S-010/S-011/S-014; S-531 tonal Devam et; S-534 stacked dialog (destructive pill on top). Other settings screens inherit the theme only.
- **Open:** Arabic copy is English fallback (0/364 translated) → English sentences reorder inside RTL; par placeholders should move to `arena.scoring_versions` (Challenge DM-7, needs a migration); no unit test yet for the 401 retry path.
- **Simulator:** shared with Morning Cup sessions — check appearance/text size before capturing. App left on Home, dark, signed in (`flutter run` in background, DEV_AUTH=true).

## Engineering 2 — Brand round 2 fixes (2026-11-26, uncommitted)
- P0-1/P0-2 evidence: `S-300__dark_tr_1.0_health_off`, `S-331__dark_tr_1.0_primer` (Bağla → primer before any OS prompt), `S-100__dark_tr_1.0_health_off`; API 403 tests in `tests/integration/test_consent_enforcement.py`.
- R2-1 Fuel gate: `fuelConsent*` keys (ARB 367), action opens the Fuel consent sheet, Continue turns it on and refetches. Captures `S-400__dark_tr_1.0_consent_off`, `..._consent_sheet`.
- R2-2 titles clamped at 1.6× (Home greeting, Track, Fuel); R2-3 inline icons scale to 1.6× (`core/format.dart iconScale`).
- R2-4 one digit setting: every DateFormat goes through `latinDigits`; R2-5 `bidi()` LTR isolates for values in hero progress, chart chip, Fuel kcal; ar golden `hero_progress__dark_ar_1.0`.
- P2: chip shows full value (7.970); both date chevrons, forward disabled on today; Track heart in ink. Unknown (consent-off) days no longer read "Rest"; week total shows "–".
- P1-8 closed by design: S-014 has `PopScope(canPop: false)`.
- Light AX5 + en captures added; `docs/engineering/screenshots/v1_2/` now 36 PNGs. Gates: pytest 78 passed/1 skipped; analyze clean; flutter test 19 passed.
- Round 3 (2026-11-26): R3-1 Welcome caption removed, illustration has a semantics label (new Engineering ARB key `welcomeParIllustration`, en/tr, pending Brand copy review). Captures S-010/S-011/S-014 (step header, 3/3 real total, no back on S-014), S-100 new user, S-536 (outside the tab shell) — taken with a throwaway local DEV account `capture-user` (built with `--dart-define=DEV_SUBJECT=capture-user`), which was then deleted through the real flow; demo account verified ACTIVE afterwards. Profile avatar shows a person icon when there are no initials. 41 PNGs.
- Round 4 (2026-11-26): R4-1 one digit setting `core/format.dart` (`digitStyle`, `appDigits`/`appDecimal`/`appCompact`/`appPercent`; every NumberFormat/DateFormat routes through it; Western default, Eastern via `ar_EG` symbols + native date digits). S-015 is not built, so no "Rakamlar" choice is offered anywhere; when S-015 lands it sets `digitStyle` (and should persist it). R4-2 Health primer is a full-screen root route (no tab bar). R4-3 checked: the import requests HealthKit STEPS + WORKOUT only; distance comes from the workout summary — matches the 3 primer lines. Gates: pytest 78/1 skipped, analyze clean, flutter test 19 passed.

## Engineering 2 — onboarding S-015..S-018 + R5 (2026-11-26, uncommitted)
- Migration `0002_profile_prefs`: identity.users `units` (metric|imperial), `digit_style` (western|eastern), `sport_shortcuts` text[] (8 sport keys), `onboarding_done` (existing rows set true). `/me` returns them; `PATCH /me` validates them (blank name 422); export includes them. Seed marks demo onboarded. Test `test_profile_prefs_s015_s016`. pytest 79 passed / 1 skipped.
- App: `features/onboarding_profile.dart` — S-015 about you (name, units; digits choice only in `ar`, sets `digitStyle` → R4-1 wired), S-016 sport shortcuts (skippable; log sheet lists them first), S-017 Health primer step (same `HealthPrimerView`; Continue grants HEALTH_* then OS prompt; Not now equal weight), S-018 how par works (example par bar with amber, 3 numbered steps, why-not-low banner) → `onboarding_done`. Step header now real total /7. `routeGuard` (pure, unit-tested) fixes a redirect loop found on device; restore and existing-account sign-in resume unfinished onboarding. Imperial shows miles in the log sheet (Engineering key `unitMi`, pending Brand review).
- R5-2 hero not-connected body; R5-1 empty-state button tonal (one volt pill). ARB synced (369 incl. Engineering keys).
- Captures: S-015, S-016, S-017, S-018, S-100 new user (dark tr). flutter test 22 passed.
- Open question for governance: tokens issued before a deletion request stay valid during the 30-day window (by design for cancel, per test_deletion_window_cancel_and_purge); S-531 copy says the session closes. Other devices keep access — needs a decision (e.g. revoke on deletion, restore only via fresh sign-in).

## Engineering 2 — D-066 + round 7 P2s (2026-11-26, uncommitted)
- D-066: migration `0003_token_version`; access tokens carry `tv`; `current_user` rejects a mismatch with 401 `session_revoked`; a deletion request bumps `token_version` (all devices signed out). Cancel/restore only after a fresh sign-in. `test_deletion_window_cancel_and_purge` now re-authenticates before cancelling; new `test_deletion_revokes_every_device_d066`. pytest 80 passed / 1 skipped.
- App: `session_revoked` never triggers the DEV silent re-auth — it signs out. Signing in to an account inside its window routes to S-004 restore (`RestoreScreen`, restore* keys; `routeGuard` + test). Verified on device: old-device revocation → Welcome; fresh sign-in → S-004 → restored Home; restore of a revoked token at launch → Welcome.
- R7-1 back chevrons on S-016..S-018 (S-015 blocked like S-014), R7-2 S-017 in onboarding has no close X, R7-3 ARB synced (370). Round-1 P2-6 (S-011 labels above fields) done; P2-7 kept (a sub-step follows the region choice, per Brand's own rule).
- Captures added: S-004, S-011, S-015, S-016, S-017 (dark tr). flutter test 22 passed.

## Engineering 2 — HealthKit end to end, captures, Phase 3 status (2026-11-26, uncommitted)
- HealthKit read run end to end on the iPhone 18 Pro simulator with the product app; results in `HEALTH_PLATFORM_INTEGRATION.md` §7 (seeded by the throwaway prototype with `SEED=true`; 27 step samples imported; per-device union 3,400/day; cross-device max keeps Home at 5,200 today; re-sync idempotent). Captures `HK-1`…`HK-4`.
- Captures: S-310 log sheet, S-410 food search, S-412 portion sheet, S-535 export (dark tr). Nothing was saved from the sheets.
- `PHASE3_STATUS.md` maps deliverables 1–6 to Done / Partial with evidence. Gates: pytest 80 passed / 1 skipped; ruff clean; flutter analyze clean; flutter test 22 passed.
- Throwaway local accounts left in `PENDING_DELETION` (local DB only). Simulator Health store now contains the prototype's seed data.
