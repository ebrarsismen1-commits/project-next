# Live GPS recording in Pist (D-076)

Status: **Proposed** (DD-041). The design follows D-076 (Founder approval of in-app live GPS recording) and Pist (D-075, PIST_SPECS).
Copy keys `rec*` and `consentPurposeLocation*` are in `phase3/l10n/app_{en,tr}.arb`. iOS purpose strings are in §8.

Rules that still apply:
- **Volt:** only for you and the active state (the live route, your runner dot, the Start/primary button). Never in Fuel; a recording never appears in Fuel.
- **Amber:** only for par (the daily-share finish tick).
- **Hero numerals:** one hero numeral per screen (P-2).
- **Health data:** never written to Apple Health. That promise is on S-017: "Sağlık verilerine bir şey yazmak" is in its never-list.

---

## 1. Entry and sport choice

- **Track "+"** opens an LvSheet with two rows:
  1. **Canlı kayıt (GPS)**: "Hareket ederken süre, mesafe ve rota". It has a leading `trackOutline` icon and goes first.
  2. **Elle ekle**, which opens S-310 as today.
- **S-320 Pre-start** is a full screen, not a sheet. It needs room for the GPS state.
  - Kicker `pist.label` "CANLI KAYIT". The back button is top-start.
  - **Sport:** an `LvSegmented` lane strip: KOŞU · YÜRÜYÜŞ · BİSİKLET. The last choice is remembered, and the default is Koşu.
  - **GPS status row:** a 3-bar signal glyph (ink, never volt) plus text. The states are `recGpsSearching`, `recGpsReady`, `recGpsWeak` and the permission states in §7.
  - **Start:** a volt pill, 64 tall and full width, labelled `recStart`. It is enabled even while GPS is searching. If there's no fix after 10 s, a tertiary link `recStartWithoutGps` appears (time only).
  - **Privacy line** under Start, Plex 13 `ink.secondary`: `recPrivacyLine`, or `recPrivacyLineMinor` for 16–17.
- **First use:** the location primer (§4) shows before S-320. The OS prompt appears only after the primer's Continue.
- **No other entry points** in v1: Home has no Start button. Optional later: an iOS Home Screen quick action, "Koşuya başla".

## 2. Live screen (S-321)

```
┌─────────────────────────────┐
│ KOŞU · ▂▄▆ GPS          [🔒] │  kicker + signal + lock
│                             │
│        5,24 km              │  HERO (pist.hero 72), tap = cycle
│                             │
│  28:41        5:28 /km      │  pist.stat 34 ×2 (time, pace)
│  SÜRE         TEMPO         │  pist.label
│                             │
│   ╭──────────╮              │  route lane (§2.2)
│   │   ●━━━━━━┿━╸ ◉           │
│   ╰──────────╯              │
│ BUGÜNKÜ PAR PAYI ━━━━━━━━│   │  lane + amber tick (§2.3)
│                             │
│  [ Duraklat ]   ( ◯ Bitir ) │  secondary pill + hold ring
└─────────────────────────────┘
```

### 2.1 Numbers

- **Hero:** distance (`pist.hero` 72, Big Shoulders 900). Tap the hero to cycle **distance → time → pace (speed for Bisiklet)**, and the other two become the stat pair. The choice is remembered per sport.
- **Stat pair:** `pist.stat` 34, each under a `pist.label` (SÜRE, TEMPO or HIZ, MESAFE).
- **Pace and speed:**
  - Run and walk: pace in m:ss per km, as `recPaceValue` "{pace} /km". It's a rolling 30 s average and shows "–:–" until 100 m.
  - Ride: speed in km/h (`recSpeedValue`).
- **All changing numbers use `LvFixedDigits`**, because Big Shoulders has no tabular figures. Without it, the hero jitters every second.
- **Formatting:** locale-formatted (tr "5,24 km"), with every number isolated (DD-032).
- **VoiceOver:** the hero is a single live region with a summary ("5,24 kilometre, 28 dakika 41 saniye"). It updates at most every 10 s, and on each full km.
  - Each km also triggers a `recSplitAnnounce` announcement and one light haptic. There are no audio cues in v1.

### 2.2 Route as a lane, no map

