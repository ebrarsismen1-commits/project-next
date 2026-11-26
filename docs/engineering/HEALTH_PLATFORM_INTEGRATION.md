# Health Platform Integration — HealthKit and Health Connect (D-019)

- **Maintainer:** Engineering workstream
- **Status:** `Proposed` technical design. Scope is set by **D-019 (Approved for v1, feasibility required)**: steps, workouts, activity duration, distance and source metadata; manual logging also supported; no live GPS routes and no standalone watch apps in v1. Device data is not automatically treated as fraud-proof.
- **Related:** ADR-0007, RK-012 (feasibility), RK-013 (duplicates), RK-014 (device trust), AC-006, AC-009, AC-014, CHALLENGE_RULES R-ACT-1..7, R-MET-4, E-PGR-8, PRIVACY_BY_DEFAULT.md
- **Last updated:** 2026-11-24

## 1. Data model (shared by manual and device data)

Vocabulary follows CHALLENGE_RULES R-ACT-1 (`MANUAL` / `DEVICE:<provider>`).

**`track.activities`** (workout sessions)

| Field | Values | Purpose |
|---|---|---|
| `source` | `MANUAL`, `DEVICE:healthkit`, `DEVICE:health_connect` | Provenance |
| `source_id` | Platform record UUID / ID; null for manual | De-duplication on re-import |
| `origin_app` | Bundle/package of the app that wrote the record to the platform (when the platform exposes it) | RK-014: lets C3 apply per-origin trust rules |
| `type`, `started_at`, `ended_at`, `timezone`, `duration_s`, `distance_m` | | Metrics required by D-019 |
| `trust` | Set by C3 trust model (self-reported / device-sourced / flagged) | Not computed in E; stored for the Challenge Engine |
| `merged_into_id` | Nullable self-reference | Overlap merging (R-ACT-7) without deleting raw rows |

Constraints:
- Unique `(user_id, source, source_id)`.
- Index on `(user_id, started_at)` for overlap queries.

**`track.daily_steps`**: `(user_id, source, local_date)` primary key, `steps`, `updated_at`. Upserted idempotently, so a revised device total replaces the old one (E-PGR-8). A challenge counts only the participant's declared step source (R-MET-4).

## 2. Duplicate and overlap handling (RK-013)

| Case | Rule |
|---|---|
| Same record imported twice | Unique key rejects it; batch import is idempotent |
| Same workout from watch and phone, or written by several apps | Time-overlap + same activity type → keep one canonical row and mark the others `merged_into_id`. The exact precedence rule is decided **jointly with C3** |
| Manual entry overlapping a device record | Flag for user confirmation; never silently dropped |
| Platform "exercise minutes" rings | Not imported in v1 (CD-012) |
| Steps from phone and watch | Platform aggregates are used, not raw samples. Only the declared source counts (R-MET-4) |

## 3. Client architecture

- `lib/core/health/HealthDataSource` interface with `HealthKitSource` (iOS) and `HealthConnectSource` (Android) implementations and a fake for tests.
- **Permissions:** request only the D-019 types, read-only, and only when the user turns on sync (not at first launch).
  - iOS: HealthKit capability + `NSHealthShareUsageDescription`. HealthKit does not tell the app that read access was denied, so the UI treats "no data" as a normal state.
  - Android: per-type Health Connect permissions, plus a permissions-rationale screen and privacy policy link as required by Health Connect. On Android versions before 14, Health Connect is a separate app that may need installing. Check the current Google documentation.
- **Sync:** incremental using platform change tokens / anchors. Foreground sync on app open and pull-to-refresh in v1; background delivery is evaluated in the feasibility study. Upload via `POST /api/v1/track/activities:batch` and `PUT /api/v1/track/daily-steps` with `Idempotency-Key`.
- **No write-back** to HealthKit / Health Connect in v1 (smaller permission and compliance surface).
- **Plugin:** not selected yet. Choose it in the feasibility study after checking maintenance status, support for the D-019 data types on both platforms, its privacy manifest (AC-009), and whether `origin_app` metadata is exposed. A thin native platform channel is the fallback if no plugin meets the bar.

## 4. Compliance and privacy

