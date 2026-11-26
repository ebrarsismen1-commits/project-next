# Phase 3 Status — Engineering view

- **Author:** Engineering workstream · **Date:** 2026-11-26
- **Scope:** maps each Phase 3 deliverable in `docs/product/PHASE_STATUS.md` to Done or Partial, with evidence. Governance owns the gate and deliverable 7.
- **Code state:** working tree on `docs/phase-0-governance` after `a2c0cb6`. This round's changes are uncommitted; governance commits.

## Gate runs (2026-11-26, this working tree)

| Command | Result |
|---|---|
| `services/api: uv run pytest -q` | `80 passed, 1 skipped` (skip: XP-12, Arena endpoints are Phase 4) |
| `services/api: uv run ruff check .` / `ruff format --check .` | `All checks passed!` / `41 files already formatted` |
| `app: flutter analyze` | `No issues found!` |
| `app: flutter test` | `+22: All tests passed!` |

## Deliverables

| # | Deliverable | Status | Evidence | What is missing |
|---|---|---|---|---|
| 1 | Backend skeleton (FastAPI modular monolith, local Postgres, migrations) | **Done** | `services/api` modules identity / track / fuel / progression / home. Postgres runs in Docker (`infra/local`, 127.0.0.1:54329). Alembic `0001_phase3_slice`, `0002_profile_prefs`, `0003_token_version`. `make test` / `make lint` run the local CI-style gate above | No hosted CI (no external accounts in Phase 3) |
| 2 | Accounts + age gate + deletion/export | **Partial** | **Age gate** before account creation: `test_age_gate_required_for_new_account`, `test_age_gate_under_16_creates_nothing`, and the app test "age gate has no default…" (S-011).<br>**Deletion** with window, cancel and purge: `test_deletion_window_cancel_and_purge`. **D-066 revoke**: `test_deletion_revokes_every_device_d066` and the S-004 restore screen.<br>**Export**: `test_export_contains_own_data_only`; screen S-535 (`screenshots/v1_2/S-535__dark_tr_1.0.png`).<br>**Consents**: append-only, enforced on reads and writes (`test_consent_enforcement.py`) | Real Apple / Google sign-in: DEV stub only, waiting on the Founder's console setup (D-057). Legal texts are placeholders ("[Onaylı yasal metin bekleniyor]") |
| 3 | Track: manual + HealthKit ingest, dedup / time union | **Partial** | **Manual log**: S-310.<br>**HealthKit read**, end to end on the simulator with the product app: primer, read-only OS sheet (2 types), import, per-device union, cross-device max; a re-sync is idempotent (`HEALTH_PLATFORM_INTEGRATION.md` §7, screenshots `HK-1`…`HK-4`).<br>**Tests**: OV-1…OV-12 (`test_overlap.py`), TU-1…TU-9 (`test_time_union.py`), `test_step_samples_upsert_and_union` | Health Connect (Android) not built or run: the emulator image download is not approved. The product app has not run on a real iPhone (only the prototype, §6.2). No Apple Watch or third-party source observed. Challenge sign-off on the O-1…O-6 tests |
| 4 | Fuel: calories / macros, optional adult target | **Partial** | **Logging**: food search S-410, portion S-412, day view with the D-049 split bar.<br>**No deficit or remaining fields**: `fuel/router.py` and the app test "Fuel widgets are volt-free and never paint par or error". `test_fuel_log_refused_without_consent`.<br>**Adult target**: behind `PN_FEATURE_FUEL_REFERENCE`, off by default (`test_nutrition_target_flag_off_by_default`); adults only, bounds from constants (`test_nutrition_target_adult_only_and_bound_from_constants`); minors get no nutrition XP (`test_xp4_…`) | The adult target cannot be switched on: `fuel_target_kcal_min` is still null (D-059/D-060), so the endpoint returns `409 target_unavailable` (`test_nutrition_target_refused_while_minimum_is_null`). Food data is 20 `SAMPLE` rows; the real source (RK-006, `FOOD_DATA_SOURCES.md`) is still `Proposed` |
| 5 | Progression: personal XP ledger | **Done** | `test_fuel_xp.py` XP-1…XP-13:<br>• ledger append-only at the DB role level (XP-13)<br>• idempotent award (XP-5)<br>• reversals (XP-6/7)<br>• caps read from `scoring_versions` (XP-11)<br>Home and Profile read XP from the ledger | XP-12 skipped: Arena is Phase 4 |
| 6 | Flutter app shell + Home / Track / Fuel / Profile screens | **Done** | **Design**: v1.2 Night track tokens (generated `tokens.g.dart`), onboarding S-001…S-018, tabs Home / Track / Fuel / Profile, consent primers.<br>**Goldens**: `fuel_summary` dark_en / light_ar_2.0 / dark_tr, `hero_progress__dark_ar_1.0` (bidi). **AX tests**: stat strip above 1.35×, Fuel title at AX5.<br>**Brand review** round 7: no P0/P1 (`docs/design/phase3/SCREEN_REVIEW.md`). 54 captures in `screenshots/v1_2/` | Arena tab is a placeholder (Phase 4). No logo, wordmark or icon (D-032) |
| 7 | Phase 3 end report | Governance | — | — |

## Local state left for the demo

- **App**: running on the iPhone 18 Pro simulator (8247F590…), on Home, as the demo account "Deniz Yıldız" (seeded data, DEV sign-in).
- **Health data**: the simulator's Health store holds the prototype's 29 seeded records. The demo account holds them under device key `healthkit:dev.projectnext.healthfeasibility`. The HEALTH_STEPS consent was turned off and on again through the primer during the run.
- **Throwaway accounts**: capture-user, onboard-user, restore-user and r7-user stay in `PENDING_DELETION`, in the local database only. They purge in the normal window. Nothing exists outside this machine.
