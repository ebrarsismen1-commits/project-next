# T-10 real-iPhone checklist

**Status:** not run. The Founder holds the device; E2 runs it (RELEASE_READINESS T-10). Record each item with a capture or a short screen recording in `docs/engineering/screenshots/v2/device/`, and note the iOS version and device model.

How to install the app on the phone: [RUN_ON_IPHONE.md](RUN_ON_IPHONE.md).

These items can't be proven on the simulator. Each one names who asked for it.

## Launch and look

- [ ] **Launch screen** (Brand, T-4): on a cold start, the empty lap and the amber tick are visible on `#0B0D0C`, with no square around the mark and no white flash before Home. Record it on video, because the screen lasts under a second.
- [ ] App icon on the Home Screen and in Settings and Spotlight: the lap reads at small sizes (Brand, T-4).

## GPS recording (D-076)

- [ ] An outdoor run of about 1 km: the saved activity has **no** `GPS_SIMULATED` hold. Real points carry `simulated=false` or null (Challenge GPS_RECORDING §2.1, G-P3).
- [ ] Phone left on a table for 10 minutes during a recording: moving time stays at about 0 (Challenge GB-1, GPS-15).
- [ ] Screen off or app in the background for 5 minutes: the recording continues, and the blue location indicator shows only while recording (LocationBridge).
- [ ] Precise Location off → the banner appears → "Allow once" gives full accuracy for that recording (Brand §7).
- [ ] Touch lock in a pocket: no stray taps; hold-to-unlock works; with VoiceOver on, a single activation unlocks (Brand P2).
- [ ] App killed during a recording → reopened: the recording is restored as paused (crash-safe file).

## Health and sign-in

- [ ] HealthKit permission sheet: Turkish and English strings are correct; steps and workouts sync; a workout recorded with GPS in the app and also on the Watch merges into the app's GPS record (Challenge Q2, O-3(a′)).
- [ ] Sign in with Apple: only once F-1 is done and the capability is in Runner.entitlements (ADR-0006). A new account goes through the age gate, and deleting the account re-asks Apple.

## Release build

- [ ] A TestFlight build points at the https API from `config/prod.json`, and the DEV sign-in button is absent (T-2).
- [ ] "Send crash reports" is off by default. After turning it on, a forced error arrives at the server as a type or `code:` only, with no text (T-6).
