# Pist review, round 1 (D-075 build, commit 9866ebb)

Reviewer: Brand/Design. Source: `docs/engineering/screenshots/v2`, newest set (Nov 28, 03:40–03:47).

**Reviewed (23 captures):**
- S-100, S-200, S-221, S-300, S-400 and S-500 in dark tr 1.0, dark tr AX5 and dark ar 1.0.
- S-100 in light tr.
- S-251 crew, S-252 invite sheet, S-310 log sheet, S-500 profile.

**Verdict:** **No P0.** There are **2 P1s**, and both are fixable inside the current components. Pist reads as one system across Home, Arena, Track, Fuel and Profile:
- Volt is used only for "you" and the active state, and never in Fuel (the tab edge and today outline are ink there).
- Amber appears only as par and finish lines, and the board never passes the finish line.
- The crest follows the approved edge-bar treatment, and the Crew Goal uses the ink lane with an ink2 end mark.
- The Apple Health row is plain text with the generic heart.
- Light mode is mono with no grain, and RTL mirrors lanes, laps, crest edges and tab order correctly.

## Ruling on E2 flag (d): the Profile stat strip

**Keep the strip in Big Shoulders.** P-2 is amended in PIST_SPECS: a screen gets one *hero-size* numeral (≥ 48 pt), and data-size Big Shoulders (≤ 34 pt) is allowed in strips, boards and rows. Profile has no hero, and the par block leads by position and its amber glyph. Moving the strip to Plex would make Profile the only screen whose stats don't match Home and Track.

## P1

| # | Screen | Finding | Fix |
|---|---|---|---|
| P1-1 | S-310 log sheet (tr) | Distance shows **"0.0 km"**. TR needs a decimal comma ("0,0 km"). This breaks DD-032 (numbers are always locale-formatted). | Format through `NumberFormat.decimalPattern(locale)` with 1 fraction digit. Check every stepper and value in S-310 and the row values (km). Add a tr golden. |
| P1-2 | S-300 and S-400 at AX5 | Lane-cell text doesn't follow Dynamic Type. The Track week rows (day and value) and the Fuel date strip (day and date) stay at about 12 pt while everything around them scales to AX5. | **Track:** at AX3+ the week rows use `pist.dayValue` scaled (cap 2.0×), with the value on its own line when needed. **Fuel:** at AX3+ replace the 7-cell strip with one day header ("Cumartesi 28 Kasım" in Plex 600, scaled) between `back` and `forward` buttons (44 hit area). Only the tab bar may keep fixed text (the large-content viewer covers it). |

## P2

1. **% sign colour.** In the lap (S-100) and the S-221 hero, the "%" is volt. The token rule (`typography.pist.lap`) says `ink.secondary`, as light mode already does. Make dark match, so volt stays on the fill and the runner.
2. **Modal sheets don't scrim the tab bar.** On S-252 invite and S-310 log, the tab bar stays bright above the scrim. Present LvSheet on the root navigator, so the scrim covers the tab bar (the iOS convention).
3. **AX5 alignment.** Leading crests, icons and avatars are vertically centred against 3–4-line text blocks: the S-200 invite crest, the S-300 heart, the S-400 lock, the S-500 avatar. Top-align them to the first line.
4. **Profile at AX5.** The 2×14 amber par glyph doesn't scale next to the AX5 label. Scale its height with the label's line height.
5. **ar is still an EN placeholder.** Mixed strings reorder inside RTL paragraphs ("55,500 steps of 0", "days left 6", "?How is this scored"). This is expected while ar is gated (ENABLE_AR), but re-check it with the real Arabic copy before ar ships. Every number already sits in an isolate.
6. **Crew home (S-251).** Crew Goal appears as a list row with a mini lane. That is fine for now. The spec's full-width Crew Goal lane belongs on the Crew Goal detail screen, which I haven't seen captured.

## Not yet captured (please add before sign-off)

- **Onboarding:** region, age gate, S-014 consents (with `{platform}`), the Health primer, and the par step with the lap reveal.
- **Fuel:** a day with entries (food rows plus the macro split), and the add-food sheet.
- **Not-synced and too-old badges and banners** (D-073 copy).
- **Other screens:** Crew Goal detail, a challenge in its FINAL state, the badges grid with at least 1 badge, empty and skeleton states.
- **Light mode** for S-221, S-300, S-400 and S-500.
- **AX5 lane board** for S-221 (the rows below the hero).
