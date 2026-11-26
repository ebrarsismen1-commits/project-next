# LEVEL Design System — v1 (Phase 2 draft)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · Phase 2 deliverable (D-047). Governance reviews and approves it.
- **Date:** 2026-11-26
- **Built on:** D-036 (LEVEL; KIT colours only for Crews), D-043 (macro palette, optional adult Fuel target, no Crew chat, 30-day deletion, guardian placeholder), D-017, D-008, D-019, D-021, D-025, D-027, D-032, D-034, D-035, D-037, D-038, D-041, D-042
- **Source files:** tokens [tokens/level.tokens.json](tokens/level.tokens.json) · token guide [DESIGN_TOKENS.md](DESIGN_TOKENS.md) · screens [SCREEN_INVENTORY.md](SCREEN_INVENTORY.md) · flows [UX_ARCHITECTURE.md](UX_ARCHITECTURE.md) · earlier sketches [b2/components.html](b2/components.html)
- **Screen coverage:** [SCREEN_COMPONENT_MAP.md](SCREEN_COMPONENT_MAP.md) maps all 95 v1 screens to the templates and components below.
- **Visual reference:** [system/design-system.html](system/design-system.html) is a component board plus key screens, switchable between light/dark and LTR/RTL.
- **Name-independent (D-032):** there are no logo, wordmark, app-icon, splash or brand-name slots. Where copy needs the name, it uses the text placeholder `{app_name}`, which is never rendered as a graphic.
- **No spend:** only OFL fonts (IBM Plex Sans, Sans Arabic, Mono). Icons are proposed from **Material Symbols (Apache 2.0)**, which ship with Flutter. No paid assets.

---

## 0. How to read this

Every component entry covers:
- **Anatomy.**
- **Variants.**
- **States.**
- **Tokens:** semantic roles only, never primitives.
- **A11y:** accessibility rules.
- **RTL.**
- **16–17:** differences for 16–17-year-olds, where any apply.
- **Flutter:** a proposed widget name. B4 and Engineering own the code.

Names use the prefix `Lv` (LEVEL). Engineering may rename them in code.

### 0.1 System rules
1. **One accent.** `accent.par` (amber) appears only as the par line or the par marker chip. Never as decoration, text on light, a warning, or in Fuel.
2. **Behind is neutral.** Nothing about activity, food or ranking uses red, amber or green to judge. `state.error` is only for system faults (sync failed, invalid input).
3. **Nutrition is private and never competitive (D-017).** Fuel never uses brand green, par amber, ranks, or progress toward a goal. It uses the categorical macro palette (protein blue, carbs teal, fat plum), always with text labels.
4. **Crew colours mean identity, never status (D-036).** The KIT palette appears only on the crew crest, avatar ring and crew chip, and always next to the crew name or initials.
5. **Colour never carries meaning alone.** Every state also has text and/or an icon or pattern (WCAG 1.4.1).
6. **No dark patterns.** No preselected consents, confirmshaming, fake urgency, streak-loss threats, hidden deletion or paywalls (D-021).
7. **Logical layout only.** Use start/end, never left/right. Each component is specified once and mirrors automatically.
8. **Minors (D-027, R-MIN-*).** Anything unavailable on a 16–17 account is either not rendered or shown as `LvLockedRow` with the text "Not available on your account". The UI never refers to age.

---

## 1. Foundations (summary; values live in the tokens)

| Area | Rule |
|---|---|
| Colour | Semantic roles `color.light.*` / `color.dark.*` (DESIGN_TOKENS §2). Added in this draft: `scrim`, `skeleton`, `skeletonHighlight` (§1.1). |
| Type | Plex Sans (Latin); Plex Sans Arabic (Arabic: +1 pt, taller line height); Plex Mono for numbers in Latin locales. Scale from display to caption (DESIGN_TOKENS §3). |
| Space | 4-pt scale. Screen gutter 16, card padding 16, row vertical padding 12, between sections 24. |
| Shape | Squared. Radius `md 6` for cards and buttons, `lg 10` for sheet top corners, `sm 4` for chips, `xs 2` for bar ends, `pill` for avatars only. |
| Elevation | Light: shadows 0/1/2. Dark: surface tint steps, no shadows. |
| Motion | 120/200/300 ms. The par fill uses a critically damped spring and never overshoots. Reduce Motion means instant state changes. |
| Targets | Minimum 44 × 44 pt (iOS) / 48 × 48 dp (Android). The visual may be smaller; the hit area may not. |
| Layout | Compact (< 600): one column, gutter 16. Medium (≥ 600): content max 600, centred. Expanded (≥ 840): two panes in Arena (list + detail) and Fuel (day + search). v1 is phone-first; tablet works but is not optimised. |

