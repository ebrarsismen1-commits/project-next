# Flutter Component Specs and Golden Tests — Phase 3 screens

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · Phase 3 deliverable (D-056). Engineering owns the code; Brand owns the look, behaviour and copy.
- **Date:** 2026-11-26
- **Source of truth:** [../DESIGN_SYSTEM.md](../DESIGN_SYSTEM.md) (final, DD-028 / D-056) and [../tokens/level.tokens.json](../tokens/level.tokens.json). This file turns them into widget APIs and test cases. If the two disagree, DESIGN_SYSTEM wins and this file is fixed.
- **Copy:** every user-visible string comes from [l10n/app_en.arb](l10n/app_en.arb) and [l10n/app_tr.arb](l10n/app_tr.arb) and is reviewed in [UX_COPY_PHASE3.md](UX_COPY_PHASE3.md). Widgets never hard-code text.
- **Stack fit:** Riverpod 3 + go_router 5-tab shell (ADR-0002); `flutter_localizations` + `gen_l10n` (ARB/ICU). No new paid packages.
- **Scope:** Phase 3 screens only.
  - Onboarding with the age gate.
  - Home.
  - Track.
  - Fuel.
  - Profile and Settings, including export and deletion.
  - Global states.
  - Arena and Crews are Phase 4 (D-056). The Arena parts that Home shows (challenge and invitation cards) are specified here as read-only cards behind a feature flag.

---

## 0. Changes since the design system, from later decisions

| Change | Source | Effect on screens |
|---|---|---|
| **No email sign-in.** Apple + Google only | D-054 | **S-003 is removed.** S-002 has 2 buttons. Re-auth for deletion (S-533) is a fresh Apple or Google sign-in. Until ADR-0006 is approved, auth runs against local test doubles (D-056) |
| **Consent, privacy and guardian texts are counsel-approved and frozen** | D-053, D-054 | Their legal body text is **not** in our ARB files. It is loaded as a versioned legal document (PRIVACY_BY_DEFAULT §9.5) and shown verbatim. We own only the UI chrome around it (titles, buttons, the "read full notice" link). S-013 shows the approved guardian notice in place of our placeholder sentence. |
| **Consent purposes follow the API** | `Consent.purpose` in openapi-v1 | S-014 toggles are: sensitive-data processing (Fuel), Health steps, Health workouts, Health distance, Analytics. **There is no marketing toggle**: marketing isn't in the API, so it isn't in v1. Crew sharing is per-challenge consent (S-244, Phase 4). |
| **Export file lives 7 days** | PRIVACY_BY_DEFAULT §11 | S-535 copy states this. |
| Crew step in onboarding (S-019) | D-056 (Crews Phase 4) | Behind the `crews` flag. When the flag is off, onboarding ends after S-018. |

---

## 1. Theme plumbing (build first)

```dart
// lib/design_system/theme/level_theme.dart
ThemeData levelTheme(Brightness b, Locale l);     // ColorScheme + TextTheme + extensions
class LevelColors extends ThemeExtension<LevelColors> {  // every semantic role, incl. par, macro, crew, scrim, skeleton
  final Color bg, surface, surfaceRaised, surfaceSunken, inkPrimary, inkSecondary, inkTertiary,
      lineDefault, lineStrong, brandPrimary, onBrandPrimary, primaryContainer, onPrimaryContainer,
      par, parContainer, onParContainer, error, onError, errorContainer, onErrorContainer, focus,
      macroProtein, macroCarbs, macroFat, onCrew, scrim, skeleton, skeletonHighlight;
  final List<Color> crew; // 6 KIT colours, index 0–5
  // lerp() required for theme animation
}
class LevelNumerics extends ThemeExtension<LevelNumerics> { final TextStyle score, row, inline; }
abstract final class LevelSpace { static const s2=2.0, s4=4.0, s8=8.0, s12=12.0, s16=16.0, s20=20.0, s24=24.0, s32=32.0, s40=40.0, s48=48.0, s64=64.0; }
abstract final class LevelRadius { static const xs=2.0, sm=4.0, md=6.0, lg=10.0; }
abstract final class LevelMotion { static const fast=Duration(milliseconds:120), base=Duration(milliseconds:200), slow=Duration(milliseconds:300), fill=Duration(milliseconds:450); }
```

