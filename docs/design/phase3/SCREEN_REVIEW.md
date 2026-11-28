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
| ↳ | | **Superseded 2026-11-28:** the fix stands (calendar week, not rolling 7 days), but the week start is now the server's ISO week (Mon–Sun) in every locale, not the locale's first day. | |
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

---

## Round 2: v1.2 "Night track" (2026-11-26)

- **Captures:** `docs/engineering/screenshots/v1_2/`, 18 PNGs. S-100, S-300, S-400 and S-500, each in dark-tr, light-tr, dark-tr-AX5 and dark-ar, plus Home scrolled and Fuel consent-off.
- **Reviewed against:** [REDESIGN_V1_2.md](REDESIGN_V1_2.md) §7.

### Acceptance §7: what passes
| # | Check | Result |
|---|---|---|
| 1 | No card boxes | ✅ Grouping uses space, hairlines and labels |
| 2 | Zero volt in Fuel | ✅ Dark, light and the consent gate. "Ekle" is ink and the tab pill is ink. Home's Fuel summary has no volt either |
| 3 | Amber par-only | ✅ Hero par tick, chart par/day line and chip. Glow is on in dark only |
| 4 | Plex Sans tnum; mega/hero sizes | ✅ %53 mega with a volt % sign; Fuel 1.260 hero; units are separate spans |
| 5 | Pills 52, no shadows | ✅ Outline "Çıkış yap", neutral pill on the gate |
| 6 | Icons render | ✅ |
| 8 | Light: ink hero, volt only on ink | ✅ Today bar ink, par #A87400, "Takip" ink |
| 9 | RTL mirroring | ✅ Fill from the right, par line on the left, week starts Saturday (superseded 2026-11-28: ISO Mon–Sun, mirrored), rank and labels mirrored |
| — | Round 1 P0-3 (Fuel consent) | ✅ A gate now blocks Fuel while SENSITIVE_DATA_PROCESSING is off |
| — | Round 1 P1-1, P1-2, P1-3, P1-4, P2-1, P2-2, P2-3 | ✅ Calendar week (Mon start in TR), sport icons, "Şimdi eşitle", Arena copy, Sans numerals, macro captions, Fuel empty state |

### Still open: P0
| # | Finding | Needed |
|---|---|---|
| P0-1 (round 1) | Health primer S-331 can't be checked: the captures show Apple Health already connected | A capture of the not-connected state: the "Bağla" tap must open `LvPermissionPrimer` before the OS prompt |
| P0-2 (round 1) | Health consent enforcement (app + API 403) is still unverified | A capture of the HEALTH_* consent-off state, plus confirmation that the API test covers the 403 |

### P1: fix before release
| # | Screen | Finding | Fix |
|---|---|---|---|
| R2-1 | S-400 consent gate | The copy reuses the onboarding sentence ("Her seçenek sen açana kadar…"), the title is just the purpose label "Beslenme kaydı", and the button "Onayların" sends the user to a settings list | Use the new keys `fuelConsentTitle` / `fuelConsentBody` / `fuelConsentAction` ("Beslenme kaydını aç" / … / "İncele ve aç"). The action opens a sheet with the approved purpose text and the toggle; turning it on returns straight to Fuel. Keep the neutral pill (no volt) |
| R2-2 | Screen titles at AX5 | "Beslenme" breaks **mid-word** ("Beslen / me"); Home's greeting fills the whole first screen | Clamp `screenTitle` and the greeting at **1.6×** (`TextScaler.clamp(maxScaleFactor: 1.6)`) and never break inside a word: if one word still doesn't fit, use `FittedBox(fit: scaleDown)`. Body and labels keep full scaling |
| R2-3 | AX5 icons | The privacy lock (16 px) and the date chevrons stay tiny next to AX5 text | Scale inline icons with text up to 1.6× (`IconTheme` size × clamped scaler) |
| R2-4 | AR digits | The date uses Eastern Arabic digits (٢٦ نوفمبر) while the stats, chart and hero use Western digits | One rule from the user's digit setting (S-015) for **all** numbers. Pass the locale + `numberingSystem` to every `NumberFormat`/`DateFormat` |
| R2-5 | AR bidi | Even with English fallback strings, mixed runs reorder ("of 55,800 steps 41,912", "day left 1"). Once the Arabic copy lands, the same will happen to numbers | Wrap every placeholder value in an LTR isolate (`⁦…⁩`) when the ambient direction is RTL (DD-032). Add an `ar` golden that asserts the order |