### 1.1 Tokens added in this draft (also written to `level.tokens.json`)

| Role | Light | Dark | Use |
|---|---|---|---|
| `scrim` | `#0F1A16` at 40 % | `#000000` at 60 % | Behind sheets and dialogs |
| `skeleton` | `#ECEAE2` (= `surfaceSunken`) | `#182A23` | Loading placeholders |
| `skeletonHighlight` | `#F6F5F0` | `#1F342C` | Shimmer peak; off under Reduce Motion |

Skeletons are decorative and have no contrast requirement. Measured skeleton/surface is 1.20:1 light and 1.12:1 dark: deliberately quiet, and each skeleton region carries a single "Loading" semantics label.

---

## 2. App shell and navigation

### LvTabBar
- **Anatomy:** 5 items (Home · Arena · Track · Fuel · Profile), each with an icon and a label. Labels are always visible.
- **States:**
  - Selected: `brand.primary` icon and label, filled icon variant, and a 2 px indicator above the icon.
  - Unselected: `ink.secondary`, outline icon.
  - Badge: a count on `surfaceSunken` with `ink.primary` text. Never red.
- **A11y:** tab semantics ("Arena, tab, 2 of 5, selected"). At accessibility text sizes labels stay on one line with an ellipsis, and a long-press shows a large label (iOS large-content viewer).
- **RTL:** item order mirrors (Home sits at the right edge).
- **Flutter:** `NavigationBar` themed through `LevelColors`.

### LvTopBar
- **Variants:**
  - `large`: tab roots; title1 that collapses to an inline title on scroll.
  - `inline`: pushed screens; back, title and up to 2 actions.
  - `modal`: Cancel, title, and a primary text action.
- **Rules:**
  - No brand mark (D-032).
  - The quick-log action `+` (S-120) sits at the end of the Home, Track and Fuel bars.
  - The back chevron mirrors in RTL.
- **Flutter:** `SliverAppBar.large` / `AppBar`.

### LvSegmented
- 2–3 segments: Arena (Challenges / Crews), History (List / Calendar).
- Selected segment: `surface` with `ink.primary` at weight 600. Track: `surfaceSunken`. Border: `line.default`.
- Each segment is at least 44 pt tall. Segments stack vertically above 200 % text size.
- **Flutter:** `SegmentedButton`.

### LvStepHeader
- Step indicator for onboarding, Join and Create flows: the text "Step 3 of 6" plus a thin `brand.primary` progress bar.
- The bar is not a par line and is never amber. The screen reader reads the text only.

---

## 3. Actions

### LvButton
| Variant | Fill / content | Use |
|---|---|---|
| `primary` | `brand.primary` / `brand.onPrimary` | The one main action per screen |
| `tonal` | `brand.primaryContainer` / `onPrimaryContainer` | Secondary positive actions |
| `outline` | `surface` + 1 px `line.strong` / `ink.primary` | Neutral alternatives |
| `text` | none / `brand.primary` | Low emphasis, "Cancel", "Not now" |
| `destructive` | `state.error` / `state.onError` | **Only** the final destructive action (S-534, S-312, S-334 with delete) |

- **States:**
  - Pressed: an 8 % `ink.primary` overlay (12 % in dark).
  - Focus: 2 px `focus` ring with a 2 px offset.
  - Loading: a spinner replaces the label at the same width; announced as "…, in progress".
  - Disabled: 38 % opacity, and **the reason is always shown next to the button** (e.g. "Pick at least 2 days"). A disabled button never appears without its reason.
- **Size:** height 48, minimum width 88, horizontal padding 16. Full width is available for sheet footers.
- **Label:** sentence case, starting with a verb ("Join challenge", "Delete account"). Never all caps (TR İ/ı).
- **Flutter:** `FilledButton`, `FilledButton.tonal`, `OutlinedButton`, `TextButton`. The destructive variant is a `FilledButton` with the `LevelColors.error` style.