- **Values:** generated from `level.tokens.json`. Engineering picks the generator (script or Style Dictionary; no paid tools).
- **Fonts:** IBM Plex Sans, Sans Arabic and Mono (OFL) are bundled as assets. `google_fonts` runtime fetching is **not** allowed: it needs the network and leaks the IP to a third party.
- **Locale → family:**
  - `ar` → Plex Sans Arabic, using the Arabic sizes from the tokens.
  - Everything else → Plex Sans.
  - Numbers: Plex Mono with `FontFeature.tabularFigures()` in Latin locales; Plex Sans Arabic with tabular figures in `ar`.
- **Motion:** every animation checks `MediaQuery.disableAnimationsOf(context)`.
- **Lint:** ban `EdgeInsets.only(left:/right:)`, `Alignment.centerLeft/Right`, `Positioned(left:/right:)`, `TextAlign.left/right`. Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `TextAlign.start/end`.

---

## 2. Golden-test standard

### 2.1 Matrix
Every component case runs in **8 variants**:

| Axis | Values |
|---|---|
| Theme | `light`, `dark` |
| Direction / locale | `en` (LTR), `ar` (RTL, placeholder strings) |
| Text scale | `1.0`, `2.0` |

**Screens** run the same 8, plus `tr` at 1.0 in light and dark. Turkish strings run about 30 % longer and need the İ/ı casing check.

- **File name:** `test/goldens/<component>/<case>__<theme>_<locale>_<scale>.png`, e.g. `par_bar/behind__dark_ar_2.0.png`.
- **Surface sizes:**
  - Components: width 360, height = content.
  - Screens: 390 × 844 (compact phone) plus one 320 × 568 run at scale 1.0 to catch small-phone overflow.

### 2.2 Harness rules
- Use `flutter_test` `matchesGoldenFile` with a `GoldenTestHarness(theme, locale, textScaler)` wrapper. `alchemist` or `golden_toolkit` (free, BSD/MIT) are optional; Engineering decides.
- Fonts are loaded in tests (no Ahem boxes), so text width is real.
- `disableAnimations: true` and a fixed clock `2026-12-03T10:42` in the device locale's time zone.
- **Synthetic fixtures only**, from §2.4. No real names or data.

### 2.3 Assertions that run with every golden (not only pixels)
1. **No overflow:** `tester.takeException()` is null (no `RenderFlex overflowed`) in all 8 variants.
2. **Targets:** every tappable is at least 44 × 44 (`meetsGuideline(iOSTapTargetGuideline)`) and at least 48 × 48 on Android (`androidTapTargetGuideline`).
3. **Contrast:** `meetsGuideline(textContrastGuideline)`.
4. **Labels:** `meetsGuideline(labeledTapTargetGuideline)`.
5. **Semantics:** the composed label equals the spec string in §3 (`find.bySemanticsLabel`).
6. **RTL:** for `ar`, start-anchored children have `x > parentWidth/2` where the spec says "start" (e.g. rank, fill origin).
7. **Colour rules:**
   - Fuel widgets never paint `LevelColors.par`, `brandPrimary` (as data) or `error`. Checked with a `PaintRecorder` probe in widget tests, not pixels.
   - Nothing outside `LvParBar`, `LvParHistoryChart` and the starter/comeback chip paints `par`.

### 2.4 Fixtures (`test/fixtures/design_fixtures.dart`)
| Name | Values |
|---|---|
| `userAna` | display "Ana", units metric, digits western, adult |
| `userDeniz16` | display "Deniz", `isMinor: true` |
| `challengeMoveWeek` | Par Challenge, "Move Week", 1–7 Dec, my score 0.82, par 39,300 steps, counted 32,200, daily limit 15,700 |
| `dayFuel` | 1,640 kcal; protein 82 g, carbs 180 g, fat 54 g; Lunch: Chicken salad 420 kcal (P38 C22 F18), Wholegrain bread 180 kcal (P8 C30 F3) |
| `weekTrack` | Mon–Sun steps 6,200 / 8,900 / 0 / 11,400 / 7,300 / 15,100 / 4,000 |
| `parHistory` | 4 weeks: 35,100 / 41,800 / 38,600 / 40,900 → par 39,300 |
| `sourceStates` | iOS connected (synced 10:42), Android partial (steps only), not connected |

---

## 3. Component specs (Phase 3 set)

The format below is: API, then **behaviour**, then **semantics**, then **golden cases** (each runs the full 8-variant matrix).

### 3.1 Shell

