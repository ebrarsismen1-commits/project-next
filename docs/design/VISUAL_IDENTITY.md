# Visual Identity — B2 Directions (name-independent)

- **Maintainer:** Brand & Product Design workstream
- **Status:** **LEVEL selected (D-036)**, with KIT colours as a secondary system for Crews only. Tokens: [DESIGN_TOKENS.md](DESIGN_TOKENS.md). LANES and KIT are kept for the record.
- **Date:** 2026-11-24
- **Scope rule (D-032):** name-independent work only. **No logo, wordmark, app icon, domain, store listing or public use of the name** until trademark clearance. Every sample uses neutral placeholder text.
- **Fonts:** exploration uses free, open-licence (SIL OFL) Google Fonts only. Nothing is bought (font licences are spend). Before production, Engineering confirms the licence terms for app embedding.
- **Depends on:** D-031 (positioning A, "The Fair Race"), D-017, D-020, D-025 (TR, Europe, Americas, Arab countries → RTL), D-027 (16+), D-034 (100 % cap), DD-014 (RTL requirements)
- **Visual board:** [b2/visual-directions.html](b2/visual-directions.html). Open it locally in a browser; it loads fonts from Google Fonts.

---

## 1. What the identity has to do

1. **Make "fair" visible.** The approved positioning is that everyone competes against their own par and reaches the same line. The identity needs one graphic idea that shows this without words.
2. **Feel like sports technology, not wellness.** No pastels, no gradients as decoration, no mascots, no coins or islands (D-020).
3. **Treat every sport as first-class.** Pilates and strength must look as "athletic" as running.
4. **Work in Latin and Arabic from day one** (D-025), and in Turkish with its diacritics.
5. **Stay neutral about food** (D-017): no traffic-light colours for nutrition, no red for "over".
6. **Be distinct from category owners.** Avoid Strava's orange, Nike's black-and-volt, and the generic fitness blue used by many trackers. This is a judgement from public brand impressions [A], not a trademark analysis.

---

## 2. Three directions

All HEX values below were contrast-checked with the WCAG 2.x formula (§5). Light and dark values are given for each.

### Direction 1 — LANES · "Own lane. Same line."

**Concept.** Athletics lanes. Each person runs in their own lane (their sport, their par) toward one shared finish line, which is 100 % of par. Leaderboards read as lanes side by side. Precise, editorial, track-and-field.

**Graphic device.** Thin parallel lane lines with a perpendicular finish line at 100 %. Lanes are abstract (no oval track drawing), so they don't read as running-only.

| Role | Light | Dark |
|---|---|---|
| Background | `#F6F4EF` Chalk | `#0B0F19` |
| Surface | `#FFFFFF` | `#151B29` |
| Ink (primary text) | `#0E1320` | `#F2F0EA` |
| Ink secondary | `#4A5163` | `#A6ADBF` |
| Brand primary | `#2B4CFF` Lane Blue | `#7088FF` |
| On primary | `#FFFFFF` | `#0B0F19` |
| Accent (finish line, highlights; fills use ink text) | `#E8432F` Finish Coral | `#FF7A66` |
| Line / divider | `#D9D5CC` | `#2A3245` |
| Macro protein / carbs / fat | `#2B4CFF` / `#008C8C` / `#B26B00` | `#7088FF` / `#2CCFCF` / `#F0A53A` |

**Typography.** Display and numbers: **Barlow Condensed** 600–700 (Latin incl. Turkish). UI and body: **Readex Pro** (Latin + Arabic in one family). Arabic display uses Readex Pro 600, because Barlow has no Arabic.

**Iconography.** 24 px grid, 2 px stroke, rounded caps. Progress icons reuse the lane-line motif.

**Photography.** Eye-level, real training spaces (track, studio, gym, street), people mid-effort. Mixed ages (16+), body types and sports in every set. Never before/after, never shirtless "shred" imagery.

**Motion.** Progress fills linearly along the lane, 200–300 ms, standard easing. A single subtle pulse when the finish line is reached; no pulse under Reduce Motion.

**Risks.** Lane and track imagery can tilt the brand toward running. Coral is close enough to the orange family that we must never use it as the dominant colour (Strava association).

---

### Direction 2 — LEVEL · "The line everyone can reach." (recommended)

**Concept.** A spirit level, or a horizon. One calm horizontal line, the par line, runs through the product. Every progress card fills up to the *same* line, whatever the sport or the unit. The visual promise is the brand promise: same line, different starting points. Precise, transparent, trustworthy, "sports lab".

**Graphic device.** The amber par line. It appears in progress cards, leaderboard rows, the challenge header and onboarding. A filled bar that reaches the line "settles" on it.

