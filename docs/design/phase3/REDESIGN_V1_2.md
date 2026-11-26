# Visual System v1.2 "Night track" — delta for all Phase 3 screens

- **Maintainer:** Brand & Product Design workstream
- **Status:** ✅ Direction approved (**D-064**). This delta is `Proposed` until governance confirms it. Engineering 2 implements it.
- **Date:** 2026-11-26
- **Tokens:** [../tokens/level.tokens.json](../tokens/level.tokens.json) **v1.2** (`$extensions.level.version = "1.2"`, `defaultMode = "dark"`). The v1.1 values are in git history.
- **Reference board:** [../system/directions-v1_2.html](../system/directions-v1_2.html), direction A (Home and Fuel).
- **Replaces:** the colour, surface and radius parts of [REDESIGN_V1_1.md](REDESIGN_V1_1.md). The v1.1 information architecture, copy keys, `LvParHero`, `LvWeekChart` behaviour, sport icons and acceptance list all **stay**. Only their look changes, as described here.
- **Unchanged rules:**
  - IBM Plex (D-036).
  - **Amber is the par signature only.**
  - **Volt never appears in Fuel.**
  - Fuel: no rings, goals, "remaining", brand colour as data, or error (D-017, D-049).
  - No logo (D-032).
  - Minors' rules.
  - The deletion and consent rules.

---

## 1. The system in one paragraph

**Dark is the default**: near-black surfaces, one vivid accent (**volt `#C6F432`**), very large confident numbers, and almost no boxes. Sections are separated by **space, hairline dividers and type scale**, not cards. Cards (raised surfaces) exist only where something is interactive as a unit, such as sheets, dialogs and inputs.

**Light mode is derived**: pure white with **ink `#0A0A0A` as the brand**. Volt appears only *on ink*: primary-button labels, the hero bar fill and the tab-pill icon. That's because volt on white fails contrast.

**Amber `#FFC233` glows** on dark and in the light hero (which is an ink block); elsewhere in light it is `#A87400`.

**Mode:** follow the system setting. If the system gives no preference, use dark. There is no in-app toggle in v1.

## 2. Colour roles (v1.2)

All values are in `level.tokens.json` → `color.dark.*` / `color.light.*`.

| Role | Dark (default) | Light | Use |
|---|---|---|---|
| `bg` | #0B0D0C | #FFFFFF | Screen background, also the "surface" of every ungrouped section |
| `surface` | #121513 | #FFFFFF | Rarely used; list groups have no fill |
| `surfaceRaised` | #1A1E1C | #FFFFFF (+ 1 px `line.default` border) | Sheets, dialogs, menus, banners |
| `surfaceSunken` | #151917 | #F2F3F4 | Inputs, icon tiles, tonal buttons, skeletons |
| `ink.primary / secondary / tertiary` | #F4F5F2 / #A3A9A4 / #8A918C | #0A0A0A / #5C5F66 / #686C73 | Text |
| `line.default` | #232825 | #E4E5E8 | Hairline dividers |
| `line.strong` | #666D68 | #80868D | Input and outline-button borders, toggle-off track |
| `brand.primary` | **#C6F432 volt** | **#0A0A0A ink** | Primary buttons, links, today's bar, selected chips, hero fill (dark) |
| `brand.onPrimary` | #0B0D0C | **#C6F432** (volt on ink) | Label on primary |
| `brand.primaryContainer / on…` | #26300F / #D9F77A | #F2F3F4 / #0A0A0A | Selected chip, avatar background |
| `action.neutral / onNeutral` | #F4F5F2 / #0B0D0C | #0A0A0A / #FFFFFF | **The primary action inside Fuel** (volt is banned there) |
| `action.tonal / onTonal` | #1F2421 / #F4F5F2 | #F2F3F4 / #0A0A0A | Secondary buttons |
| `accent.par` | #FFC233 (+ glow) | #A87400 | Par line, par marker |
| `accent.parContainer / on…` | #2E2610 / #FFD66B | #FFF1CC / #5C4000 | "Günlük par" chip, starter/comeback chip |
| `hero.surface` | #0B0D0C (no block) | **#0A0A0A ink block** | Home par hero |
| `hero.ink / inkMuted` | #F4F5F2 / #A3A9A4 | #FFFFFF / #B9BBC0 | Hero text |
| `hero.track / fill / par` | #232825 / #C6F432 / #FFC233 | #2A2A2A / #C6F432 / #FFC233 | Hero par bar |
| `chart.bar / barToday / barEmpty` | #5B625D / #C6F432 / #232825 | #8A9097 / #0A0A0A / #E4E5E8 | Week chart |
| `state.error` family | #FF8A80 … | #B3261E … | System faults and the final destructive action only |
| `focus` | #8AB4FF | #2B5FD9 | Keyboard and switch focus ring, 2 px |
| `tab.selected / selectedPill / unselected` | #F4F5F2 / #1F2421 / #8A918C | #0A0A0A / #F2F3F4 / #5C5F66 | Tab bar (**no volt**: the tab bar is on Fuel too) |
| `macro.*` | #7FB2E8 / #5CC9CF / #C9A3EA | #3A6EA5 / #1F7F86 / #7A4E9E | Fuel legend and split only (unchanged) |
| `scrim` | #000 70 % | #0A0A0A 40 % | Behind sheets and dialogs |
| `crew.*` | unchanged | unchanged | Phase 4 |