### LvIconButton
- 44 × 44 target with a 24 px icon. Always has a semantics label and tooltip.

### LvButtonPair (sheet and dialog footers)
- The primary action is at the end; the secondary `text` action is at the start.
- When text is above 135 % or the labels don't fit, they stack with the primary on top at full width.
- In destructive pairs, "Cancel" is never visually weaker than a normal text button, and the destructive action is never focused or selected by default.

---

## 4. Inputs

| Component | Spec |
|---|---|
| **LvTextField** | The label always sits above the field; no placeholder-only labels. 1 px `line.strong` border (3.13:1). Focus: 2 px `focus`. Error: `state.error` border plus a message below with an icon. Helper text in `ink.secondary`. Height ≥ 48. |
| **LvCodeField** | Email code (S-003). 6 cells, one-time-code autofill (iOS `oneTimeCode`, Android autofill hints), paste supported. Digits stay LTR inside RTL. Resend has its wait time shown as text. |
| **LvSearchField** | Food search (S-410). Leading search icon, clear button; recents shown on focus; 250 ms debounce. |
| **LvChipSelect** | Single or multi select: sport families (S-016), units (S-241, S-412), report reasons (S-261). Selected chips use `brand.primaryContainer` **and** a check icon. Chips wrap; they never scroll horizontally at large text sizes. |
| **LvStepper** | `−` value `+` for portions and sessions. The value is in `numeric.inline`; long-press repeats; the new value is announced. |
| **LvToggle** | Off: track `line.strong`, thumb `surface`. On: track `brand.primary`. The label is at the start and the toggle at the end; the whole row is the target. **Consent toggles are always off by default** (S-014). |
| **LvMonthYearPicker** | Age gate (S-011). Two pickers with **no default value**. Continue stays disabled with the reason "Choose month and year" until both are set. |
| **LvDayPicker** | Seven weekday chips. Planned days (S-243): choose 2–7, with the live `LvDailyLimitNote` below. Pause days (S-224): calendar days, with the note "Your par shrinks to match". Week start follows the locale. |
| **LvDateField** | Activity date, with a backdating hint (R-ACT-3). |
| **LvMeasureField** | Duration, distance and count. Units come from settings; the decimal separator follows the locale (TR and most of the EU use a comma). |

---

## 5. Containers, lists, feedback

| Component | Spec |
|---|---|
| **LvCard** | `surface`, 1 px `line.default`, radius `md`, padding 16. Tappable cards have a trailing chevron (mirrors) and a single semantics node. |
| **LvSection** | Header (headline + optional trailing text action) and content, with 24 between sections. |
| **LvListRow** | Optional leading icon, title, subtitle, and a trailing value, chevron or toggle. Minimum height 56; grows with text. A destructive row ("Delete account") uses `state.error` text only in Settings → Account, never a red background. |
| **LvLockedRow** | 16–17 accounts: lock icon, label, "Not available on your account". Not interactive; announced as "unavailable". |
| **LvSheet** | Bottom sheet: `surfaceRaised`, top corners `lg`, grab handle, `scrim` behind, medium/large detents. Includes a Close button for VoiceOver and TalkBack. Never used for a final destructive confirmation. |
| **LvDialog** | Title, body, `LvButtonPair`. At most 2 actions. Used for leave, block and delete-activity confirmations. |
| **LvBanner** | Inline and non-blocking. `info` (`surfaceSunken` / `ink.primary`); `offline` (cloud-off icon + "Last updated 10:42"); `error` (`errorContainer` / `onErrorContainer`, system faults only). Polite live region. |
| **LvSnackbar** | Short confirmation ("Saved. It will sync when you're online"). Shown for at least 4 s, paused while focused, and never the only place where important information appears. Offers Undo where possible. |
| **LvTimeline** | Vertical steps with dates; used for the deletion timeline (S-531) and challenge lifecycle (S-223). |

---

## 6. Par and challenge components (Arena)

### LvParBar
- **Anatomy:**
  - Track: `surfaceSunken`.
  - Fill: from the start edge.
  - **Par line** at the end edge: `accent.par`, 2 px, extending 5 px beyond the track. On `lg` it is 3 px and extends 6 px.
