# Screen Review — iOS vertical slice

- **Maintainer:** Brand & Product Design workstream
- **Status:** **Round 1 reviewed (2026-11-26):** 20 PNGs, iPhone 18 Pro simulator, iOS 27. All `tr` at 1.0: 16 light, 4 dark. Some app code was also read to confirm findings.
- **Reviews against:** [../DESIGN_SYSTEM.md](../DESIGN_SYSTEM.md) (final), [FLUTTER_COMPONENT_SPECS.md](FLUTTER_COMPONENT_SPECS.md) §6 checklist, [UX_COPY_PHASE3.md](UX_COPY_PHASE3.md).
- **Slice scope (governance):** onboarding, the 5 tabs, Track, Fuel, Profile, deletion.
- **Routing:** the fix list goes to Engineering directly, with a copy to governance.

## How findings are ranked

| Priority | Meaning | Examples |
|---|---|---|
| **P0 — blocking** | Breaks an approved rule or blocks a user | Fuel uses par amber, brand green as data, error red, a target or "remaining/over" (D-017, D-043). Text or controls under contrast minimums, under 44 pt targets, unlabeled controls. Overflow or clipping at large text. RTL layout not mirrored, or numbers flipped. Consent toggles on by default. Deletion > 3 taps or guilt copy. A logo or app name shown (D-032). |
| **P1 — fix before release** | Wrong component, token or copy | Raw colours, ad-hoc buttons, strings not from the ARB, a disabled button without a reason, the wrong empty state, a missing privacy line on Fuel. |
| **P2 — polish** | Spacing, alignment, motion, type details | Off-scale spacing, radius, weight, icon mirroring of non-directional icons. |

## Screenshots needed to check the blocking rules

Without these variants, the P0 checks for dark mode, RTL and large text can't be done from screenshots.

| Screen | light · en · default | dark · en | light · **ar** (RTL) | light · en · **AX5 / largest text** | light · **tr** |
|---|---|---|---|---|---|
| S-001 Welcome | ✓ | | | | ✓ |
| S-011 Age gate (unset + set) | ✓ | | ✓ | ✓ | |
| S-014 Consents | ✓ | ✓ | | ✓ | ✓ |
| S-100 Home (adult; and the minor fixture if built) | ✓ | ✓ | ✓ | ✓ | ✓ |
| S-300 Track | ✓ | ✓ | ✓ | ✓ | |
| S-310 Log activity | ✓ | | | ✓ | ✓ |
| S-400 Fuel today (with entries + empty) | ✓ | ✓ | ✓ | ✓ | ✓ |
| S-412 Portion sheet | ✓ | ✓ | | | |
| S-500 Profile | ✓ | ✓ | | | |
| S-531 → S-534 Delete flow (each step) | ✓ | ✓ | | ✓ | ✓ |
| Any offline or error state built | ✓ | | | | |

Suggested file names: `S-400__dark_en_1.0.png`, `S-400__light_ar_1.0.png`, `S-400__light_en_ax5.png`.

## Findings — round 1

### What already passes
- **Fuel colour rule (D-017, DD-024, DD-030):** macro blue/teal/plum with text labels; the split bar shows grams, with no end line and no target or "remaining" text. No par amber, data green or error red appears in Fuel, Home's Fuel card, or dark mode. The privacy line is on every Fuel surface.
- **Age gate:** no default month or year. Continue is disabled and shows the reason "Ay ve yılı seç".
- **Consents:** all 5 toggles off by default, following the API purposes, with no marketing toggle (D-058). The legal-text slot is clearly marked as pending.
- **Deletion:** 1 tap from Profile (target ≤ 3). The timeline shows real dates (26 Ara 2026, 30 days). "Devam et" is neutral; red appears only on the final button and the row text. No guilt copy. The done screen states the date.
- **Brand:** no logo or app name anywhere (D-032).
- **Type and numbers:** IBM Plex Sans/Mono are bundled and render; TR number format is correct (43.000, 1.260). The app's ARB files contain all 323 design keys unchanged.
- **Dark mode:** tokens are right on Home, Track, Fuel and Profile.