**Glow (dark only):** the par line and the par chart line get `box-shadow 0 0 10px rgba(255,194,51,.55)`. In Flutter that's `BoxShadow(color: Color(0x8CFFC233), blurRadius: 10)`. Under Reduce Transparency or Increase Contrast, drop the glow.

**Measured contrast (WCAG 2.x), every pair passes:**
- Dark: text 17.8 / 8.1 / 6.0; volt on bg 15.2; onPrimary on volt 15.2; par 12.1; chart bar 3.11; input border on sunken 3.34; error 8.5; focus 9.3; macros 8.8–9.9.
- Light: text 19.8 / 6.4 / 5.3; volt on ink 15.5; par 4.07 (12.3 in the hero); chart bar 3.22; input border on sunken 3.31; error 6.5; focus 5.6; macros 4.7–6.2.

## 3. Type, shape, space

| Token | Value | Use |
|---|---|---|
| `numeric.mega` | Plex Sans 700, 88/0.95, −0.04em, tnum | Home hero % (the "%" sign is 40 px in `brand.primary` dark / `hero.inkMuted` light, placed per locale: TR "%64", EN "64%") |
| `numeric.hero` | 700, 72/1.0, −0.035em | Fuel day energy |
| `numeric.display` | 700, 48/1.05 | Onboarding examples, result numbers |
| `numeric.score` | 700, 28/1.1 | Stat row (today strip, profile stats) |
| `numeric.row` / `inline` / `unit` | 600 17 / 500 15 / 500 13 `ink.secondary` | Lists; units are always a separate span |
| `label` | 700, 13/1.23, +0.02em, `ink.secondary` | **Section labels in sentence case** ("Bu hafta"). Never transformed to uppercase: Flutter's `toUpperCase` breaks TR İ/ı |
| `screenTitle` | 700, 30/1.13 | Tab roots and greeting |
| `onboardingTitle` | 700, 36/1.1 | Onboarding and full-screen notices |

- **Radius:**
  - `bar 6`: bars and icon tiles.
  - `md 10`: inputs, chips, banners.
  - `lg 20`: sheets (top corners) and dialogs.
  - **`pill`**: buttons, tab pill, avatar.
- **Elevation:** none. Depth comes from surface steps and the scrim only.
- **Spacing:**
  - Gutter **20**.
  - Section gap **32**, and a section label sits 12 above its content.
  - Rows 56 min, 12 vertical padding, hairline `line.default` between rows; no row backgrounds.
  - Hero top margin 28.
  - Button height **52**.

## 4. Component deltas

