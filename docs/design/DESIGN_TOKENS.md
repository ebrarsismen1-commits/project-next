# Design Tokens & Semantic Roles — LEVEL (B2 → B4 input)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · input for B4 (Flutter design system) and Engineering
- **Date:** 2026-11-25
- **Decisions:** D-036 (LEVEL; KIT colours only for Crews), D-037 (mode names), D-017, D-025, D-027, D-034, DD-014 (RTL), DD-020 (Fuel colour rule)
- **⚠ Superseded for colour, surfaces and numerals by v1.2 "Night track" (D-064):** see [phase3/REDESIGN_V1_2.md](phase3/REDESIGN_V1_2.md). The tables below describe v1.0 and are kept as history; `level.tokens.json` now holds v1.2.
- **Source of truth:** [tokens/level.tokens.json](tokens/level.tokens.json) (W3C Design Tokens / DTCG format). This document explains it.
- **Component sketches:** [b2/components.html](b2/components.html) · **Design system (Phase 2):** [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md); `scrim` and `skeleton` tokens added there (§1.1)
- **Name-independent:** no logo, wordmark or brand-name token (D-032).

---

## 1. Structure

```
primitive.*            raw palette (never used directly by components)
color.light.* / color.dark.*   semantic roles → reference primitives
typography.latin.* / .arabic.* / .numeric.*
space.* · radius.* · border.* · elevation.* · motion.* · size.* · layout.*
```

Components reference **semantic roles only**. Changing a primitive never requires changing a component.

## 2. Semantic colour roles

| Role | Light | Dark | Use | Never |
|---|---|---|---|---|
| `bg` | `#F3F1EA` | `#0A1310` | Screen background | — |
| `surface` | `#FFFFFF` | `#12201B` | Cards, sheets, rows | — |
| `surfaceRaised` | `#FFFFFF` + elevation 1 | `#182A23` | Modals, menus | Shadows in dark (use tint) |
| `surfaceSunken` | `#ECEAE2` | `#0D1814` | Inputs, track of progress bars | — |
| `ink.primary` | `#0F1A16` | `#EEF2EE` | Text, icons | — |
| `ink.secondary` | `#4B5A54` | `#9DB0A8` | Meta text, labels | — |
| `ink.tertiary` | `#5F6C66` | `#82948C` | Placeholders, disabled-looking hints (still ≥ 4.5:1) | Required information |
| `line.default` | `#D6D9D2` | `#24352E` | Dividers | Input borders (too faint) |
| `line.strong` | `#8A948E` | `#5A6F66` | Input and control borders (≥ 3:1) | — |
| `brand.primary` | `#0F6B4F` | `#3FCF98` | Primary buttons, progress fill, selected tab | Error or warning meaning |
| `brand.onPrimary` | `#FFFFFF` | `#0A1310` | Text/icon on primary | — |
| `brand.primaryContainer` / `on…` | `#DCEFE6` / `#0B4A37` | `#134A38` / `#BFF3DD` | Tonal buttons, "On par" chip | — |
| `accent.par` | `#A87400` | `#FFC233` | **The par line** (≥ 2 px), par marker | Text on light (use `onParContainer`); decoration |
| `accent.parContainer` / `onParContainer` | `#FFF1CC` / `#5C4000` | `#3A2E0A` / `#FFE299` | "Starter par" / "Comeback" markers | Warnings |
| `state.onPar` | = brand.primary | = brand.primary | Bar reaching the par line | — |
| `state.behind` | = ink.secondary | = ink.secondary | Bar below par | **Red, amber, any alarm colour** |
| `state.hold` / `holdContainer` | ink.secondary / sunken | ink.secondary / `#0D1814` | "On hold" activity | Accusatory styling |
| `state.error` family | `#B3261E` … | `#FF8A80` … | **System errors only** (sync failed, invalid input) | Activity, food, ranking |
| `focus` | `#2B5FD9` | `#8AB4FF` | Keyboard/switch focus ring, 2 px, 2 px offset | — |
| `macro.protein / carbs / fat` | `#3A6EA5` / `#1F7F86` / `#7A4E9E` | `#7FB2E8` / `#5CC9CF` / `#C9A3EA` | Categorical macro legend, always with a text label | Good/bad meaning, "over" states; **never brand green or par amber** |
| `crew.violet…graphite` | 6 KIT colours | 6 tints | Crew avatar ring / badge / chip only (D-036) | Leaderboard fills, brand surfaces |
| `onCrew` | `#FFFFFF` | `#0A1310` | Initials on crew colour | — |

### 2.1 Rules
1. **Fuel never uses error, amber or green to judge intake.** No "remaining", "over", or budget colours (D-017, DD-020). For 16–17-year-olds there are no targets at all (BRAND_STRATEGY §8.2).
2. **Being behind par is neutral.** It uses `state.behind`, and the copy says how far, not that it's bad.
3. **Crew colours are identity, not status.** They always appear with the crew name or initials (WCAG 1.4.1). KIT colours never appear in the Fuel, Track or leaderboard progress fills.
4. **The par line is the brand's one accent.** Don't use amber elsewhere for decoration.
5. **Macro colours never borrow competition colours.** Protein is blue, carbs teal, fat plum. None of them is brand green (`state.onPar`) or par amber, so nothing in Fuel visually echoes the leaderboard (D-017). The par amber is exclusive to the par line. Governance rejected the earlier shared-amber proposal (DD-023 → DD-024).

### 2.2 Measured contrast (WCAG 2.x)