**LvTabScaffold** — `LvTabScaffold({required int index, required ValueChanged<int> onTap, required Widget body})`
- Wraps `NavigationBar` with 5 destinations: `tabHome`, `tabArena`, `tabTrack`, `tabFuel`, `tabProfile`. Arena shows an empty state until Phase 4.
- Selected: `brandPrimary` + filled icon + 2 px indicator. Unselected: `inkSecondary` + outline icon.
- Labels are always shown (`NavigationDestinationLabelBehavior.alwaysShow`). At scale 2.0 labels clamp to 1.3× (`MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)` on the bar only). iOS offers the long-press large-content viewer.
- **Semantics:** "Home, tab, 1 of 5, selected".
- **Golden:** `home_selected`, `fuel_selected`, `badge_3` (Profile with a count badge).

**LvTopBar** — `LvTopBar.large(title)`, `.inline(title, {actions})`, `.modal(title, {onCancel, primaryLabel, onPrimary})`
- At most 2 actions. Quick log `+` (`actionQuickLog`) on Home, Track and Fuel.
- **Golden:** `large`, `inline_two_actions`, `modal_disabled_primary`.

**LvStepHeader** — `LvStepHeader({required int step, required int total})`
- Text `stepOf(step, total)` plus a 4 px `brandPrimary` bar, never `par`.
- The bar is excluded from semantics; the text is read.
- **Golden:** `step_3_of_7`.

**LvSegmented<T>** — wraps `SegmentedButton<T>`, 2–3 segments, each at least 44 tall. Stacks vertically when `textScaler.scale(14) > 26`.
- **Golden:** `two_segments`, `stacked_at_2x`.

### 3.2 Actions

**LvButton** — `LvButton.primary|tonal|outline|text|destructive({required String label, VoidCallback? onPressed, String? disabledReason, bool loading=false, bool fullWidth=false, IconData? icon})`
- **Assert in debug:** `onPressed == null` requires `disabledReason != null`. The reason renders under the button in `footnote`/`inkSecondary` and is part of the button's semantics hint.
- **Loading:** a 20 px spinner replaces the label at the same width, and semantics reads "{label}, in progress".
- Height 48, min width 88, padding 16, radius `md`. Focus ring 2 px `focus` with a 2 px offset (`FocusableActionDetector`).
- **Golden:** `primary`, `tonal`, `outline`, `text`, `destructive`, `disabled_with_reason`, `loading`, `focused`, `full_width_long_label` (TR: "Verilerimi önce dışa aktar").

**LvButtonPair** — `LvButtonPair({required LvButton primary, LvButton? secondary})`
- Primary at the end, secondary at the start.
- Stacks (primary on top, full width) when the two labels don't fit on one line or the text scale is above 1.35.
- Destructive primary never gets `autofocus`.
- **Golden:** `pair_inline`, `pair_stacked_2x`, `pair_destructive`.

**LvIconButton** — 44 × 44, required `semanticLabel`, tooltip equals the label.

### 3.3 Inputs

**LvTextField** — `LvTextField({required String label, String? helper, String? error, TextInputType? type, int? maxLength})`
- Label above, never inside. Border 1 px `lineStrong`; focused 2 px `focus`; error 2 px `error` with an icon and message below.
- `error` is announced through `SemanticsService.announce` on change.
- **Golden:** `empty`, `filled`, `focused`, `error`, `helper_and_counter`.