| Component | v1.2 |
|---|---|
| **LvButton.primary** | Pill, 52 high, `brand.primary` bg / `brand.onPrimary` label 16/700. **In Fuel use `LvButton.neutral`** (`action.neutral` / `action.onNeutral`). |
| **LvButton.tonal** | Pill, `action.tonal` / `action.onTonal` |
| **LvButton.outline** | Pill, 1.5 px `line.strong`, `ink.primary` label |
| **LvButton.text** | Dark: `brand.primary` (volt) label outside Fuel, `ink.primary` + underline-on-press inside Fuel. Light: `ink.primary` 700. |
| **LvButton.destructive** | Pill, `state.error` / `state.onError`. Final destructive action only. |
| Disabled | 38 % opacity and the visible reason underneath (unchanged) |
| **LvTabScaffold** | Bar bg = `bg`, top hairline `line.default`, height 56 + safe area. Selected: 56×32 pill `tab.selectedPill`, filled icon `tab.selected`, label 11/700. Unselected: outline icon and label `tab.unselected`. **No volt** in the tab bar. |
| **LvTopBar** | No background or divider. Large title `screenTitle` at gutter 20. The `+` is a 44 px icon button in `ink.primary`. |
| **LvSection** | `label` (sentence case) + optional trailing link (`LvButton.text`), 32 above, 12 below. **No card.** |
| **LvListGroup** (replaces card-wrapped row lists) | Rows on `bg` separated by `line.default`. First and last rows have no outer border. Leading `LvIconTile` (40, radius 6, `surfaceSunken`, icon `ink.primary` 22). Trailing chevron `ink.tertiary`. |
| **LvTextField** | Fill `surfaceSunken`, radius 10, 1 px `line.strong`. Focused: 2 px `brand.primary` (volt dark / ink light) **plus** the `focus` ring for keyboard focus. Error: 2 px `state.error` + message. Label above in `label`. |
| **LvMonthYearPicker / dropdowns** | Same field style; the menu is on `surfaceRaised` radius 10. |
| **LvChipSelect** | Unselected: 1 px `line.strong`, `ink.primary`. Selected: `brand.primaryContainer` fill + `brand.onPrimaryContainer` text + check icon. In Fuel (unit chips) selected = `action.neutral` / `action.onNeutral` + check. |
| **LvToggle** | On: track `brand.primary`, thumb `brand.onPrimary`. **In Fuel, S-431:** track `action.neutral`, thumb `action.onNeutral`. Off: track `line.strong`, thumb `ink.primary` (dark) / white (light). |
| **LvSheet** | `surfaceRaised`, top radius 20, 36×4 grabber `line.strong`, scrim. Title `title2` 22/700. Footer buttons full width. |
| **LvDialog** | `surfaceRaised`, radius 20, padding 24, title 22/700, body `ink.secondary`. Buttons stacked full width: destructive or primary on top, Cancel as `LvButton.text` below. |
| **LvBanner** | Radius 10. Info/offline: `surfaceRaised` + `ink.primary` + icon. Error: `state.errorContainer` / `onErrorContainer`. |
| **LvSnackbar** | `ink.primary` bg / `bg` text (inverted), radius 10. Undo uses `brand.primary` dark / volt-on-ink light; **in Fuel, Undo is plain bold text**. |
| **LvEmptyState** | 64 px circle `surfaceSunken` with a 28 px icon in `ink.secondary`, title 20/700, body `ink.secondary` 15, then one button (primary, or neutral in Fuel). Centred, max width 300. |
| **LvSkeleton** | `skeleton` → `skeletonHighlight` shimmer; same shapes as the content. Static under Reduce Motion. |
| **LvParBar** | Track `line.default`, fill `brand.primary`, par line `accent.par` 3 px with glow (dark). Behind state fill = `ink.secondary`, as before. |
| **LvParHero** | **Dark:** no block. `label` → `numeric.mega` % → progress line `ink.secondary` 15 → par bar 12 px (track `hero.track`, fill volt, amber line with glow) → footer (days left / active days) 13 `ink.secondary`. **Light:** an ink block, full-bleed (no gutter, square corners), padding 24 20, same content with `hero.*` colours. Calibrating states as in v1.1 (no amber). |
| **LvStatStrip** | No card: three columns, hairline separators between columns, a hairline above and below the strip. Values `numeric.score`. |
| **LvWeekChart** | Height 150. Bars 30 wide, top radius 6 (dark) / 0 (light). `chart.*` colours. Par/day line `accent.par` 2 px + glow (dark); chip `parContainer` / `onParContainer`. Today's value 13/700 above the bar; today's day label 700 `ink.primary`. Rest label `ink.tertiary` 11. Without a par: dashed 1 px `ink.tertiary` average line (never amber). |
| **LvActivityRow** | In `LvListGroup`: icon tile + sport icon, title 16/600, meta 13 `ink.secondary`, value `numeric.row` + unit |
| **LvSourceRow** | List row: tile `favorite`; trailing compact pill `LvButton.primary` "Bağla" (height 36) when not connected, `LvButton.text` "Şimdi eşitle" when connected |
| **LvFuelDay** (no card) | Privacy line → date switcher (two 44 icon buttons) → `numeric.hero` energy + unit → split bar **12 px**, radius 4 ends, 3 px gaps → `label` caption → 3-column legend (macro name `label` + grams 22/700 + "g") |
| **LvMealGroup** | Meal header row: name 18/700, total `ink.secondary`, "Ekle" `LvButton.text` (**ink**, not volt) with `add` icon. Entries in `LvListGroup` with the macro caption. Empty: "Henüz bir şey yok" `ink.tertiary`. Groups separated by 24. |
| **LvProfileHeader** | Avatar 72 pill `brand.primaryContainer` (dark volt-tint #26300F) + initials 26/700 `brand.onPrimaryContainer`; name 24/700; member-since `label` |
| **LvPermissionPrimer** | Full screen on `bg`. 64 icon circle; `onboardingTitle`; "What we read" with checks in `brand.primary`; "What we never do" with minus signs in `ink.tertiary`; footer: primary "Devam et" and text "Şimdi değil" (equal width, stacked) |
| **LvNeutralNotice** | Centred, 64 icon circle, `onboardingTitle` 28 variant, body `ink.secondary`, buttons at the bottom |
| **LvTimeline** (deletion) | 10 px dots `ink.secondary` with a 1 px `line.default` connector; step titles 17/700; body `ink.secondary` |
| **LvLockedRow** | Lock icon `ink.tertiary`, title `ink.secondary`, "Hesabında kullanılamıyor" 13 `ink.tertiary` |

**Iconography:** Material Symbols **Rounded**, weight 400, grade 0, 22 px (24 in the tab bar), outline by default and filled when selected. Bundle the font, or use `material_symbols_icons`. Never fall back to text.

## 5. Screens (all Phase 3)

### 5.1 Onboarding (S-001 – S-018)
- **S-001 Welcome**, dark:
  - `onboardingTitle` 36/700 "Herkes kendi par hedefine odaklanır." top-left at 96 from the top.
  - Below it, a **mini par illustration**: a 12 px par bar, 70 % volt fill, glowing amber line, captioned "Kendi par hedefinin %100'üne ulaş, zirveyi paylaş." This is par content, so amber is allowed.
  - Then the three welcome points as **list rows** (icon tile + title 17/700 + body), not cards.
  - Bottom: primary pill "Başla", then text button "Zaten hesabım var".
  - Light: same layout on white, with the illustration on an ink block.
- **S-002 Sign-in:** title, then the provider buttons as **outline pills** (Apple per Apple's own button style, white-on-black in dark and black-on-white in light; Google per its guidelines), then the legal line 13 `ink.secondary`. DEV sign-in shows only in DEV builds.
- **S-010 / S-011 / S-014 / S-015 / S-016:**
  - `LvStepHeader` reads "Adım 2/7": 13 `label` plus a 3 px progress line (`brand.primary` on `line.default`). The step count is the real total (P1-9).
  - `onboardingTitle`; body 17 `ink.secondary`; inputs per §4; sticky bottom primary pill.
  - S-014 consent toggles are list rows on `bg` with hairlines, all off, with the legal summary as a `surfaceRaised` banner.
- **S-017 / S-331:** `LvPermissionPrimer` (§4).
- **S-018 How par works:** a sheet showing an example `LvParBar` and 3 numbered steps; numbers in 28/700 `brand.primary` dark / `ink.primary` light.

### 5.2 Home (S-100)
Direction A as on the board: greeting (`screenTitle`) + date; `LvParHero`; strip; "Bu hafta" chart with the par/day line; "Beslenme" summary (privacy line, energy 32/700 + kcal, 12 px split, **no volt**); "Bu ay" row (bolt icon, "+55 XP · 5 aktif gün", chevron). Light: the hero is an ink block, everything else sits on white.

### 5.3 Track (S-300 – S-341)
- **S-300:** title + `+`; a "Bu hafta" label + total (`numeric.row` + unit) + full `LvWeekChart`; "Kaynaklar" `LvSourceRow`; "Son aktiviteler" `LvListGroup`; "Par hedeflerim" row (subtitle "39.300 adım / hafta" or `myParsEmptyTitle`).
- **S-310 Log activity (sheet):** sport chips (icon + label) → duration and distance fields → date field → primary "Aktiviteyi kaydet".
- **S-311 / S-312:** detail as a list; the delete dialog per §4.
- **S-320 History:** `LvSegmented` = 2-segment pill control (`surfaceSunken` track, selected segment `action.tonal` with `ink.primary` 700).
- **S-330 / S-332 / S-333 / S-334 / S-340 / S-341:** list rows, notices and the dialog per §4. The S-341 history chart uses `chart.bar` with an amber par line.

### 5.4 Fuel (S-400 – S-431): **volt-free zone**
- Everything per `LvFuelDay` and `LvMealGroup`.
- Actions use `action.neutral` and ink text buttons.
- The S-412 portion sheet's primary is `LvButton.neutral` "Öğüne ekle".
- The S-411 scanner frame is white with a 40 % scrim.
- S-431, when the flag is on, uses the neutral toggle.
- **CI probe (extends spec §2.3 rule 7):** Fuel widgets must never paint `brand.primary` (volt in dark / ink-as-brand in light counts only where it's the *brand* role), `accent.par`, `chart.barToday` or `state.error` (except form validation). Test this with the `PaintRecorder` probe in both modes.

### 5.5 Profile and settings (S-500 – S-536)
- **S-500:** `LvProfileHeader` → "Bu ay" stat strip → "Rozetler" (48 px tiles: earned = `surfaceSunken` + icon `ink.primary`; unearned = dashed `line.strong`) → "Hesap ve gizlilik" list group → "Yardım" list group → "Çıkış yap" outline pill → "Hesabı sil" as `state.error` text 15/600, centred, no chevron.
- **Settings screens (S-520 – S-526):** list groups with toggles per §4; locked rows per §4.
- **S-535 Export:** notice layout. States as before. The download button is primary.
- **Deletion S-531 → S-534 → S-536:**
  - Full screens **without the tab bar** (P1-6).
  - S-531: `LvTimeline`, the Health-note banner, the text button "Önce verilerimi indir", and a **tonal** "Devam et" (not destructive).
  - S-533: provider re-auth.
  - S-534: the dialog per §4 with the destructive pill on top and "Vazgeç" below.
  - S-536: a notice with the date; "Bitti" → Welcome.

### 5.6 Global states (S-900 – S-904)
Offline and error banners per §4 (top of content, below the title). Full-screen error and notices per `LvNeutralNotice`. Skeletons per §4.

## 6. Flutter notes
- `ThemeData(brightness: …)`: build both from `LevelColors.dark` / `.light`. `themeMode: ThemeMode.system`, with dark as the fallback.
- `ColorScheme`:
  - `primary` = `brand.primary`, `onPrimary` = `brand.onPrimary`.
  - `surface` = `bg`, `surfaceContainerHigh` = `surfaceRaised`, `surfaceContainerHighest` = `surfaceSunken`.
  - `outline` = `line.strong`, `outlineVariant` = `line.default`.
  - `error` family as in the tokens.
- **Turn off Material's surface tint** and elevation overlays (`surfaceTintColor: Colors.transparent`, `elevation: 0`) on cards, sheets, dialogs and the NavigationBar.
- A `FuelScope` `InheritedWidget` (or a theme override) swaps `primary` → `action.neutral` for the whole Fuel subtree. Then even default Material widgets can't paint volt there.
- Goldens: re-baseline them all. Default-mode goldens are now dark. The required PR set becomes **dark/en/1.0, light/ar/2.0, dark/tr/1.0**.

## 7. Acceptance (next simulator capture, both modes)
1. No card boxes on Home, Track, Fuel or Profile. Grouping is by space, hairlines and labels.
2. Volt appears on Home, Track, onboarding and Profile accents. **Zero volt pixels on any Fuel screen** (probe plus a visual check).
3. Amber appears only in the par line, the par chips and the par illustration on Welcome and S-018.
4. All numbers are Plex Sans tnum; mega 88 on Home, hero 72 on Fuel.
5. Buttons are pills 52 high. Sheets and dialogs are radius 20. There are no shadows anywhere.
6. Icons render as glyphs (no literal "add").
7. The deletion flow has no tab bar.
8. Light mode: the ink hero block carries volt and amber. Volt never sits on white.
9. Contrast pairs as measured in §2. RTL and AX5 captures for Home, Track, Fuel and Profile.