- **Sizes:** `sm` 8 px (rows), `lg` 12 px (challenge header).
- **States:**
  - `onPar`: fill `state.onPar` reaching the line.
  - `behind`: fill `state.behind`.
  - `hold`: fill `state.hold` with a 45° hatch, so it is not colour-only.
  - Starter and comeback markers sit on the row, not on the bar.
- **Scale:** the par line is 100 %. In the **110 % E3 arm (D-041)** the fill stops at the line and the score text shows "110 %". The bar never extends beyond the par line, so the graphic never says "more is better" (P2).
- **Motion:** the fill uses `spring.parFill` on first appearance only. Reaching 100 % brightens the line once over 300 ms. Reduce Motion makes both instant.
- **A11y:** inside rows the bar is decorative and the row label carries the value ("Ana, 82 percent of par, 7,100 steps to par"). On its own it is a progress bar with value text.
- **RTL:** fills right → left, with the par line on the left.
- **Flutter:** `LvParBar(value: 0.82, state: ParState.behind, size: ParBarSize.sm)` using a `CustomPainter`.

### LvChallengeHeader (S-220)
- Mode label ("Par Challenge"); title; meta (dates · crew · days left).
- Score in `numeric.score` ("82 %") with "of your par".
- `LvParBar lg`.
- Label row: "You: 32,200 of 39,300 steps" at the start, "Par" at the end.
- Info line: "Today counts up to 15,700 steps".
- It shows only the user's own volumes, never other members' volumes.

### LvLeaderboardRow (S-221)
| State | Rank | Score text | Bar | Marker |
|---|---|---|---|---|
| On par | number | "100 %" | onPar, full | chip `on` "On par" (+ check icon) |
| Behind | number | "82 %" | behind | none; neutral by design |
| Starter | number | "64 %" | per value | chip `starter` "Starter par" |
| Comeback | number | "71 %" | per value | chip `starter` "Comeback par" |
| On hold | number | "40 %" | hatched | chip `hold` "On hold · 2 days" |
| Not ranked | "—" | "Not ranked yet" | none | footnote "Needs 1 active day" |
| You | number | as above | as above | 3 px `brand.primary` start border + "You" |
| Shared rank | same number | as above | as above | "Shared 1st" in the status line |

- **Anatomy:** rank (start), avatar, name plus a secondary line (sport and unit), score (end), full-width bar, status line.
- **Avatar:** the crew colour ring is shown only when a challenge mixes crews; otherwise it is neutral.
- **Dynamic Type:** above 135 % the score moves under the name. Names truncate before scores; scores never truncate.
- **16–17 (R-MIN-2):** others see only %, rank and outcome for a minor's row, with no sport or volume line. The minor sees their own full row.
- **Interaction:** a tap opens the `LvRowBreakdownSheet` (S-222): par, counted, daily limit, pause days, markers, rule version. "…" or long-press opens the member actions menu (S-260).

### LvDailyLimitNote
- "With 5 active days, up to **15,700 steps a day** count."
- Values always come from the engine; the UI never calculates caps.
- PAR_EXPLAINER_COPY §3.3a allows the line "At least 2 active days always count".

### Cards
- **LvChallengeCard:** mode, title, crew chip, `LvParBar sm` with your score, and days left.
- **LvInvitationCard:** inviter, crew, mode and dates, with "Join" (primary) and "Not now" (text). No countdowns or social pressure (R-INV-5).
- **LvModeCard (S-230):** radio card per mode with its one-line descriptor. Par Challenge's is "Everyone aims for 100 % of their own par." Limits are stated up front ("You can be in 3 challenges at a time").

### LvRuleSummary (S-223, S-245)
- Numbered plain-language rules.
- Pinned rule version ("Rules v1.2 · locked 3 Dec").
- Link to the "How par works" sheet (S-018).

### LvResultBoard (S-225)
- Final ranks. Co-winners share a rank (OD-04).
- A personal line: "You reached 92 % of your par".
- No "loser", "last place" or red. The only celebration is the par-line brightening; no confetti or haptic loops.

---

## 7. Crew components (Arena → Crews)