### P2: polish
| # | Finding | Fix |
|---|---|---|
| R2-6 | The chart chip shows "Günlük par 7,97 B": a two-decimal compact form is hard to read | Show the full rounded value, "Günlük par 7.970" (`NumberFormat.decimalPattern`, rounded to 10). Keep compact only for the today bar value |
| R2-7 | The Fuel date switcher has no right chevron on today, so the layout jumps between days | Always render both chevrons; disable the forward one on today (38 %, semantics "unavailable") |
| R2-8 | The Track source tile shows a volt filled heart for "connected" | Acceptable (Track, not Fuel). Prefer `ink.primary` for the icon and keep volt for the action only, so volt stays "do something" rather than status. Low priority |
| R2-9 | Badges show `badgesEmpty` instead of dashed tiles | Fine while no badges exist. Show the dashed tiles once the badge catalogue ships |

### Product call: P1-8 (no back on S-014)
**Decision (Brand): close P1-8 as "by design".** The account already exists at S-014, and region and age are submitted, so going back to the sign-in screens would be misleading. Conditions:
- S-014 must not trap the user. Every toggle can stay off and "Devam et" is always enabled; that's already the case.
- Quitting the app at S-014 resumes onboarding at S-014.
- If the user wants out completely, Account → Delete stays reachable after onboarding.

No back arrow is shown, and the system back gesture is disabled on this step only.

### Still not captured
- en variants.
- Light AX5.
- Onboarding, Welcome, deletion flow and sheets in v1.2 (Engineering lists these as out of this pass).
- The primer and Health consent-off states for P0-1/P0-2.

---

## Round 3: Welcome, sign-in and deletion in v1.2 (2026-11-26)

Captures: S-001 dark/light, S-002 dark, S-531, S-533, S-534 dark (`v1_2/`).

| Screen | Result |
|---|---|
| S-001 Welcome | ✅ `onboardingTitle`; mini par illustration (volt fill, glowing amber line; on an ink block in light); list rows with icon tiles, not cards; volt pill "Başla" in dark and ink + volt label in light; ink/volt text "Zaten hesabım var". No logo or app name |
| S-002 Sign-in | ✅ for a DEV build: outline provider pills, disabled with a reason. P1-7 still stands: the DEV button and the English reason must be compile-time DEV only. When ADR-0006 lands, the Apple button follows Apple's HIG style (white filled on dark, black on light), not a generic outline |
| S-531 | ✅ No tab bar; timeline with the real dates (26 Ara 2026); Health banner (closes round 1 P1-5); export as a text action; **tonal** "Devam et", not destructive |
| S-533 | ✅ No tab bar; re-auth (DEV only for now) |
| S-534 | ✅ Radius-20 dialog, 700 title, the date in the body, destructive pill on top, "Vazgeç" below as a normal-weight text action. No guilt copy, no countdown |

**P2:**
- **R3-1 (Welcome):** the caption under the par illustration repeats welcome row 2 word for word ("Kendi par hedefinin %100'üne ulaş, zirveyi paylaş."). Drop the caption and give the illustration a semantics label instead ("Par çubuğu örneği: hedefin %70'i"). Alternatively, keep the caption and change row 2's body to the explainer line "Par hedefin kendi geçmişinden gelir; herkes kendi çizgisine koşar." Brand prefers dropping the caption.

**Still to capture:**
- **S-536** (signed out / deleted, outside the tab shell, "Bitti" → Welcome).
- The onboarding steps with the new `LvStepHeader` (S-010, S-011, S-014), to check P1-9 (real step total).
- The P0-1 / P0-2 states from round 2.
- `en` and light AX5.

---

## Round 4: fixes for rounds 1–2 (2026-11-26)

Captures in `v1_2/`: `S-300…health_off`, `S-331…primer`, `S-100…health_off`, `S-400…consent_off` / `consent_sheet`, the `light_tr_ax5` set and the `dark_en` set. Plus the API test `test_consent_enforcement.py`.

| Item | Result |
|---|---|
| **P0-1 Health primer** | ✅ **Closed.** "Bağla" opens `LvPermissionPrimer` (reads, never-list, "Devam et" / "Şimdi değil" with equal weight); the OS prompt is reachable only through Continue |
| **P0-2 Health consent enforcement** | ✅ **Closed.** Health-off Home shows the hero calibrating with "Bağla", **no amber**, steps "–", no "Dinlenme" labels. The API returns 403 `consent_required` for steps, workouts, distance and fuel, including after revoke (test reported by Engineering; Brand has not run it) |
| R2-1 Fuel gate | ✅ New copy; "İncele ve aç" opens a sheet with the neutral "Devam et" (no volt), privacy line, settings note. The legal body is the pending-legal slot, as expected until counsel's versions arrive |
| R2-2 / R2-3 AX5 | ✅ Titles are clamped at 1.6× with no mid-word break; icons scale with text |
| R2-5 RTL isolates | ✅ An ar golden covers hero progress |
| P2 chip / chevrons / heart | ✅ "Günlük par 7.970"; both chevrons, forward disabled; heart in ink |
| P1-8 S-014 back | ✅ Blocked by PopScope, as decided |