- **No map tiles.** There's no third-party map SDK and no location sent to a tile server; this is part of the privacy promise.
- **Projection:** a local equirectangular projection, fitted to a 343×180 box with 16 pt padding, **north-up**. The scale re-fits smoothly (`motion.duration.slow`) when the route leaves the box.
- **Drawing:**
  - The route is a 7 pt `pist.laneFillYou` (volt) stroke with round joins, between two 1 pt `pist.laneLine` edge lines offset ±7 pt (a lane), on `bg`.
  - Your position is a 14 pt volt runner dot with a 3 pt `bg` ring.
  - The start is a 10 pt `ink.primary` dot.
  - There's no grain and no amber in the route.
- **Pauses:** segments between pause and resume, and GPS gaps, draw as a 1 pt dashed `pist.dashed` connector, not as a lane.
- **Scale:** a scale bar at the bottom-end in Plex 11 `ink.tertiary` ("200 m"). There's no compass, since the view is always north-up.
- **RTL:** **the route never mirrors.** Geography is not text. Only the chrome around it (scale-bar position, labels) mirrors.
- **Accessibility:** the route is decorative (`excludeSemantics`). The numbers carry the meaning.

### 2.3 Progress toward today's par

- **Layout:** one full-width lane (`pist.laneTrack` with a 4 pt volt fill) and an **amber finish tick** at today's counted share.
  - The label is `recParProgress` "Bugünkü par payı: {done} / {cap}".
  - The fill never passes the tick. Above the cap, the fill stays full and the text switches to `recParCapped`.
- **Unit:** the unit is the par's own unit. **If a recording can't be expressed in that unit** (see open question Q1, for example a steps par with no step count from GPS), hide the lane and show `recParAfterSave` instead. Never invent a conversion on the client.
- **Challenges:** challenge progress is not shown on the live screen. It appears in the summary (§3).

### 2.4 Controls

- **Pause / Resume:** a secondary pill (52 tall, ink outline) on the start side, labelled `recPause` / `recResume`. While paused:
  - A `recPausedBanner` strip appears at the top, neutral (PIST_SPECS §3.5, info).
  - The time stops, and the numerals switch to `ink.secondary`.
  - The route connector becomes dashed.