| Component | Spec |
|---|---|
| **LvCrewCrest** | Square, radius `md`, KIT colour (`crew.*`) with 2-letter initials in `onCrew`. Sizes 32 / 48 / 72. Always shown with the crew name. |
| **LvCrewCard** (S-250) | Crest, name, "6 of 10 members", active challenge line. No status colours. |
| **LvMemberRow** (S-251, S-255) | Avatar, name, role ("Admin"), trailing "…" opening S-260. Blocked members never appear. |
| **LvCrewEventItem** | System events only ("Deniz joined", "Challenge ends Sunday"). **No free-text chat (D-043).** Each event has a "…" menu with Report. |
| **LvInviteCode** (S-253) | Code in `numeric.row` (always LTR), Copy, Share (system share sheet), expiry date. |
| **LvCrestColourPicker** (S-252) | 6 KIT swatches as a radio group with names ("Violet", "Teal", …) and a check on the selected one. |

**16–17 (R-MIN-1/7):** no discovery; crews are joinable by invite only. Where creating or joining is restricted, the entry is an `LvLockedRow`.

### Moderation (S-260 – S-263)
- **Member actions menu:** Report · Block · Remove (admins only).
- **Report:** reason chips plus an optional note (≤ 500 characters). This note is the only free text in Crews; it goes only to moderation and is never shown to other members. The copy says "They won't know who reported them".
- **Block:** an `LvDialog` listing the effects ("You won't see each other's activity or rows"), with the secondary option "Also leave the crew".
- **Report sent:** what happens next, with a link to Settings → Safety (S-523).

---

## 8. Track components

| Component | Spec |
|---|---|
| **LvWeekSummary** (S-300) | 7 day columns (locale week start) with neutral `ink.secondary` bars, never amber or green, and totals per unit. The time axis runs from start to end, so it mirrors in RTL. |
| **LvActivityRow** | Sport icon, title, source badge ("Apple Health" / "Health Connect" / "Manual"), time, value in `numeric.inline`, and the line "Counted in 2 challenges". Merged duplicates say "Merged with a Health workout" and have an info button (RK-013). |
| **LvSourceStatusRow** (S-330) | Source, status text ("Connected · synced 10:42", "Not connected", "Partly connected: steps only") and an action. "Not connected" is neutral, not an error. |
| **LvCalendar** (S-320, S-430) | Month grid with the locale week start and neutral dots on days with entries. In Fuel history (S-430) it shows **dots only**, with no good/bad marks or colours. |
| **LvParHistoryChart** (S-341) | 4 neutral weekly columns with the par value marked by the par line. The floor note uses neutral wording ("Uses your longer history"). A data table is provided for screen readers. |

---

## 9. Fuel components (private; D-017, D-008, D-043)

Every Fuel screen shows **`LvPrivacyLine`**: a lock icon and "Only you can see Fuel". Fuel has no share actions, and Fuel data never appears on Arena, Crew, leaderboard or profile surfaces.

| Component | Spec |
|---|---|
| **LvFuelDayHeader** (S-400) | Date switcher (chevrons mirror); day totals with energy in `numeric.row` "1,640 kcal" and grams via `LvMacroLegend`. **No rings, progress bars or targets by default.** |
| **LvMacroLegend** | 8 px squares in `macro.protein/carbs/fat`, each with a mandatory text label and grams ("Protein 42 g"). |
| **LvMacroSplitBar** (optional) | Stacked bar of today's macro split by grams, with 2 px gaps on a `surfaceSunken` track. **It shows a split, not progress:** always full width, no end line, no target. |
| **LvMealSection** | Meal name (user-renamable), entries, and an inline "+ Add". Repeat foods take ≤ 3 taps (a hypothesis to test in E3). |
| **LvFoodEntryRow** | Name, portion, energy (end), macros line. Swipe actions Edit · Delete (with an Undo snackbar), plus a "…" menu as the accessible alternative. |
| **LvFoodSearchResult** | Name, brand, energy per serving, and a source tag ("Your food" / "Database"). Recents and favourites come first. |
| **LvPortionSheet** (S-412) | Unit chips, `LvStepper`, a live `LvMacroLegend` preview, and Add. |
| **LvBarcodeViewfinder** (S-411) | Full-bleed camera with a fixed frame and a 40 % scrim outside it, a torch toggle and "Enter manually". When offline it shows "Lookup queued". |
| **LvTargetDisplay** (S-431; adults only, opt-in, off by default) | When on: a neutral text line "Your daily reference: 2,100 kcal" next to the total. **No "remaining", "over" or "left" wording, no bar toward the target, and no colour change at any value.** The input enforces the minimum bound set by E/C (RK-026), with neutral helper text. Never rendered for 16–17 accounts. |