**Residual**

| # | Finding | Fix |
|---|---|---|
| R4-1 (P1, refines R2-4) | Engineering forced **Western digits for all `DateFormat`s**. That fixes the mismatch, but it ignores the user's digit choice in S-015 ("٠ ١ ٢ ٣"). | All number and date formatting follows the **user's digit setting**: Western by default; Eastern Arabic if chosen (e.g. `NumberFormat(…, 'ar')` with the `arab` numbering system, and `DateFormat` with the same). One helper, used everywhere. If the setting isn't built yet, hide the "Rakamlar" choice in S-015 rather than offer a choice that does nothing |
| R4-2 (P2) | The S-331 primer opens as a sheet over Track with the tab bar visible. The spec says a full-screen primer | A full-screen route with no tab bar (Back = "Şimdi değil"). The sheet is acceptable for the beta if that's quicker |
| R4-3 (note) | The primer lists 3 reads (Adımlar, Antrenmanlar, Mesafe), not the 4 drafted ("Aktif süre" dropped) | Correct if that's exactly what is read; the list must match the real HealthKit types and the approved privacy text. No change needed if accurate |

**Still open for full sign-off:**
- R3-1 (Welcome caption duplicate).
- The S-536 capture.
- Onboarding step-header captures (P1-9).
- R4-1.

---

## Round 5: onboarding, S-536, new user (2026-11-26)

| Item | Result |
|---|---|
| R3-1 Welcome caption | ✅ Removed; the illustration has a semantics label. **Copy:** TR is `welcomeParIllustration` = "Par çubuğu örneği: par hedefinin %70'i" (DD-036, not "hedefin"); EN "Par bar example: 70% of your par" is OK. Now in the design ARB files |
| P1-9 step count | ✅ "Adım 1/3 · 2/3 · 3/3" matches the built flow (S-010 → S-011 → S-014). Disabled Continue on S-011 shows its reason |
| S-014 | ✅ All 5 toggles off, no back arrow, legal slot pending, the "use without turning any on" footer |
| S-536 | ✅ Outside the tab shell, the real date, no guilt copy, "Bitti" → Welcome |
| New-user Home | ✅ No amber; calibrating hero; empty state |
| Avatar fallback | ✅ A person icon instead of "·" is good |

**New findings:**

| # | Pri | Finding | Fix |
|---|---|---|---|
| R5-1 | P2 | The new-user Home shows **two volt primary pills** at once ("Bağla" in the hero and "İlk aktiviteni kaydet" in the empty state). The system allows one primary per screen | Keep "Bağla" primary in the hero; make the empty-state button `LvButton.tonal` |
| R5-2 | P1 | When no step source is connected, the hero body says "Adımların kaydedilmeye devam etsin…", which assumes a connection | Use the new key `homeHeroNotConnectedBody`: "Apple Health'i bağla ya da aktivite kaydet; par hedefin belirlensin." / "Connect Apple Health or log activity, and we'll set your par." Keep `homeHeroCalibratingBodyGeneric` for connected-but-calibrating |
| R5-3 | note | With no display name, the greeting falls back to "Ana sayfa". Fine as a fallback, but S-015 "About you" (display name, units, digits) and S-016–S-018 are not in the built onboarding | Not a design defect. Flag to governance as a scope gap: without S-015 there is no name (so no "Günaydın, Ana"), and the digit choice from R4-1 has nowhere to live yet |