| Item | Design |
|---|---|
| Apple 5.1.3 / AC-006 | Health data not used for advertising or data mining, not sold, not stored in iCloud; re-check current guideline text |
| AC-014 purpose strings | Wording owned by B, reviewed by E for accuracy |
| AC-009 | Privacy manifest for the app and every health plugin |
| Google Play | Health Connect permission declaration and Data safety form (separate Android matrix recommended) |
| Consent | Separate, revocable consent per data type (PRIVACY_BY_DEFAULT.md §3); revoking it stops sync and offers deletion of imported data |
| Visibility | Imported data is class A (activity). Crews see goal-relative progress only (P6) |

## 5. Feasibility study (RK-012) — proposed scope before Phase 3 estimates

1. Prototype read of steps and workouts on a real iPhone and on Android devices with and without built-in Health Connect. Devices to test with need confirming with the Founder.
2. Measure: permission flow steps, data latency, how often devices revise step totals, and what source/origin metadata each platform exposes.
3. Test duplicate scenarios: phone + watch, two apps writing the same run.
4. Background sync options and their limits on both platforms.
5. Output: a feasibility report with go / adjust recommendations and build estimates. A throwaway prototype outside `apps/mobile`, only after the governance session confirms prototypes are allowed before the Phase 2 gate.

## 6. Feasibility results (D-023) — observed 2026-11-24

Prototype: `prototypes/health-feasibility/` (throwaway; Flutter 3.47.2, `health` 14.0.0; read types STEPS, WORKOUT, DISTANCE_WALKING_RUNNING). It logs counts, ratios and field presence only, never values.

### 6.1 iOS simulator (iPhone 17, iOS 26.5) — seeded data written by the prototype itself