### P0 — blocking

| # | Screen | Finding | Fix |
|---|---|---|---|
| P0-1 | S-300 Track | **"Apple Sağlık'tan oku" triggers the HealthKit prompt directly** (`track.dart` `_readHealth` → `requestAuthorization`). The S-331 permission primer (what we read, what we never do, Not now) is skipped. | The button opens S-331 (`LvPermissionPrimer`). Only its Continue calls `requestAuthorization`. After a grant, show S-332/S-333. |
| P0-2 | S-300 → API | **Health data is read and uploaded without checking the S-014 consents.** `HEALTH_STEPS` and `HEALTH_WORKOUTS` default to off, and no code checks them: the app reads and uploads regardless, and the API records consents but never enforces them. That breaks the meaning of "off until you turn it on" (PRIVACY_BY_DEFAULT §3). | App: if the relevant consent is off, the button opens S-331, and Continue records the consent (`POST /me/consents`) before the OS prompt. API: reject health uploads without a granted consent (403 problem+json). Same rule for distance. |
| P0-3 | S-400 Fuel → API | **Same gap for Fuel:** food logs are accepted while `SENSITIVE_DATA_PROCESSING` is off (the default). | First Fuel use with consent off: a short consent sheet (approved wording plus a toggle) before the first entry. API: enforce it. Revoking stops processing and offers deletion (S-522). |
| P0-4 | All | **RTL, AX5 and EN not captured.** These P0 checks can't be done yet: mirroring, flipped numbers, overflow at large text. | Capture the variants listed in the table above. They are required before this review can pass. |

### P1 — fix before release

| # | Screen | Finding | Fix |
|---|---|---|---|
| P1-1 | S-100, S-300 | **"Bu hafta" shows a rolling 7 days ending today** (Cum → Per), not a calendar week. TR weeks start on Monday (Pzt). The code uses `today − 6 days`. | Use the locale's week start (`MaterialLocalizations.firstDayOfWeekIndex`) and the current week; future days get an empty stub. If a rolling window is wanted, the label must say "Son 7 gün" (new key). |
| P1-2 | S-300 | All activities use the dumbbell icon (`Icons.fitness_center`), including Koşu and Pilates. | Map icon to sport family: running → `directions_run`, walking → `directions_walk`, cycling → `directions_bike`, swimming → `pool`, strength → `fitness_center`, pilates/yoga → `self_improvement`, team → `sports_soccer`, other → `bolt`. |
| P1-3 | S-300 | The source row says "Apple Health", but the button says "Apple Sağlık'tan oku" (an Engineering key). The names are mixed, and "oku" describes our mechanics, not the user's benefit. | Rename `healthReadNow` → `sourceConnect` ("Bağla" / "Connect") when not connected. When connected, add a new key `sourceSyncNow`: "Şimdi eşitle" / "Sync now". Keep "Apple Health" as the source name in both languages (it's how our copy and Apple's TR settings path refer to it). |
| P1-4 | Arena placeholder | Engineering's copy uses English loanwords ("Challenge'lar", "Crew'ler") and "par'ına", against DD-036. "Çok yakında" implies a timing promise. | `arenaComingTitle`: "Mücadeleler yakında" / "Challenges are coming". `arenaComingBody`: "Ekipler ve mücadeleler bir sonraki güncellemeyle geliyor. Kaydettiğin aktiviteler şimdiden par hedefini oluşturuyor." / "Crews and challenges arrive in a later update. The activity you log now already builds your par." |
| P1-5 | S-531 | The Health note (`deleteWhatHealthNote`) is missing. It tells users Health data stays on the phone and to remove our access there. | Add it under the timeline as an `LvBanner.info`. |
| P1-6 | S-536 | The signed-out/deleted screen still shows the tab bar, so a signed-out user sees app navigation. | Render S-536 outside the authenticated shell; Bitti → Welcome (S-001). Also hide the tab bar for the whole deletion flow (S-531–S-534): it is a focused task. |
| P1-7 | S-002, S-533 | DEV sign-in and the reason "ADR-0006 / provider setup pending" are hard-coded English. That's acceptable for local builds only. | Put DEV UI behind a compile-time flag (`--dart-define=DEV_AUTH=true`) that release builds can't enable, and add a test for that. When ADR-0006 lands: the Apple button follows Apple's HIG style (black/white, system label) and Google follows its branding; S-533 shows only the providers linked to the account. |
| P1-8 | S-014 | There is no back button (S-010 and S-011 have one). | Add a back button, keeping the toggle state. |
| P1-9 | Onboarding | "Adım 1/3, 2/3, 3/3" counts only region, age and consent. The flow continues past S-014 (about you, activities, Health, how par works). | `stepOf(step, total)` counts the real steps, or drop the counter after consent. Never show "3/3" while steps remain. |