**16–17:** no targets anywhere, and no nutrition XP or badges. The S-431 entry is not rendered.

---

## 10. Profile components

| Component | Spec |
|---|---|
| **LvStatTile** | Label, value (`numeric.row`) and period. Activity only. Tiles stack above 135 % text. |
| **LvXpLedgerRow** (S-510) | "+20 XP · Joined Par Challenge" with a date. Personal, not ranked (D-040). Activity only. |
| **LvBadge** (S-511) | Line-icon emblem in `ink.primary` on `surfaceSunken`, with name and date earned. Unearned badges are an outline plus "How to earn". No amber or crew colours. Nutrition badges are hidden for 16–17. |

---

## 11. System states (every screen; UX_ARCHITECTURE §6)

| Component | Spec |
|---|---|
| **LvSkeleton** | Shapes match the final layout. Shown only after 300 ms, to avoid flashing. 1.2 s shimmer, static under Reduce Motion. One "Loading" announcement per region. |
| **LvEmptyState** | 48 px line icon in `ink.secondary`, a title, one sentence and one primary action. No illustrations of people or bodies. No guilt ("You haven't…"). |
| **LvInlineError** | `LvBanner error` with Retry. Cached content stays visible underneath. |
| **LvFullScreenError** (S-901) | Icon, "Something went wrong on our side", Retry and "Get help". An error code in `caption` for support. |
| **LvOfflineBanner** (S-900) | Global, below the top bar: "You're offline. Changes will sync later." Logging still works, and queued items show a clock icon with "Waiting to sync". |
| **LvNeutralNotice** (S-012, S-902, S-903, S-013) | Centred icon, title, body and an optional link. Neutral and never blaming. |

---

## 12. Screen templates

Each screen in [SCREEN_COMPONENT_MAP.md](SCREEN_COMPONENT_MAP.md) uses one of these.

| ID | Template | Layout |
|---|---|---|
| **T1** | Tab root | `LvTopBar large` + scrolling `LvSection`s + `LvTabBar` |
| **T2** | Detail | `LvTopBar inline` + header block + sections |
| **T3** | Form step | `LvStepHeader` + title2 + body + inputs + sticky primary button footer |
| **T4** | Sheet | `LvSheet` + title + content + optional `LvButtonPair` |
| **T5** | List | `LvTopBar` + optional `LvSearchField` / `LvSegmented` + rows + E/L/O/X states |
| **T6** | Permission primer | §13.1 |
| **T7** | Destructive flow | §13.2 |
| **T8** | Neutral notice / placeholder | §11, §13.3 |
| **T9** | Camera | `LvBarcodeViewfinder` full-bleed |
| **T10** | Dialog | `LvDialog` over the current screen |
| **T11** | Settings list | `LvTopBar inline` + grouped `LvListRow`s / `LvToggle`s / `LvLockedRow`s |

---

## 13. Required pattern screens (governance list)

### 13.1 Permission primers (T6): S-017, S-331, S-336, S-413, S-904
A primer appears **before** the system prompt, only in context and never at launch.

- **Anatomy:**
  1. 48 px line icon.
  2. A benefit title, e.g. "Count your workouts automatically".
  3. **What we read:** steps, workouts, active time, distance, each with a check icon.
  4. **What we never do:** "Never used for ads · Never sold · Never shown to your crew unless you choose", each with a minus icon in `ink.secondary` (not red).
  5. "You can change this anytime in Settings."
  6. `primary` "Continue", which opens the system prompt, and `text` "Not now". "Not now" is the same size as a normal text button, never shrunk or greyed.
- **After the system prompt:**
  - iOS (S-332): no claims about denial, because HealthKit does not reveal read denials. The copy says "If nothing shows up, check Health → Sharing".
  - Android: partial grants are listed exactly ("Steps ✓ · Workouts —").