| Pair | Light | Dark | Needed |
|---|---|---|---|
| ink.secondary / bg · surface · sunken | 6.43 · 7.27 · 6.03 | 8.27 · 7.38 · 7.95 | 4.5 |
| ink.tertiary / bg · surface · sunken | 4.86 · 5.49 · 4.56 | 5.89 · 5.26 · 5.67 | 4.5 |
| ink.tertiary / surfaceRaised (dark) | — | 4.71 | 4.5 |
| line.strong / surface | 3.13 | 3.12 | 3.0 (UI) |
| brand.primary / surface · onPrimary / primary | 6.49 · 6.49 | 8.48 · 9.51 | 4.5 |
| onPrimaryContainer / primaryContainer | 8.56 | 8.27 | 4.5 |
| accent.par / surface · bg | 4.07 · 3.60 | 10.43 · 11.69 | 3.0 (graphic) |
| onParContainer / parContainer | 8.55 | 10.53 | 4.5 |
| error / surface · onError / error | 6.54 · 6.54 | 7.37 · 7.49 | 4.5 |
| focus / surface · bg | 5.61 · 4.97 | 8.05 · 9.03 | 3.0 |
| macro colours / surface (min) | 4.73 (carbs) | 7.56 (protein) | 3.0 (graphic) |
| crew colours / surface (min) | 4.88 (teal) | 6.30 (violet) | 3.0 |
| onCrew / crew colour (min) | 4.88 (teal) | 7.07 (violet) | 4.5 |

Two values were corrected while checking: light `ink.tertiary` (`#66736D` failed at 4.11 on sunken → `#5F6C66`), and the KIT crew colours were darkened for the LEVEL light surfaces. Crew "amber" was replaced by **clay** because it collided with the par line.

## 3. Typography

| Token | Latin (IBM Plex Sans) | Arabic (IBM Plex Sans Arabic) |
|---|---|---|
| display | 34 / 1.12 · 700 · −0.02em | 34 / 1.37 · 700 |
| title1 | 28 / 1.18 · 700 | 28 / 1.43 · 700 |
| title2 | 22 / 1.27 · 600 | 22 / 1.52 · 600 |
| headline | 17 / 1.30 · 600 | 18 / 1.55 · 600 |
| body | 17 / 1.42 · 400 | 18 / 1.67 · 400 |
| callout | 16 / 1.38 | 17 / 1.63 |
| subhead | 15 / 1.33 | 16 / 1.58 |
| footnote | 13 / 1.38 | 14 / 1.63 |
| caption | 12 / 1.33 · 500 | 13 / 1.58 · 500 |

- **Numbers:** `numeric.score` (Plex Mono 28/600), `numeric.row` (18/600) and `numeric.inline` (15/500), with tabular figures in Latin locales. Arabic uses Plex Sans Arabic with tabular figures, and Eastern or Western digits per the user's setting.
- **Dynamic Type:** sizes are the defaults at the iOS "Large" setting and scale with the system. Leaderboard rows reflow to two lines at accessibility sizes; scores never truncate (truncate names first).
- **Never** apply an uppercase transform to TR strings without the locale (İ/ı). Labels in caps are authored as caps per locale, or not used.

## 4. Space, radius, border, elevation

- **Space:** 4-pt scale `0 2 4 8 12 16 20 24 32 40 48 64`. Screen gutter 16; card padding 16; row vertical padding 12.
- **Radius:** LEVEL is squared. `md 6` for cards and buttons, `sm 4` for chips, `xs 2` for bar ends, `pill` only for avatars.
- **Border:** hairline 1; **par line 2** (3 on the challenge header); focus 2.
- **Elevation:** light uses 0 / 1 / 2 shadows (subtle). Dark uses surface tint steps (`surface → surfaceRaised`) and no shadows.

## 5. Motion

| Token | Value | Use |
|---|---|---|
| duration.fast / base / slow | 120 / 200 / 300 ms | Press, state changes, sheets |
| duration.fill | 450 ms | Progress fill on first appearance |
| easing.standard | cubic(0.2, 0, 0, 1) | Default |
| easing.decelerate | cubic(0.05, 0.7, 0.1, 1) | Entering elements |
| spring.parFill | damping ratio 1.0 (critically damped) | Fill rising to the par line; **never overshoots** (P2) |

- At 100 %, the par line brightens once over 300 ms. No confetti, no haptic celebration loops.
- **Reduce Motion:** all fills and pulses become instant state changes; meaning is never carried only by motion.

## 6. RTL

- All spacing uses start/end (`EdgeInsetsDirectional`, `AlignmentDirectional`).
- Progress fills grow from the **start** edge, and the par line sits at the **end** edge, so in Arabic the bar fills right → left and the par line is on the left.
- The rank column is at the start. Score and percentage are at the end.
- Mirrored icons: back, forward, chevrons, send, progress arrows. Not mirrored: clock, checkmark, play, charts with time axes (per-chart decision), crew initials.
- Percent format per locale: EN `100 %`, TR `%100`, AR `٪١٠٠` or `100%` per the digit setting.

## 7. Flutter mapping (for B4 / Engineering — proposal)

| Token group | Flutter |
|---|---|
| color.light / color.dark | `ThemeExtension<LevelColors>` with `lerp` for theme animation; also seeds `ColorScheme` (primary, onPrimary, primaryContainer, error, surface, outline = line.strong, outlineVariant = line.default) |
| typography | `TextTheme` + `ThemeExtension<LevelNumerics>`; locale-based family switch (Arabic → Plex Sans Arabic) |
| space / radius / size | `const` classes (`LevelSpace.s16`, `LevelRadius.md`) |
| motion | `Duration` / `Cubic` consts; `SpringDescription` from dampingRatio 1.0 for the par fill; check `MediaQuery.disableAnimations` |
| crew colours | `ThemeExtension<CrewColors>` indexed 0–5 |

Code generation from `level.tokens.json` (e.g. a small Dart script or Style Dictionary) is Engineering's call. Any paid tooling = spend → Founder.