| Role | Light | Dark |
|---|---|---|
| Background | `#F3F1EA` Bone | `#0A1310` |
| Surface | `#FFFFFF` | `#12201B` |
| Ink | `#0F1A16` | `#EEF2EE` |
| Ink secondary | `#4B5A54` | `#9DB0A8` |
| Brand primary | `#0F6B4F` Pitch Green | `#3FCF98` |
| On primary | `#FFFFFF` | `#0A1310` |
| Accent: the par line | `#A87400` Level Amber (line weight ≥ 2 px) | `#FFC233` |
| Line / divider | `#D6D9D2` | `#24352E` |
| Macro protein / carbs / fat | `#3A6EA5` / `#1F7F86` / `#7A4E9E` (rev. D-036 follow-up; see DESIGN_TOKENS §2.1 rule 5) | `#7FB2E8` / `#5CC9CF` / `#C9A3EA` |

**Typography.** **IBM Plex Sans** + **IBM Plex Sans Arabic** (designed as one family, so Latin and Arabic sit together naturally) for UI and display. **IBM Plex Mono** for numbers in data tables, Latin only; Arabic screens use Plex Sans Arabic with tabular figures.

**Iconography.** 24 px grid, 1.75 px stroke, squared terminals, technical. Active state = filled.

**Photography.** Natural light, wider crops with a clear horizon or floor line. Studio Pilates and strength are shot with the same seriousness as outdoor running. Calm moments (breath, set-up) as well as effort.

**Motion.** The fill rises to the par line on a damped spring (no overshoot past the line, which echoes P2). The line brightens once at 100 %. No confetti, no fireworks.

**Why recommended.** It is the only direction whose core graphic *is* the approved positioning (D-031). It differentiates clearly from Strava orange, NRC black/volt and generic fitness blue. Green and amber also work for both name candidates (field for Evenfield, golf green for OnPar), so the choice survives the trademark outcome. That is a convenience, not a dependency.

**Risks.** It can feel too calm, or slip toward "wellness". Mitigation: heavy, tight type at display sizes, high contrast, and energetic photography. Green is common in health apps, so distinctiveness has to come from the par line and the type, not the hue alone.

---

### Direction 3 — KIT · "Your crew wears its colours."

**Concept.** Team kit. Every Crew gets a kit colour, numerals look like jersey numbers, and screens use bold colour blocks. The most social and loud of the three.

| Role | Light | Dark |
|---|---|---|
| Background | `#FAFAF7` Paper | `#0C0C0E` |
| Surface | `#FFFFFF` | `#18181C` |
| Ink | `#111111` | `#F5F5F5` |
| Ink secondary | `#55555C` | `#A3A3A8` |
| Brand primary | `#5B3DF5` Kit Violet | `#8C77FF` |
| On primary | `#FFFFFF` | `#0C0C0E` |
| Accent (fill only, always with ink text) | `#FFD23F` Signal Yellow | `#FFD23F` |
| Line / divider | `#E2E2DC` | `#2C2C33` |
| Crew kit colours | Violet `#5B3DF5`, Teal `#00957E`, Rose `#E8436F`, Sky `#1E88E5`, Amber `#E0A100`, Graphite `#3D3D45` | lighter tints per token |
| Macro protein / carbs / fat | `#5B3DF5` / `#00957E` / `#E8436F` | `#8C77FF` / `#2FD6B8` / `#FF7096` |

**Typography.** **Alexandria** (Latin + Arabic, geometric, variable 100–900). Jersey numerals use Alexandria 800–900.

**Iconography.** 24 px grid, 2.25 px stroke, bold; filled active states.

**Photography.** Crews together, candid, a bit of flash, high saturation; groups over individuals.

**Motion.** Snappier, 150–250 ms; block wipes; a crew-colour sweep on joining.

**Risks.** The closest to a "gamified" look. If overdone it reads childish, which the brief forbids. Kit colours must never be the only way to tell crews apart (labels and initials are always present, for colour-blind users). Rose as the fat macro colour may read as "warning", so swap it if this direction is chosen.

---

## 3. Comparison

| Criterion | LANES | LEVEL | KIT |
|---|---|---|---|
| Expresses "fair race / same line" (D-031) | Strong | **Strongest** | Weak (expresses Crews) |
| Every sport first-class | Medium (track bias) | **Strong** | Strong |
| Serious sports-tech feel | Strong | Strong | Medium |
| Social energy | Medium | Medium | **Strong** |
| Distinct from Strava / NRC / generic blue [A] | Medium (coral) | **Strong** | Strong |
| Arabic/Latin type harmony | Good (Readex) | **Best (Plex family)** | Good (Alexandria) |
| Risk of childish / gamified look | Low | Low | **Medium–High** |