**LvMonthYearPicker** — `LvMonthYearPicker({required ValueChanged<YearMonth?> onChanged, required YearMonth min, required YearMonth max})`
- Two `DropdownMenu`s (month, year) with **no initial value**. Month names come from the locale (`DateFormat.MMMM(locale)`).
- Order follows the locale: month before year in EN/TR; the order comes from `DateFormat.yM` pattern detection.
- Range: max = current month; min = 120 years ago. The range doesn't hint at 16. The year list descends from the current year.
- The screen's Continue button is disabled with `ageGateChooseBoth` until both are set.
- **Golden:** `unset`, `month_only`, `both_set`.
- **Unit test:** no default is ever preselected, even after the app restarts (state isn't persisted before submit).

**LvChipSelect<T>** — single or multi select. Selected = `primaryContainer` + check icon. Uses `Wrap` and never scrolls horizontally.
- **Semantics:** "{label}, selected, 2 of 9".
- **Golden:** `multi_two_selected`, `wrap_2x`.

**LvToggleRow** — `LvToggleRow({required String title, String? subtitle, required bool value, ValueChanged<bool>? onChanged, String? lockedReason})`
- The whole row is the target. The title is at the start, the switch at the end.
- Off track `lineStrong`; on track `brandPrimary`.
- With `lockedReason`, it renders as `LvLockedRow` instead.
- **Golden:** `off`, `on`, `with_subtitle_2x`.

**LvLockedRow** — lock icon, title, `lockedNotAvailable`. No tap handler.
- **Semantics:** "{title}, unavailable. Not available on your account."
- **Golden:** `locked`.

**LvStepper** — `LvStepper({required num value, required num step, num? min, num? max, required String unitLabel})`
- Long-press repeats every 120 ms. Announces the new value.
- **Golden:** `mid`, `at_min_disabled_minus`.

**LvDateField**, **LvMeasureField** (duration / distance / energy / grams)
- Locale decimal separator via `NumberFormat.decimalPattern(locale)`. Units from settings.
- Validation errors use `LvTextField.error`.
- **Golden:** `distance_tr_comma` (TR shows "5,2 km"), `duration_hm`, `backdate_hint`.

**LvSearchField** — leading search icon, clear button, 250 ms debounce, `TextInputAction.search`.
- **Golden:** `empty`, `typing`.

### 3.4 Containers and feedback

| Widget | API | Golden cases |
|---|---|---|
| **LvCard** | `LvCard({child, onTap, semanticLabel})`; with `onTap`, one merged semantics node + trailing chevron (mirrors) | `static`, `tappable` |
| **LvSection** | `LvSection({title, actionLabel, onAction, children})` | `with_action` |
| **LvListRow** | `LvListRow({title, subtitle, leading, trailing, onTap, destructiveText=false})` | `chevron`, `value`, `destructive_text`, `long_title_2x` |
| **LvSheet** | `showLvSheet(context, {title, child, footer})`; `surfaceRaised`, `scrim`, `lg` top radius, Close button in semantics | `medium`, `large` |
| **LvDialog** | `showLvDialog(context, {title, body, primary, secondary})`; max 2 actions | `neutral`, `destructive` |
| **LvBanner** | `LvBanner.info|offline|error({message, actionLabel, onAction})`; live region polite | `offline`, `error_retry`, `queued` |
| **LvSnackbar** | `showLvSnackbar(context, message, {undo})`; ≥ 4 s, paused on focus | `saved_offline`, `deleted_undo` |
| **LvTimeline** | `LvTimeline(steps: [LvTimelineStep(title, body)])` | `deletion_3_steps` |
| **LvSkeleton** | `LvSkeleton.rows(n)`, `.card()`; appears after 300 ms; static with disabled animations; single "Loading" label | `rows_3`, `card` (static frame) |
| **LvEmptyState** | `LvEmptyState({icon, title, body, actionLabel, onAction})` | `track_empty`, `fuel_empty`, `history_empty` |
| **LvNeutralNotice** | `LvNeutralNotice({icon, title, body, primary, secondary, legalDocument})`; with `legalDocument`, renders the approved text verbatim in a scrollable region | `under16`, `region_unavailable`, `update_required`, `guardian_with_legal_doc` |
| **LvFullScreenError** | `LvFullScreenError({onRetry, errorCode})` | `default` |

### 3.5 Home pieces

- **LvChallengeCard** (read-only, flag `arena_cards`) — `LvChallengeCard({modeLabel, title, crewName, score, daysLeft, state})`
  - Uses `LvParBar.sm`.
  - **Semantics:** "{mode}, {title}, {score} percent of your par, {daysLeft} days left".
  - **Golden:** `behind_82`, `on_par_100`, `hold`.
- **LvInvitationCard** (flag `arena_cards`) — buttons `actionNotNow` (text) and `inviteJoin` (primary). No countdown.
  - **Golden:** `default`, `stacked_2x`.
- **LvFuelSummaryCard** — `LvPrivacyLine` + energy + `LvMacroLegend`. **No target line for minors.** For adults only when S-431 is on: `fuelDailyReference(kcal)` as plain text.
  - **Golden:** `adult_no_target`, `adult_reference_on`, `minor`.
- **LvWeekSummary.compact** — see §3.6.

### 3.6 Track pieces

**LvParBar** — `LvParBar({required double value, required ParState state, ParBarSize size = ParBarSize.sm})`
- `value` is clamped to [0, 1] for drawing. **The fill never goes past the par line**; the 110 % arm shows only in text (DD-029).
- `CustomPainter`:
  - Track `surfaceSunken`; fill from the start edge.
  - Par line `par`, 2 px (`sm`) or 3 px (`lg`), extending 5 / 6 px past the track at the end edge.
  - `hold`: 45° hatch.
- First-build fill uses `SpringSimulation(SpringDescription.withDampingRatio(mass:1, stiffness:180, ratio:1.0), 0, value, 0)`. The line brightens once over 300 ms on reaching 1.0. With disabled animations, both are instant.
- `ExcludeSemantics` when inside a row; standalone it is `Semantics(value: "{n} percent of par")`.
- **Golden:** `zero`, `behind_82`, `on_par_100`, `hold_40`, `over_112_clamped` (draws exactly like 100), `lg_behind`.
- **Unit test:** the painter's fill rect `right <= parLineX` for any value > 1.

**LvWeekSummary** — `LvWeekSummary({required List<DayValue> days, required String unit, bool compact=false})`
- 7 columns; ~~week start from `MaterialLocalizations.firstDayOfWeekIndex`~~ **week = the server's ISO week, Mon–Sun, in every locale (superseded 2026-11-28)**; RTL mirrors the column order visually. Bars are `inkSecondary`, never `par` or green. Zero days show a 2 px stub.
- **Semantics:** one node per day, "Tuesday, 8,900 steps", plus a total.
- **Golden:** `week_steps`, `all_zero`, `tr_monday_start`, ~~`ar_saturday_start`~~ → **`ar_iso_monday_mirrored`** (ar_SA: Monday is the rightmost column, Sunday the leftmost; superseded 2026-11-28).

**LvActivityRow** — `LvActivityRow({sport, title, source, time, value, countedIn, mergedNote})`
- Source badge text: `sourceAppleHealth`, `sourceHealthConnect`, `sourceManual`.
- Queued items show a clock icon and `syncWaiting`.
- **Golden:** `manual`, `health_merged`, `queued`, `long_title_2x`.

**LvSourceStatusRow** — status text is neutral (`inkSecondary`); "not connected" is never `error`. Sync failure uses `LvBanner.error` above the list, not row colour.
- **Golden:** `ios_connected`, `android_partial`, `not_connected`.

**LvCalendar** — ~~locale week start~~ ISO Monday start in every locale (2026-11-28), neutral dots only.
- **Golden:** `month_dots`, `ar`.

**LvParHistoryChart** — `LvParHistoryChart({required List<double> weeks, required double par, required String unit})`
- 4 neutral columns and a par line (`par`, 2 px) across at the par value, labelled `parLabel`. The floor note is `parFloorNote`.
- Ships with `LvDataTable` as the screen-reader alternative: the chart is excluded and the table is read.
- **Golden:** `four_weeks`, `with_floor_note`.

**LvPermissionPrimer** — `LvPermissionPrimer({icon, title, reads, never, footnote, onContinue, onNotNow})`
- `reads` rows use a check icon; `never` rows use a minus icon in `inkSecondary`.
- Both buttons have equal size and weight; "Not now" is a full-width text button.
- **Golden:** `health_ios`, `health_android`, `camera`, `notifications`.

### 3.7 Fuel pieces

Everything here runs the colour-rule probe from §2.3 (7).

| Widget | Notes | Golden cases |
|---|---|---|
| **LvPrivacyLine** | lock icon + `fuelPrivacyLine` | `default` |
| **LvFuelDayHeader** | Date switcher (`MaterialLocalizations` date), energy `numeric.row`, legend | `today`, `yesterday_ar` |
| **LvMacroLegend** | Square plus **mandatory** label `macroProtein(g)` etc. | `three`, `wrap_2x` |
| **LvMacroSplitBar** | Full width, segments by grams, 2 px gaps, no end line; `ExcludeSemantics` (the legend carries the values) | `split`, `zero_day` (track only) |
| **LvMealSection** | Title + entries + `fuelAdd` | `lunch_two`, `empty_meal` |
| **LvFoodEntryRow** | Swipe Edit/Delete + "…" menu alternative; delete → snackbar with Undo | `default`, `long_name_2x` |
| **LvFoodSearchResult** | Source tag `foodSourceYours` / `foodSourceDatabase` | `yours`, `database` |
| **LvPortionSheet** | Unit chips + stepper + live legend + `fuelAddTo(meal)` | `grams`, `serving` |
| **LvBarcodeViewfinder** | Fixed frame, 40 % scrim, torch, `scanEnterManually`; offline → `scanLookupQueued` | `default`, `offline` |
| **LvTargetDisplay** | Adults only, opt-in. Text `fuelDailyReference(kcal)`. **No remaining/over text, bar or colour change.** Not built at all when `isMinor`. | `reference_on` |

**Unit test (minor):** with `userDeniz16`, the widget tree from S-400, S-430 and S-431 contains no `LvTargetDisplay`, and the S-431 route returns the not-available screen.

### 3.8 Profile pieces

| Widget | Golden cases |
|---|---|
| **LvStatTile** (stacks at > 1.35) | `three_tiles`, `stacked_2x` |
| **LvXpLedgerRow** (activity only) | `default` |
| **LvBadge** (earned / unearned outline; no amber, no crew colours) | `earned`, `unearned` |

---

## 4. Screen specs (Phase 3)

Every screen has goldens: `default` plus each state marked in SCREEN_INVENTORY (`empty`, `loading`, `offline`, `error`), in the screen matrix (§2.1). Keys are ARB keys from [l10n/app_en.arb](l10n/app_en.arb).

### 4.1 Onboarding (flow order: S-001 → S-002 → S-010 → S-011 → [S-012 | S-013] → S-014 → S-015 → S-016 → S-017 → S-018 → [S-019 flag] → Home)

The age gate comes **before** the account is created: the API needs `birth_year_month` on first sign-in (openapi `/auth/{provider}`). The order is therefore welcome → method → region → age gate → provider sign-in call. If the provider returns an existing account, S-010/011 are skipped.

| ID | Widgets | Keys | Special cases / golden states |
|---|---|---|---|
| S-001 | `LvNeutralNotice` layout, 3 `LvCard`, `LvButton.primary`, `.text` | `welcomeTitle`, `welcomeCard1Title`…`welcomeCard3Body`, `welcomeStart`, `welcomeSignIn` | No logo; the title has no app name (D-032). States: `default`, `offline` |
| S-002 | 2 × provider buttons (Apple button per Apple HIG, system style; Google per Google branding guidelines) + legal links | `signInTitle`, `signInApple`, `signInGoogle`, `signInLegal` | No email option (D-054). On Android, Apple uses the web flow. States: `default`, `loading`, `error` (`signInFailed`) |
| S-004 | `LvTimeline`, `LvButtonPair` | `restoreTitle`, `restoreBody(date)`, `restoreConfirm`, `restoreContinueDeletion` | Shown when the API reports a pending deletion |
| S-010 | `LvListRow` radio list | `regionTitle`, `regionBody` | Not launched → S-903 |
| S-011 | `LvMonthYearPicker`, `LvButton` | `ageGateTitle`, `ageGateBody`, `ageGateChooseBoth`, `actionContinue` | No default value. 403 `age_gate_failed` → S-012. Golden: `unset`, `set` |
| S-012 | `LvNeutralNotice` | `under16Title`, `under16Body` | Nothing stored; Back returns to Welcome |
| S-013 | `LvNeutralNotice(legalDocument: guardianNotice)` | `guardianTitle`, `actionLearnMore`, `actionBack` | **Body = counsel-approved guardian notice, verbatim** (D-054). No data collection. Golden uses a lorem stand-in clearly marked "LEGAL TEXT" |
| S-014 | Summary card (legal doc excerpt) + `LvToggleRow` × 5 + "Read full notice" | `consentTitle`, `consentReadFull`, `consentPurpose*`, `actionContinue`, `consentFooter` | All toggles off. Purpose labels must match the approved notice; if they differ, the notice wording wins. The toggle titles are UI labels and need counsel to confirm they match (flagged). Golden: `all_off`, `two_on`, `minor` |
| S-015 | `LvTextField` (name), `LvChipSelect` (units, digits) | `aboutTitle`, `aboutName`, `aboutNameHelp`, `aboutUnits*`, `aboutDigits*` | No weight, height or body goal fields |
| S-016 | `LvChipSelect` multi | `activitiesTitle`, `activitiesBody`, `sport*` | Skippable |
| S-017 | `LvPermissionPrimer` → S-331 flow | `healthPrimer*` | Skip has equal weight |
| S-018 | `LvSheet` + `LvParBar` example + 3 numbered steps | `parIntro*` | Copy from PAR_EXPLAINER_COPY §3.1–3.2 |
| S-019 | Flag `crews` | — | Phase 4 |

### 4.2 Home

| ID | Widgets | Keys | Golden states |
|---|---|---|---|
| S-100 | `LvTopBar.large`, `LvSection`s: Challenges (`LvChallengeCard`, `LvInvitationCard`, flagged), This week (`LvWeekSummary.compact`), Fuel (`LvFuelSummaryCard`) | `homeTitle`, `homeSection*`, `homeEmpty*` | `default`, `empty` (new user: "Log your first activity"), `loading`, `offline`, `error`, `minor` |
| S-110 | `LvListRow` list | `notificationsTitle`, `notificationsEmpty*` | `default`, `empty` |
| S-120 | `LvSheet` with 2 `LvCard`s | `quickLogTitle`, `quickLogActivity`, `quickLogFood` | `default`, `offline` |

### 4.3 Track

| ID | Widgets | Keys | Golden states |
|---|---|---|---|
| S-300 | `LvWeekSummary`, recent `LvActivityRow`s, `LvSourceStatusRow`, "My pars" row | `trackTitle`, `trackSection*`, `trackEmpty*` | all 4 + default |
| S-310 | `LvChipSelect` (family), `LvMeasureField`s, `LvDateField`, `LvButton` | `logTitle`, `logFamily`, `logDuration`, `logDistance`, `logSessions`, `logDate`, `logBackdateHint(hours)`, `logSave`, `logSavedOffline` | `default`, `validation_error`, `offline_saved` |
| S-311 | Detail + "Counted in" rows | `activityCountedIn(count)`, `activityMerged`, `source*` | `manual`, `merged` |
| S-312 | `LvDialog.destructive` | `deleteActivityTitle`, `deleteActivityBody(count)`, `actionDelete`, `actionCancel` | `zero_challenges`, `two_challenges` |
| S-320 | `LvSegmented` (List / Calendar), rows, `LvCalendar` | `historyTitle`, `historyList`, `historyCalendar`, `historyEmpty*` | `list`, `calendar`, `empty` |
| S-330 | `LvSourceStatusRow` list + manual | `sourcesTitle`, `source*` | `ios`, `android_partial`, `sync_error` |
| S-331 | `LvPermissionPrimer` | `healthPrimer*` | `ios`, `android` |
| S-332 | `LvNeutralNotice` (+ grants list on Android) | `healthResultIos*`, `healthResultAndroid*` | `ios` (no denial claim), `android_partial` |
| S-333 | `LvNeutralNotice` | `healthNoData*` | `default` |
| S-334 | `LvDialog` with radio | `disconnectTitle`, `disconnectKeep`, `disconnectDelete`, `disconnectConfirm`, `disconnectHowToRemove*` | `keep_selected` (neutral button), `delete_selected` (destructive button) |
| S-335 | `LvNeutralNotice` | `hcUnavailable*` | Android only |
| S-336 | `LvPermissionPrimer` content + link | `hcRationale*` | Android only; opened by Health Connect's intent |
| S-340 | `LvListRow` per unit + comeback chip | `myParsTitle`, `myParsNextUpdate(date)`, `myParsEmpty*` | `default`, `empty` |
| S-341 | `LvParHistoryChart` + `LvDataTable` | `parBreakdown*` | `default`, `floor_note` |

### 4.4 Fuel

| ID | Widgets | Keys | Golden states |
|---|---|---|---|
| S-400 | `LvFuelDayHeader`, `LvMacroSplitBar` (opt.), `LvMealSection` × 4, `LvPrivacyLine` | `fuelTitle`, `meal*`, `fuelEmpty*`, `fuelSplitNote` | `default`, `empty`, `loading`, `offline` (queued), `error`, `minor`, `adult_reference_on` |
| S-401 | entries + actions | `meal*`, `mealSaveAs`, `mealCopyTo` | `default`, `empty` |
| S-410 | `LvSearchField`, recents, results | `foodSearch*` | `recents`, `results`, `no_results` (→ create), `offline_recents_only` |
| S-411 | `LvBarcodeViewfinder` | `scan*` | `default`, `offline` |
| S-412 | `LvPortionSheet` | `portion*` | `grams`, `serving` |
| S-413 | `LvPermissionPrimer` | `cameraPrimer*` | `default` |
| S-414 | `LvNeutralNotice` | `barcodeNotFound*` | `default` |
| S-420 | list | `myFoods*` | `default`, `empty` |
| S-421 | `LvTextField`, `LvMeasureField` × 4 | `createFood*` | `default`, `error` |
| S-422 | list | `savedMeals*` | `default`, `empty` |
| S-430 | `LvCalendar` (dots), weekly averages as text | `fuelHistory*` | `default`, `empty` |
| S-431 | `LvToggleRow` (off), `LvMeasureField` with min bound, preview | `fuelReference*` | `off`, `on`, `below_minimum` (neutral helper). **Minor → not-available screen** |

**S-431 flag (D-059):** the `fuel_reference` flag stays **OFF** until a health-safety review sets the minimum. While it is off, the entry point isn't rendered for anyone.

**S-431 minimum bound:** the value comes from E/C (RK-026) through remote config. The UI shows `fuelReferenceMinimum(kcal)` in neutral helper text, never in error red, unless the field is actually invalid.

### 4.5 Profile, settings, export and deletion

| ID | Widgets | Keys | Golden states |
|---|---|---|---|
| S-500 | `LvStatTile` × 3, recent `LvBadge`s, settings rows | `profileTitle`, `profileStats*`, `profileBadges`, `profileSettings` | `default`, `empty`, `minor` |
| S-510 | tiles + `LvXpLedgerRow` list | `statsEmpty`, `xpEntry(xp, reason)` | `default`, `empty` |
| S-511 | badge grid | `badge*` | `default`, `minor` (no nutrition badges) |
| S-520 | index rows | `settings*` | `default` (no subscription row) |
| S-521 | toggles + locked rows | `privacy*` | `adult`, `minor` |
| S-522 | consent rows (purpose, version, date) + revoke | `consents*`, `revoke*` | `default`, `revoke_dialog` |
| S-523 | blocked / reports (empty in Phase 3) | `safety*` | `empty` |
| S-524 | toggles + quiet hours | `notifSettings*` | `adult`, `minor_fixed_quiet_hours` |
| S-525 | radio lists | `locale*` | `default` |
| S-526 | link rows | `help*` | `default` |
| S-530 | rows: sign-in methods, export, sign out, delete (destructive text) | `account*` | `default`, `two_providers` |
| S-535 | `LvNeutralNotice` + state | `export*` | `idle`, `pending`, `ready` (link expires in 7 days), `expired` |
| S-531 | `LvTimeline` + export text button | `deleteWhat*` | `default` |
| S-532 | per-crew radio | — (Phase 4 copy) | flag `crews` (Phase 4); skipped when off |
| S-533 | provider re-auth buttons | `deleteReauth*` | `apple`, `google`, `both_linked` |
| S-534 | `LvDialog.destructive` | `deleteConfirm*` | `default` (never autofocused) |
| S-536 | `LvNeutralNotice` | `deleteDone(date)`, `signedOut*` | `deleted`, `signed_out` |

**Deletion flow test (integration):**
1. Profile → Settings → Account → Delete account is **≤ 3 taps** from Profile.
2. The flow then runs S-531 → [S-532] → S-533 → S-534 → S-536.
3. The `purge_after` date from the API is shown with `DateFormat.yMMMd(locale)`.
4. No screen in the flow uses `error` except the S-534 button and the S-530 row text.

### 4.6 Global

| ID | Keys | Golden states |
|---|---|---|
| S-900 | `offlineBanner` | in Home, in Fuel |
| S-901 | `errorTitle`, `errorBody`, `actionRetry`, `errorGetHelp`, `errorCode(code)` | `default` |
| S-902 | `updateRequired*` | `default` |
| S-903 | `regionUnavailable*` | `default` |
| S-904 | `notifPrimer*` | Phase 3 builds it; it is triggered after the first challenge join, which happens in Phase 4 |

---

## 5. Golden budget

The per-widget case lists in §3 total ~110 component cases (× 8 = ~880 images). The ~95 screen-state cases × 10 come to ~950 images, ~1,830 in all. To keep CI fast:
- **Required on every PR:** light/en/1.0, dark/ar/2.0 and tr/light/1.0. This set covers theme, direction, scale and length.
- **Nightly:** the full matrix.
- **Platform:** goldens are rendered on one pinned platform image, e.g. Linux CI, to avoid font-rasterisation diffs. macOS local runs use `--update-goldens` only on the same image.

## 6. Review checklist for Engineering's screens (Brand uses this on each report)

1. Only semantic tokens: no raw hex or `Colors.*` in feature code. Grep for `Color(0x` and `Colors.` outside `design_system/`.
2. Only `Lv*` widgets for the patterns above. No ad-hoc buttons or cards.
3. All strings come from ARB, with no string concatenation for sentences or numbers (ICU placeholders only).
4. Directional APIs only (the §1 lint passes).
5. The required golden set is green, and the §2.3 assertions pass.
6. Fuel: the colour probe passes; no target UI for minors; `LvPrivacyLine` is on every Fuel screen.
7. Par bar never exceeds the line. Amber is used only by `LvParBar`, `LvParHistoryChart` and the starter/comeback chip.
8. Disabled buttons always have a visible reason.
9. Consent toggles are off by default; legal text is loaded verbatim from the versioned document.
10. Deletion is ≤ 3 taps from Profile; no guilt or retention copy; the date is shown.
11. Manual checks on a device: VoiceOver and TalkBack pass on S-011, S-014, S-100, S-400, S-534; Dynamic Type AX5 on S-100 and S-400.

Each finding goes to Engineering through governance as a list with severity (blocker / fix before release / polish) and the screen ID.