| Check | Observed |
|---|---|
| Permission sheet | Shown once; per-type toggles; `requestAuthorization` returned `true`. Status `shouldRequest` → `unnecessary` after answering |
| `hasPermissions` for read | `null` for all three types (iOS does not reveal read grants) |
| Seed | 30 records written (step samples incl. 7 deliberate same-source overlaps, 2 running workouts with distance) |
| STEPS read (30 days) | 28 samples, 35 ms; uuid/sourceId/sourceName filled 28/28; `deviceModel` 0/28; recordingMethod `automatic` 28/28 (the writer sets it, so it can't be trusted as a manual flag) |
| Same-source overlaps | 7 found; plugin `removeDuplicates` removed 0 (it only removes identical points) |
| Raw sum vs HealthKit daily totals (7 days) | ratio **1.0** — HealthKit statistics did **not** remove same-source overlapping samples. Cross-source de-duplication was not testable on the simulator (single source) |
| WORKOUT read | 2 workouts, workoutSummary filled 2/2; workout metadata written with `syncIdentifier` came back **empty** (metadataFilled 0/2) |
| DISTANCE_WALKING_RUNNING | 0 samples: workout distance is stored only on the workout, not as distance samples |
| Re-read stability | Same UUID set on a second read for all types |

### 6.2 Real iPhone (iOS 26.6.2) — **blocked, not run**

Build failed at code signing on 2026-11-24 and again on 2026-11-25 (`flutter build ios --debug`), with the same Xcode errors both times:
- "No Accounts: Add a new account in Accounts settings."
- The provisioning profile "iOS Team Provisioning Profile: *" doesn't include the HealthKit capability or the `com.apple.developer.healthkit` / `.access` entitlements.

The device itself was detected (wireless, iOS 26.6.2). The Founder then signed in to Xcode.

**Run on 2026-11-25/26 (iPhone 15, iOS 26.6.2, wireless):**

| Check | Observed |
|---|---|
| Automatic signing with team BD7CG2C5RV + HealthKit entitlement | **Succeeded**; Xcode build 26.7 s; app installed and launched |
| Permission status before request | `shouldRequest` (logged) |
| Permission sheet | Founder reports granting all three read types ("Tümünü Aç" → "İzin Ver"). Not logged by the app, because the debug connection was lost |
| Probe results after permission | **Not captured.** Wireless debugging lost the Dart VM service connection (flutter: "VM Service was not discovered after 75 seconds"; mDNS query failed), so no further PNFEAS lines reached the Mac |
| Retry over USB | Deferred by the Founder (2026-11-26) |

**Data run on 2026-11-26/27 (iPhone 15, iOS 26.6.2):** the Mac never saw the phone over USB (`system_profiler` listed no iPhone; `devicectl` transport `localNetwork`). So the probe ran as a **release build** (`AUTORUN=true`), installed and launched with `xcrun devicectl` over the network tunnel. Release builds don't forward `print` to the devicectl console, so the probe also wrote its value-free PNFEAS lines to the app's `tmp/` folder, which was copied back with `devicectl device copy from`. The first launch failed with "Unable to launch … because the device was not, or could not be, unlocked"; after the Founder unlocked the phone the run completed.

| Check (30-day window unless noted) | Observed |
|---|---|
| Permission | Status before `unnecessary` (already answered); `requestAuthorization` returned in 3 ms with no sheet; `hasPermissions` `null` for all three types |
| STEPS samples | **1,160** in 30 days, read in 38 ms; uuid/sourceId/sourceName/deviceModel filled 1,160/1,160; `metadata` 0; recordingMethod `automatic` 1,160 |
| Step sources | **1 distinct source** (device class: phone). **No Apple Watch or third-party step source** on this phone |
| Samples per day (phone) | median **37**, max **53**, data on 31 days |
| Same-source overlap | 0 overlapping pairs; time-union overlap share **0.0** (`(raw − union)/raw`) |
| Cross-source overlap | 0 (only one source) |
| Raw sum vs HealthKit daily totals (7 days) | ratio **1.0**; without manual entries also 1.0 (no manual steps) |
| DISTANCE_WALKING_RUNNING | 1,160 samples (same count as steps), 1 source, read in 23 ms |
| WORKOUT | **0** workouts in 30 days |
| Re-read stability | Same UUID set on a second read for all types |
| Revision frequency | **Not measured** (needs repeated runs over time; a single run can't show revisions) |

**Status:** a real-device data run is now recorded. It covers **one phone-only source** with no workouts. Still **not observed**: Apple Watch data, third-party apps writing to Apple Health, cross-source behaviour, workouts on a real device, revision frequency, and background sync. Sizing input for DATA_MODEL §3.4: ~37 samples/day for a phone-only user (one person, one month; not a population estimate).

### 6.3 Android / Health Connect — **not run**

Founder declined downloading an Android emulator image (2026-11-24). No Health Connect observation exists. `health` 14 requires compileSdk 37 and AGP 9.1 (changelog, not built). Phase 1 deliverable 7 is therefore incomplete for Android.

### 6.4 Conclusions (status 2026-11-25)

**Evidence base:** one iOS simulator run with data written by the prototype itself (single source). No real-device data and no Android data. The conclusions below are limited to that.

| # | Question (§5) | Answer from observed results | Confidence |
|---|---|---|---|
| 1 | Can a Flutter app read the D-019 types on iOS with the `health` plugin? | **Yes** on the simulator: steps and workouts read, with UUIDs, source IDs and workout summaries | Medium (simulator only) |
| 2 | Permission flow | One system sheet with per-type toggles; read grants are not visible to the app (`hasPermissions` = `null`); `getRequestStatusForAuthorization` distinguishes first request vs answered | Medium |
| 3 | Stable IDs for idempotent import | UUID sets identical across two reads → usable as `source_id` | Medium |
| 4 | Does HealthKit de-duplicate for us? | **Not for same-source overlaps**: daily totals equalled the raw sum (ratio 1.0) despite 7 overlapping samples. Cross-source behaviour **not observed** | Medium for same-source; none for cross-source |
| 5 | Trust metadata | `recordingMethod` reflects what the writer claims (our writes read back as `automatic`); workout metadata written by us read back empty; `deviceModel` empty | Medium |
| 6 | Distance | Workout distance does not appear as distance samples; must be read from workout summaries | Medium |
| 7 | Latency | Reads of 28 / 2 samples took 35 / 9 ms; 14 daily-total calls took 43 ms. Small dataset only, not representative of real history | Low |
| 8 | Real device | iPhone 15: signing, install, permission and reads work. One phone source, ~37 step samples/day (median), no overlaps, platform total = raw sum (§6.2) | Medium for a phone-only user; one person only |
| 8b | Apple Watch, third-party sources, background sync | **Not observed** | — |
| 9 | Android / Health Connect | **Not observed** (§6.3) | — |

**Design consequences already justified by these observations:**
- The server de-duplicates step data itself, or counts only one declared daily-total source per participant (R-MET-4). Raw samples are never summed naively.
- `recordingMethod` and read-back metadata are not trust signals (RK-014). The C3 trust model should rely on `source_id` + origin app + overlap checks.
- Challenge distance comes from workout summaries, de-duplicated against distance samples.

**Recommendation:** D-019 looks technically feasible on iOS, but the feasibility study (RK-012) is **not complete**. Before Phase 3 estimates:
1. Done for a phone-only user (§6.2). Still needed: a run with **Apple Watch** data and at least one **third-party fitness app** writing to Apple Health, plus a second run days later to measure revision frequency.
2. A Health Connect run, at least on an emulator (blocked on image download approval) and on a real Android device before Phase 5 (RK-021).

## 7. Product app end to end on the simulator — observed 2026-11-26

Run of the real app (not the prototype) against the local API and Postgres. Simulator iPhone 18 Pro, iOS 27.0, Flutter 3.47.2, `health` ^14.0.0, DEV sign-in, demo account seeded by `scripts/seed_demo.py` (its steps use device key `healthkit:phone`).

**Seeding.** The throwaway prototype `prototypes/health-feasibility` (built with `--dart-define=SEED=true`, bundle `dev.projectnext.healthfeasibility`) wrote **29 records** to HealthKit on the simulator: 3 step samples a day (08:00, 13:00, 19:00; 30 min each), one overlapping same-source sample a day (08:10–08:25, 500 steps), and 2 running workouts (5,000 m each). That gives a **second source** beside the seeded `healthkit:phone` data.

**Steps in the app.**
1. Profile → Onaylar: turned off "Apple Health … adımlar" (HEALTH_STEPS). Track then showed no steps (consent enforced on reads). Screenshot: `screenshots/v1_2/HK-1_track_before__dark_tr_1.0.png`.
2. Track → Apple Health "Bağla" → the S-331 primer → "Devam et" → the OS sheet. It asked for **read access to two types only (Adım, Antrenmanlar)**, with no write section. Screenshot: `HK-2_os_sheet_read_only__dark_tr_1.0.png`. Granted "Son 30 gün", Allow.
3. The app imported, and the source row changed to "Kurulum tamam". Screenshot: `HK-3_track_after_sync__dark_tr_1.0.png`. API log: `POST /track/step-samples/batch 200`, `POST /track/device-activities/batch 200`.
4. "Şimdi eşitle" again (idempotency): both POSTs 200, row counts unchanged.
5. Home: `HK-4_home_after_sync__dark_tr_1.0.png`.

**Observed in Postgres (demo user, after both syncs):**

| Check | Result |
|---|---|
| New step samples, key `healthkit:dev.projectnext.healthfeasibility` | **27** samples, raw sum **26,110** (the OS returned 27 of the 29 records as steps in the 7-day window; 2 records are workouts) |
| Per-device union (same-source overlap) | **3,400**/day for past days (raw 3,900: the 500-step overlap is removed), **2,210** today; `overlap_corrected = true` on all 7 rows |
| Cross-device day total (`max` per device key) | Unchanged where the phone key is higher: 23–26 Nov stay 8,360 / 8,928 / 7,288 / 5,200. 22 Nov had no phone data and now has 3,400 from the new key |
| What the user sees | Track "Bu hafta" **29,776** = 8,360 + 8,928 + 7,288 + 5,200; Home today **5,200**, not 7,410 (no double count across sources) |
| Workouts | 2 new `DEVICE:healthkit` runs (24 and 25 Nov, 35 min, `distance_m` 5,000 from the workout summary); shown in Track "Son aktiviteler" as Apple Health |
| Re-sync | Still 27 samples, 3 device runs in the last 4 days, 7 daily rows for the new key |

**Limits.** Simulator, data written by our own prototype; HealthKit `sourceId` is the writing app's bundle ID, so the "device key" is really an origin app. Not yet observed: Apple Watch, third-party apps, background delivery, a real device with this app build, Health Connect (§6.3). Read grants stay invisible (`hasPermissions` = null), so "no data" remains a normal state in the UI.