- **Finish:**
  - A 64 pt circular button on the end side labelled `recFinish`.
  - **Hold for 1.2 s** to finish. A ring fills around the button in `ink.primary` (not volt; finishing isn't "you" winning). There's one medium haptic on completion, and releasing early cancels.
  - The hint `recFinishHold` shows on the first tap.
  - **Accessibility alternative:** with VoiceOver, Switch Control or Full Keyboard Access on, a single activation opens a confirm dialog (`recFinishConfirmTitle` / `recFinishConfirmBody`, with Bitir and Vazgeç) instead of the hold. Holds are not accessible gestures.
- **Screen lock:** a `private` icon button (top-end) labelled `recLock`.
  - It dims the controls to 30 % and blocks touches except a "hold to unlock" target (`recUnlockHold`, 1.2 s, with the same assistive alternative).
  - It keeps the screen awake only if the user has turned on "Ekranı açık tut" in recording settings. The default lets the screen sleep, and the Live Activity takes over.
- **No auto-pause** in v1.

### 2.5 Lock screen and background

- **Background location:** recording continues with the screen locked, using When In Use authorisation started in the foreground plus `allowsBackgroundLocationUpdates` and the system location indicator. This requires `UIBackgroundModes: location`; App Review notes must say "only during a user-started recording".
- **Live Activity (lock screen and Dynamic Island):**
  - Sport (`pist.label`), time and distance in Big Shoulders 28, and a volt dot for "recording" or an ink dot for "paused".
  - Interactive Pause / Resume (iOS 17+). **Finish is not on the lock screen**, to avoid accidental ends; tapping opens the app.
  - Copy: `recLiveActivityTitle`, `recPausedBanner`.
- **Interruptions:**
  - Calls and other audio don't pause the recording.
  - If the app is killed, the next launch shows `recErrorInterrupted` with `recResumeAfterCrash` and Finish.

### 2.6 AX5 and RTL

- **AX3 and up:**
  - The hero caps at 72 and the stats at 34 (the numbers are already large). The labels scale.
  - The stats stack vertically.
  - The route box collapses to a "Rotayı göster" row (`recShowRoute`), which opens it full-screen.
  - The controls stack vertically: Pause, then Finish (64 hit), both full width.
- **RTL:** the layout mirrors (Pause on the right, Finish on the left), the numbers are isolated, and pace reads "5:28 /km" as an LTR isolate. **The route does not mirror.**

## 3. Summary (S-322)

1. **Header:**
   - Kicker: the sport and the start time ("KOŞU · 07:42").
   - Hero: distance (`pist.hero`).
   - Stat pair: time and average pace or speed.
2. **Route:** the same lane drawing, static, 343×220. It has start and end dots, and **no runner dot**.
   - For adults: `recRoutePrivateNote` underneath.
   - For minors: no route is drawn at all. A neutral row says `recRouteMinorNote`.
3. **Splits** (`recSplitsTitle`, only when the distance is at least 1 km):
   - A table with km (Big Shoulders 19), split time and pace (Plex 15).
   - A thin `ink.secondary` bar shows each split's pace relative to the average.
   - **No "best split" highlight and no volt** in the table. Splits are information, not a race against yourself.
4. **Counted toward par:**
   - A row with the 2×14 amber finish glyph and `recCountedTowardPar` "{amount}", in the par unit, as the server will count it.
   - If the daily cap applies: `recCountedCapped` with `{cap}`.
   - If the par unit doesn't match (Q1): `recParAfterSave`.
   - **Challenges:** one row per active challenge that this activity qualifies for, with the crest and `recCountsForChallenge`. There are no rank predictions.
5. **Filtered segments:** if the server or client filtered implausible-speed segments (ANTI_CHEAT), show a neutral info strip with `recSpeedFiltered`. It never accuses and never shows numbers.
6. **Actions:**
   - Primary `recSave` (volt pill).
   - Destructive text button `recDiscard`, which opens a confirm (`recDiscardConfirmTitle` / `recDiscardConfirmBody`).
   - Adults only: a tertiary `recRouteDelete` keeps the activity and deletes the route.
7. **Too short** (under 60 s or under 50 m with GPS): `recTooShort` with Discard as the only action.
8. **Offline save:** the item uses the D-073 Not-synced states (`logNotSynced*`). The daily manual limit does not apply to recordings unless governance decides otherwise (Q3).

## 4. Location permission primer (S-323)

- **Layout:** the same layout as the S-017 Health primer. The `trackOutline` icon at 48 pt, a Plex 28 title, no grain, no step strip.
- **Copy:**
  - Title `recPrimerTitle`, body `recPrimerBody`.
  - Three checked points (ink checks): `recPrimerPoint1`–`3`, with `recPrimerPoint2Minor` for 16–17.
- **Buttons:** the primary is the existing Continue label. It requests **When In Use only**, never Always. The tertiary is the existing "Şimdi değil".
- **Consent:** location is also an app consent purpose (§5). The primer's Continue turns on `LOCATION_RECORDING` and shows the OS prompt. Turning the consent off later stops recording entirely; Track "+" then shows `recConsentOff` under a disabled live row.

## 5. Consent purpose (pending counsel)

- `consentPurposeLocation`: "Canlı kayıt sırasında konum" / "Location during live recordings".
- `consentPurposeLocationBody`: see the ARB.
- Both are marked **PENDING COUNSEL** in the ARB description, like the other purpose texts (D-053/D-054). They're off by default, and S-014 lists the purpose after "Mesafe". Counsel must confirm:
  - Retention: routes are kept until the user deletes them or their account, and minors' routes are never stored.
  - That location isn't used for anything else.
  - The legal basis.

## 6. Route privacy

- **Adults:** a route is private by default. Only its owner sees it. Crews, challenges and boards get **totals only** (distance, time, counted par amount), never coordinates or start/end points.
  - Data export includes routes (GPX in the export bundle).
  - Account deletion removes them.
- **Minors (16–17):** routes are **not saved**. Coordinates live in memory only, for the live drawing, and are dropped at the summary; only time and distance are kept. The copy says so at S-320, in the primer and in the summary.
- There is **no route sharing** in v1. If it's ever added, it needs a new D-decision and a start/end privacy radius.

## 7. Error and weak-GPS states

| State | Where | Treatment | Keys |
|---|---|---|---|
| Searching for GPS | S-320 | Signal glyph animates (static under Reduce Motion). Start is enabled. | `recGpsSearching`, `recStartWithoutGps` (after 10 s) |
| Weak GPS (accuracy > 30 m) | S-320 and S-321 | Signal shows 1 bar. Info strip, dismissable. | `recGpsWeak` |
| GPS lost (no fix for 15 s) | S-321 | Info strip. Time continues, the route connector is dashed. | `recGpsLost` |
| Permission denied or restricted | Track "+" → S-320 | Full-width notice with `errorOutline` and Open Settings. A time-only start is still offered. | `recPermDeniedTitle`, `recPermDeniedBody`, `recPermOpenSettings`, `recStartWithoutGps` |
| Precise Location off | S-320 | Info strip plus a tertiary action that asks for temporary full accuracy (`PreciseRoute` purpose key). | `recPreciseOffBody`, `recPreciseAllowOnce` |
| Consent off | Track "+" | The live row is disabled with an explanation, linking to Onaylarım. | `recConsentOff` |
| Low battery (≤ 10 %) | S-321 | Info strip, once. Never stops the recording. | `recLowBattery` |
| App killed or crashed mid-recording | Next launch | Sheet offering resume or finish, with data kept up to the last fix. | `recErrorInterrupted`, `recResumeAfterCrash` |
| Save failed or offline | S-322 | Kept on the phone in the Not-synced state (D-073). | `recErrorSaveFailed` |

Every state is neutral. None uses volt or amber, and none uses red except the `errorOutline` icon on permission denied.

## 8. iOS purpose strings (InfoPlist.strings, en and tr)

| Key | en | tr |
|---|---|---|
| `NSLocationWhenInUseUsageDescription` | Your location is used only while you record an activity, to measure distance and draw your route. Only you can see your route. | Konumun yalnızca bir aktivite kaydederken, mesafeyi ölçmek ve rotanı çizmek için kullanılır. Rotanı yalnızca sen görebilirsin. |
| `NSLocationTemporaryUsageDescriptionDictionary` → `PreciseRoute` | Precise location makes this recording's distance and route accurate. | Kesin konum, bu kaydın mesafesini ve rotasını doğru ölçer. |

- **Do not** add `NSLocationAlwaysAndWhenInUseUsageDescription`. Only When In Use is requested.
- ar stays a placeholder (AR_COPYWRITER_LIST).
- The strings are true for minors too: their route isn't stored, so "only you" still holds.

## 9. Open questions (governance / Challenge)

> **Decided 2026-11-28 (governance, D-076 details):**
> - **Q1 = (a).** A recording counts only toward distance- and minute-based pars and challenges. Home steps keep coming from Apple Health, with no client-side conversion.
> - **Q3:** a recording is not a manual create, so the D-073 limit doesn't apply; its own plausibility checks do.
> - **Q2 and Q4** are with Challenge (dedupe precedence vs Apple Watch, and per-sport speed thresholds). The UI follows Challenge's answer.
> - **Counsel items** (route retention, no storage for minors) are on the Founder's legal list.

- **Q1: what a recording counts toward.**
  - The Home par is `steps_par_week`, and GPS gives distance and time, not steps.
  - Options: (a) it counts only toward distance- and minute-based pars and challenges, and the Home steps par gets the steps that Apple Health already records; (b) a server-side conversion.
  - I recommend (a). There's no invented conversion, and the UI hides the lane when the unit doesn't match (§2.3).
- **Q2: duplicates.** An Apple Watch or another app may record the same workout into Apple Health.
  - The server must dedupe overlapping time windows from the same user and prefer one source (I suggest the in-app recording).
  - Otherwise par is double-counted.
- **Q3: D-073 limits.** Is a recording a "manual create" under the 10/day limit? I recommend no: it is sensor data, with its own plausibility checks.
- **Q4: speed plausibility thresholds per sport** (ANTI_CHEAT). The client only shows `recSpeedFiltered`; the server decides what counts.