### P2 — polish

| # | Screen | Finding | Fix |
|---|---|---|---|
| P2-1 | Fuel, Home, Track | Units are set in Plex Mono with a wide gap ("300  kcal", "30  dk"), which reads like a typewriter. | Number in `numeric.inline/row` (Mono); unit in Sans `footnote`/`inkSecondary` with a thin space. Profile stat tiles currently use Sans for numbers; switch them to `numeric.row` for consistency. |
| P2-2 | S-400 | Entries have no macro line (spec `LvFoodEntryRow`). Only Breakfast and Lunch are visible; check that Dinner and Snacks render below. | Add the per-entry macro line (P/C/F with squares) as a caption. |
| P2-3 | S-100 empty | The empty Fuel card shows "0 kcal · Protein 0 g…". | When the day has no entries, show `fuelEmptyTitle` with an "Ekle" action instead of zeros. |
| P2-4 | Tab bar | Material 3 pill indicator instead of the spec's 2 px top indicator. | Acceptable as a platform pattern; the selected label and icon are already `brandPrimary`. Keep it if Engineering prefers, and update the spec. Low priority. |
| P2-5 | S-534 | Dialog uses the Material defaults: radius ~28 and a regular-weight title. | Radius `lg` 10; title `title2`/600. |
| P2-6 | S-011 | Labels sit in the outline notch (Material). The spec says label above the field. | Labels above as `footnote`/600, field without a floating label. |
| P2-7 | S-010 | Region rows use navigation chevrons but act as a selection. | Use radio rows, or keep the chevron only if a sub-step follows. |
| P2-8 | S-500 | "Çıkış yap" has a chevron but is an action. Settings rows sit directly on Profile, with no Settings or Account grouping. | Chevron off for actions; group the rows under "Hesap" (Account) when more settings arrive. |
| P2-9 | Captures | The iOS status bar shows the "◀ Morning Cup" back-link, because the app was opened from another app. | Launch from the home screen or Xcode before capturing. |

### Copy review of keys Engineering added
| Key | Verdict |
|---|---|
| `arenaComingTitle`, `arenaComingBody` | Replace (P1-4) |
| `healthReadNow` | Replace with `sourceConnect` / new `sourceSyncNow` (P1-3) |
| `legalTextPending` | OK for dev builds; it must never appear in release (gate it with the legal-document loader) |
| `devSignIn` | OK behind the DEV flag (P1-7) |
| `regionTurkey/Europe/Americas/Arab` | TR OK. EN: "Türkiye", "Europe", "The Americas", "Arab countries". The region list itself must match what counsel and E define per D-025. |
| `profileStatsXp` | OK ("XP") |

## Round 2 needs
1. Fixes for P0-1 to P0-3, with a screenshot of the S-331 primer and of the consent-off behaviour on Track and Fuel.
2. The missing variants (P0-4): `en`, `ar` and AX5 for S-011, S-014, S-100, S-300, S-400 and the deletion steps.
3. The screens not yet captured: S-310, S-412, export (S-535).