**Recommendation:** LEVEL as the primary direction, borrowing KIT's crew kit colours as a *secondary* system for Crews only (with labels, never colour alone). Final choice: governance under D-030, or the Founder.

---

## 4. Shared foundations (apply to whichever direction wins)

### 4.1 Semantic colour roles (input for B4 tokens)
`color.bg`, `color.surface`, `color.surface.raised`, `color.ink.primary`, `color.ink.secondary`, `color.line`, `color.brand.primary`, `color.brand.onPrimary`, `color.accent.par`, `color.state.onPar`, `color.state.behind`, `color.state.hold`, `color.state.error`, `color.macro.protein|carbs|fat`, `color.crew.1–6`, `color.focus`.

Rules:
- `state.behind` is **neutral** (ink secondary), never red. Being behind par is not an error.
- `state.error` (red) is used only for real system errors (failed sync, invalid input), never for activity or food.
- **Fuel has no judgement colours.** Macro colours are categorical only. There is no "over" or "remaining" colour; 16–17-year-olds see no targets at all (BRAND_STRATEGY §8.2).
- Every colour meaning is also given by text or icon (WCAG 1.4.1).

### 4.2 Dark mode
Dark is designed, not inverted. Surfaces get lighter as they rise; brand colours are re-tinted for contrast (values above); pure black only in KIT.

### 4.3 RTL and multi-language (from DD-014)
- The par line and progress fill run from the **start** edge: right to left in Arabic. The leaderboard rank column sits on the start side.
- Icons that mirror: back/forward, progress arrows, send, list bullets. Icons that never mirror: clock, play/media, checkmark, charts with a time axis (decided per chart), and brand marks (when they exist).
- Arabic line height ≈ 1.6–1.7× vs Latin 1.4–1.5×; Arabic sizes +1 step at body sizes (to validate in B4).
- Numerals follow the user's choice (0–9 or ٠–٩); percentages are formatted per locale (EN "100 %" vs TR "%100").
- Turkish dotted/dotless i (İ ı) must survive uppercase transforms: never use a CSS/Flutter `uppercase` transform on TR strings without locale.

### 4.4 Accessibility targets
- Text contrast ≥ 4.5:1 (body) and ≥ 3:1 (large text, UI graphics, the par line), in both modes; all role pairs measured in §5.
- Dynamic Type up to the largest accessibility size without truncating scores or names; leaderboards reflow to two lines.
- Touch targets ≥ 44 × 44 pt.
- Reduce Motion replaces fills and pulses with instant state changes.

### 4.5 Photography and illustration (all directions)
- Real people, ages 16+; mixed body types, ages, genders, abilities, and modest and sports hijab-friendly kit (Arab markets, D-025).
- No before/after, no weight or body-fat references, no food-as-reward imagery (D-017, D-027).
- Licensed or commissioned imagery only (spend → Founder); placeholders in exploration.

### 4.6 Explicitly not in this phase (blocked by D-032)
Logo, wordmark, app icon, splash screen with name, social profile avatars, store screenshots, domain. Social templates are limited to name-free layout grids.

---

## 5. Measured contrast (WCAG 2.x relative luminance)

| Pair | LANES L | LANES D | LEVEL L | LEVEL D | KIT L | KIT D |
|---|---|---|---|---|---|---|
| Ink / background | 16.87 | 16.80 | 15.75 | 16.68 | 18.06 | 17.93 |
| Ink secondary / background | 7.21 | 8.53 | 6.43 | 8.27 | 7.07 | 7.78 |
| Ink secondary / surface | 7.93 | 7.66 | 7.27 | 7.38 | 7.39 | 7.05 |
| Primary as text / surface | 5.87 | 5.45 | 6.49 | 8.48 | 6.12 | 5.22 |
| On-primary / primary | 5.87 | 6.07 | 6.49 | 9.51 | 6.12 | 5.77 |
| Accent / surface (graphic, ≥ 3:1) | 3.98 | 6.74 | 4.07 | 10.43 | n/a (fill) | n/a (fill) |
| Ink on accent fill | 6.03 | — | — | 11.69 | 13.08 | 13.53 |
| Macro 2 / surface (≥ 3:1) | 4.09 | 8.96 | 5.31 | 7.56 | 3.75 | 9.64 |

Two first-draft values failed and were changed before this table: LEVEL's light par line (`#E3A000`, 2.26:1 → `#A87400`) and KIT's light teal (`#00A88F`, 3.00:1 → `#00957E`). White text on LANES coral fails (3.98:1), so coral fills always use ink text.