- **Camera (S-413):** "Scan food barcodes. No photos are saved." "Enter manually" is always available.
- **Notifications (S-904):** shown after the first challenge join, followed by per-type toggles. For 16–17 accounts the fixed quiet hours (21:00–09:00) are stated as a plain fact.
- **Health Connect rationale (S-336):** the same purposes in plain language plus a link to the full privacy notice. It must open from Health Connect's permissions screen (required intent).
- **Purpose strings:** SCREEN_INVENTORY §3.

### 13.2 Deletion and destructive flows (T7): S-531 – S-536, S-004; and S-312, S-334, S-226, S-262
- **Account deletion** (≤ 3 taps from Profile; 30-day window per D-043):
  1. **S-531 What happens:** `LvTimeline`:
     - Today: account deactivated and you're signed out.
     - Up to day 30: sign in to restore.
     - Day 30: data permanently deleted, and your rows in past challenges become anonymous.
     Plus a note: "Apple Health / Health Connect data stays on your phone. Remove our access there too." "Export my data first" (S-535) is a text button, not a required step.
  2. **S-532 Crews you own** (only if any): per crew, radio options "Transfer to…" or "Close crew".
  3. **S-533 Re-authenticate:** Apple, Google or email code.
  4. **S-534 Confirm:**
     - Title: "Delete your account?"
     - Summary repeats the 30-day window.
     - `LvButtonPair`: destructive "Delete account" and text "Cancel".
     - No typing challenge, no retention offer, no guilt copy, no countdown.
  5. **S-536 Done:** "Your account will be deleted on 26 Dec. Sign in before then to restore it." No "We're sad to see you go".
- **Restore (S-004):** if a deleted account signs in within 30 days: "Restore account" (primary) or "Continue with deletion" (text).
- **Other destructive confirmations (`LvDialog`):**
  - Delete activity (S-312): states the effect ("It will be removed from 2 challenges").
  - Disconnect Health (S-334): radio options "Keep imported activities" or "Delete imported activities"; the button turns destructive only if delete is chosen.
  - Leave challenge (S-226): neutral ("Your row will show as Left").
  - Block (S-262).
- **Rule:** destructive red appears only on the final action button, never on explanation screens.

### 13.3 Guardian-consent placeholder (T8): S-013
D-043: this screen stays a placeholder until counsel answers RK-022.

- **Shipped behaviour:** a **blocking neutral notice**: "We need a parent or guardian's consent before you can continue." Actions are "Learn more" (help article) and "Back". There is **no mechanism to collect guardian data** until counsel defines the flow: no email field, no signature, nothing sent to the server.
- **Design-file marker:** in specs and on the board the screen carries a hatched `[counsel] placeholder` band, so nobody mistakes it for final. The band never ships.
- **Copy rules:** no age shaming and no workaround hints such as "ask an adult to sign up for you".
- **Which regions show it:** counsel decides per region; the design does not depend on the region.

### 13.4 Consent layer (S-014, S-522)
- Layered notice: a short summary card first, with "Read the full notice" opening the full document.
- Then separate `LvToggle`s, **all off**, one per API consent purpose: Fuel/sensitive data, Health steps, Health workouts, Health distance, Analytics. **No marketing toggle in v1**, and Crew sharing is consented per challenge (S-244). Both changed by D-058.
- Processing needed to run the account (sign-in, security) is described in text, not shown as a toggle that cannot be switched off.
- Continue works with any combination. Declining optional consents never blocks core use.
- S-522 lists each consent with its version and date, plus "Revoke". Revoking opens an `LvDialog` that offers to delete the affected data.

---

## 14. Accessibility (all components)

| Requirement | Rule |
|---|---|
| Contrast | Text ≥ 4.5:1; large text and UI/graphics ≥ 3:1. Pairs measured in DESIGN_TOKENS §2.2 and §14.1 below. |
| Text size | Support up to iOS AX5 and Android 200 %. No fixed-height text containers. Scores never truncate. Horizontal groups (button pairs, stat tiles, segmented controls) stack above 135 %. Tab labels stay. |
| Targets | 44 pt / 48 dp minimum, with at least 8 px between targets. |
| Screen readers | One semantics node per row or card, with a composed label (who, value, state). Decorative bars and crest colours are excluded. Reading order follows visual order in both directions. |
| Focus | Visible 2 px `focus` ring on every interactive element (keyboard, Switch Control, Full Keyboard Access). |
| Motion | Reduce Motion or "Remove animations" gives instant states: no shimmer, no par-line brighten. |
| Colour | Never the only signal: text on every chip, a hatch for on hold, icons on banners. |
| Language | ICU plurals for every count; locale-aware uppercase (TR İ/ı); Arabic uses Plex Sans Arabic and RTL; numerals follow the user's digit setting. |
| Time limits | None, except one-time codes, which have Resend and show their time as text. |