**Still open from earlier:** R4-1 (digit setting; hiding the choice is acceptable while S-015 isn't built), R4-2 (primer full screen, P2).

### Brand sign-off: iOS vertical slice, v1.2
**Signed off for Founder review on the simulator.** All P0s are closed (P0-1 to P0-4). The v1.2 visual system meets REDESIGN_V1_2 §7 in dark and light, TR, EN, AR (layout) and AX5. The remaining items are R4-1 (P1, can be satisfied by hiding the digit choice) and R5-2 (P1, one copy key), plus P2 polish (R4-2, R5-1). None of them blocks a demo. Before an external beta: R4-1, R5-2, the counsel-approved legal texts in the legal slots, the Arabic copy (native copywriter), and Sign in with Apple per HIG once ADR-0006 lands.

---

## Round 6: closure of R4 (2026-11-26)

| Item | Result |
|---|---|
| R4-1 digit setting | ✅ **Closed.** One `digitStyle` drives every number and date (`app/lib/core/format.dart`), with a test. No "Rakamlar" choice is offered until S-015 exists |
| R4-2 primer full screen | ✅ **Closed.** Root route with no tab bar: 64 icon circle, `onboardingTitle`, read and never lists, close X and "Şimdi değil" both cancel, only "Devam et" reaches the OS prompt |
| R4-3 primer reads | ✅ **Closed.** HealthKit STEPS + WORKOUT (distance from the workout summary) matches the 3 primer lines |

**Remaining (all minor; sent in round 5):** R5-1 (one primary pill on the new-user Home), R5-2 (`homeHeroNotConnectedBody`), the `welcomeParIllustration` TR wording. Sign-off for the Founder demo stands.

---

## Round 7: R5 closure and onboarding S-015 – S-018 (2026-11-26)

| Item | Result |
|---|---|
| R5-1 one primary | ✅ "Bağla" is volt; "İlk aktiviteni kaydet" is tonal |
| R5-2 not-connected body | ✅ "Apple Health'i bağla ya da aktivite kaydet; par hedefin belirlensin." |
| welcomeParIllustration TR | ✅ |
| S-015 About you (4/7) | ✅ Label above the field, helper "Ekibin bu adı görür.", unit chips (selected = volt container + check), no body fields; the digit choice shows only in `ar` |
| S-016 Activities (5/7) | ✅ Sport chips with the correct icons, multi-select with checks, the "kısayollar" explainer |
| S-017 Health (6/7) | ✅ Primer as an onboarding step; Continue reaches the OS prompt; "Şimdi değil" skips |
| S-018 How par works (7/7) | ✅ Headline, par illustration (volt fill and glowing amber, par content), 3 numbered steps with volt numerals, "Başla" |
| `unitMi` | ✅ EN "{value} mi" / TR "{value} mil"; added to the design ARB files |
| New-user Home | ✅ Greeting with the name ("İyi günler, Ece"), calibrating hero, one volt pill |

**Findings:**

| # | Pri | Finding | Fix |
|---|---|---|---|
| R7-1 | P2 | S-015 to S-018 have no back arrow. Only S-014 must block back (the account exists); after it, the user should be able to step back and correct the name, units or activities | Show the back chevron on 5/7–7/7 (back to the previous step). On 4/7 (S-015), back stays blocked like S-014, because the step before it is consent |
| R7-2 | P2 | S-017 in onboarding has both a close X and "Şimdi değil", two exits that do the same thing | In the onboarding context, hide the X; "Şimdi değil" is the skip. Keep the X on the standalone primer from Track/Home |
| R7-3 | P2 copy | S-018 step 1 still says "son 4 haftalık aktivitenden", while the Home copy says "recent weeks" because of the longer-history floor | `parHowStep1` updated in the ARB files: "Par hedefini son haftalarındaki aktivitenden hesaplarız. …" / "We work out your par from your recent weeks of activity. …" |

**Status:** nothing at P0 or P1 is open in the slice. The Brand sign-off stands; only the three P2s above remain. The beta prerequisites are unchanged: legal texts, Arabic copy, ADR-0006.

---

## Round 8: R7 closure and restore (2026-11-26)

| Item | Result |
|---|---|
| R7-1 / R7-2 / R7-3 | ✅ Back chevrons on S-016 to S-018 (S-015 blocked); no X on the onboarding S-017; `parHowStep1` uses "recent weeks" |
| Round 1 P2-6 (S-011 labels) | ✅ Labels above the fields; no default value; disabled Continue with the reason "Ay ve yılı seç" |
| Round 1 P2-7 (region chevrons) | ✅ Kept; the age gate follows as a sub-step |
| `unitMi` | ✅ Confirmed: EN "{value} mi" / TR "{value} mil" (already in the design ARB files) |
| Restore after deletion (D-066) | ✅ Real date, primary "Hesabı geri yükle", text "Silmeye devam et", no guilt copy, restore keys. **ID note:** SCREEN_INVENTORY already lists this screen as **S-004 Restore account**. Engineering captured it as "S-537". Use S-004 in file names and code so the inventory and the map stay in sync |

**Status:** all review items from rounds 1 to 7 are closed. Nothing open in the slice at any priority, apart from the screen-ID rename (housekeeping). The beta prerequisites are unchanged: legal texts, Arabic copy, ADR-0006.
