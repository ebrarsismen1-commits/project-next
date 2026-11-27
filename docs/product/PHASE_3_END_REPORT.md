# Phase 3 End Report — Core build

- **Prepared by:** Governance session
- **Date:** 2026-11-26
- **Status:** Approved by the Founder 2026-11-26 ("diğer faza geç"). Phase 3 is closed **conditionally** (D-067) and Phase 4 is open. The partial items in §3 carry forward.

## 1. Summary

The v1 core runs end to end on the iOS simulator against a local backend. It covers:
- onboarding (age gate, consents, profile, sports, Health primer, par explainer);
- Home with the personal par hero (CD-043);
- Track (manual entries and HealthKit with dedup);
- Fuel (calories and macros, private, no goals);
- Profile (consents, export, deletion with a 30-day window and session revocation);
- the personal XP ledger.

The visual direction is v1.2 "Night track" (D-064/D-065), chosen after Founder feedback (D-063). Brand ran 7 review rounds and closed with no open P0 or P1.

Evidence for each deliverable is in [../engineering/PHASE3_STATUS.md](../engineering/PHASE3_STATUS.md).

## 2. Actual test results (governance re-runs, commit be3a031)

| Command | Result |
|---|---|
| `services/api: uv run pytest -q` | 80 passed, 1 skipped (XP-12, Arena, Phase 4) |
| `app: flutter analyze` | No issues found |
| `app: flutter test` | 22 passed |
| HealthKit on the simulator, product app | Primer → read-only OS sheet → import → per-device union → shown on Home/Track. A re-sync is idempotent (HEALTH_PLATFORM_INTEGRATION §7) |
| Challenge verification | TU/OV/XP fixtures and steps_par_week (HP-1…5) verified by C against their spec |

## 3. Partial items carried forward

| Item | Blocked on |
|---|---|
| Real Sign in with Apple / Google (DEV stub only) | Founder: Apple Developer and Google Cloud console setup (D-057) |
| Legal text slots are placeholders | Founder: counsel-approved texts and versions (D-053/D-054) |
| Health Connect (Android) not built or run; product app not run on a real iPhone | Founder: emulator image approval, then a device run |
| Food database is 20 SAMPLE rows | Founder: food data source decision; licence or cost likely (RK-006) |
| Adult calorie reference stays off | Founder: health-safety reviewer (D-059, CD-041) |
| Arabic copy (0 of 368 keys) | Founder: native copywriter (spend) |
| No hosted CI or deployment | Founder: hosting decision ADR-0008 (D-052) |

## 4. Phase 4 gate condition (from D-056)

Phase 4 (Challenge Engine and Crews) may be built, but its gate cannot close without E1 interview evidence or an explicit Founder waiver.