### 14.1 New pairs in this draft (measured 2026-11-26, WCAG 2.x script over `level.tokens.json`)

| Pair | Light | Dark | Needed |
|---|---|---|---|
| tab selected `brand.primary` / `surface` | 6.49 | 8.48 | 4.5 |
| tab unselected `ink.secondary` / `surface` | 7.27 | 7.38 | 4.5 |
| toggle off track `line.strong` / `surface` | 3.13 | 3.12 | 3.0 |
| selected chip `onPrimaryContainer` / `primaryContainer` | 8.56 | 8.27 | 4.5 |
| error banner `onErrorContainer` / `errorContainer` | 8.65 | 10.24 | 4.5 |
| sheet text `ink.primary` / `surfaceRaised` | 17.80 | 13.32 | 4.5 |
| sheet meta `ink.secondary` / `surfaceRaised` | 7.27 | 6.60 | 4.5 |
| segmented track text `ink.primary` / `surfaceSunken` | 14.78 | 16.04 | 4.5 |

Every pair passes. Disabled controls (38 % opacity) are exempt under WCAG 1.4.3, but they always come with a readable reason in `ink.secondary`.

---

## 15. RTL (Arabic) checklist
- Directional icons mirror: back, chevrons, send, progress arrows. These do not: clock, check, play, barcode, crew initials, and Latin codes or numbers.
- Par bars fill right → left with the par line on the left. Rank is at the start (right) and the score at the end (left).
- Codes, emails and invite codes are always LTR, isolated with Unicode isolates (U+2066 … U+2069).
- Arabic type: Plex Sans Arabic, no letter-spacing, no italics, line heights per the tokens.
- Numerals follow the user's setting: Western 0–9 or Eastern Arabic ٠–٩.
- **Numbers with units and percentages:**
  - Always produce them with the locale formatter (`NumberFormat.percentPattern`, `NumberFormat.decimalPattern`), never by string concatenation.
  - Render each as one isolated run.
  - Without this, "82 %" flips to "% 82" inside Arabic text. The board showed this bug and it is fixed with `unicode-bidi: isolate`; in Flutter, wrap the run in a `Directionality`/`Text` span or a bidi isolate.
- Week start comes from locale data (Saturday, Sunday or Monday) and is never hard-coded.
- All Arabic strings here are **placeholders** until a native copywriter writes them. Getting one is external work with a cost, so it has been escalated to the Founder.

---

## 16. Flutter mapping (proposal for B4 / Engineering)

> Phase 3: widget APIs, golden tests and copy keys are in [phase3/FLUTTER_COMPONENT_SPECS.md](phase3/FLUTTER_COMPONENT_SPECS.md) and [phase3/UX_COPY_PHASE3.md](phase3/UX_COPY_PHASE3.md).
- `ThemeData` from a `ColorScheme` built from the semantic roles, plus `ThemeExtension`s `LevelColors` (par, macro, crew, scrim, skeleton), `LevelNumerics` and `LevelSpace`.
- One widget per component. Each component gets golden tests for {light, dark} × {LTR en, RTL ar} × {text scale 1.0, 2.0}, which is 8 goldens.
- `EdgeInsetsDirectional` and `AlignmentDirectional` are used everywhere. A lint rule bans `EdgeInsets.only(left:/right:)` and `Alignment.centerLeft/Right`.
- Icons: Flutter's built-in Material Symbols (Apache 2.0). No paid icon sets.

## 17. Not in this system (v1)
- Logo, wordmark, app icon, and a splash screen with the name (D-032, until trademark clearance).
- Paywall and subscription components (D-021).
- Chat (D-043).
- Public discovery.
- Maps and GPS.
- Watch UI.
- Marketing site.
