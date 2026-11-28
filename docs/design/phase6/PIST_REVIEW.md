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

---

# Round 2 (29 new captures, Nov 28, 03:52–04:04)

**Reviewed:**
- Onboarding: S-001, S-002, S-010, S-011, S-014, S-015, S-016, S-017 (both versions), S-018 with the lap reveal.
- Fuel: S-400 with entries (dark and light), S-410 add food, S-400 day header at AX5.
- Track: S-300 not synced, S-300 week rows at AX5, S-310 log with km, S-310 limit.
- Arena: S-221 board at AX5, S-222 Crew Goal, S-230 FINAL.
- Light mode: S-221, S-300, S-500.
- Also: S-100 new account and server week (tr and ar), S-200 empty.

## Round 1 fixes verified

| Item | Status |
|---|---|
| P1-1 decimal comma | ✅ S-310 shows "0,0 km" |
| P1-2 AX5 lane cells | ✅ Track week rows scale to 2.0×. Fuel shows a single day header ("27 Kasım Cuma") with back and forward buttons |
| P2-2 sheet scrim | ✅ S-310 sheets cover the tab bar |
| P2-3 AX5 top-align | ✅ the S-300 heart is top-aligned |
| AX5 lane board | ✅ S-221 rows have two lines, with position inline and the finish tick per row |
| ISO week | ✅ the ar server-week capture starts on Monday (top row) |
| P2-1 % colour | ⚠️ Light mode is ✅ (ink2). The only new dark capture (S-100 server week, ar, 03:52) still has a volt "%". Please re-capture dark S-100 and S-221 to confirm. |
| P2-4 par glyph at AX5 | not captured |

## Round 2 findings

**P0:** none.

**P1**

| # | Screen | Finding | Fix |
|---|---|---|---|
| R2-P1-1 | S-400 Fuel (dark, light, AX5) | **The daily kcal total is a hero numeral** ("1.260 kcal" at about 96 pt). That makes calories the headline of the screen, a number to hit or beat. It goes against D-017 (Fuel is never performance) and the DD-016 tone for 16–17-year-olds. | **Fuel has no hero numeral.** Show the total at `pist.stat` (34) under a `pist.label` "BUGÜN", on the same line as the macro grams, or as Plex 600 17 in the summary row. I've amended PIST_SPECS P-2 and §4.1. Minors get no calorie emphasis at all (R-MIN). |

**P2**

1. **S-016 chips.** The selected "Koşu" chip still has a volt-container fill. E2 reports it fixed, so this capture is probably stale. Please re-capture. The target is an outline chip: 1.5 ink border, with a check.
2. **S-017 checks.** The "Okuduklarımız" checks are volt. Use `ink.primary`, since volt is only for "you" and the active state, and a list of what we read is neither.
3. **S-018 rule numerals.** "1 2 3" are big volt figures. Use `pist.laneNumber` in `ink.tertiary`, or Big Shoulders in `ink.primary` (§3.2); volt is not for ordinals.
4. **S-310 limit banner.** It renders as a filled, rounded box. The spec is a full-bleed strip with a 3 px edge bar and top and bottom lane lines (§3.5). This is cosmetic.
5. **S-222.** "10 gün kaldı" appears twice, in the header and under the lane. Keep only the header one.
6. **S-002.** The Apple and Google buttons are dev placeholders (provider setup is pending). The release must use the official Sign in with Apple and Google button styles (§4.3). This is a reminder, not a regression.
7. **ar homeHeroProgress.** It still shows "55,500 steps of 40,072". The fix (isolated "{done} / {par}") was sent to E2; see AR_COPYWRITER_LIST §3.

**Accepted as not capturable:** "too old" (tested only) and badges with at least one badge (no stub data). Capture them when real data exists.

## Sign-off

**Pist is signed off for the build** once R2-P1-1 is fixed and dark S-100, S-221 and S-016 are re-captured. The P2s can follow in a normal sweep.

---

# Round 3: sign-off (re-captures from Nov 28, 04:16–04:17)

**Verified:**
- **R2-P1-1:** Fuel shows "DÜN · 1.260 kcal" at `pist.stat` 34. It is no longer a hero numeral.
- **P2-1:** the % is ink2 on dark S-100 and S-221.
- **S-016:** chips are outlines with an ink border and a check.
- **S-017:** checks are ink, and the heart is bare with "Apple Health" in text.
- **S-018:** rule numerals are ink.
- **S-310:** the limit banner is a full-bleed strip.
- **S-222:** "days left" appears once.
- **ar:** the RTL-safe fallbacks work.

**Copy fix from E2's note:** `fuelSplitNote` is now day-neutral ("Gram bazında dağılım" / "Split by grams"), because the LvDayTotal kicker already names the day. New key `fuelEmptyTitleOtherDay` ("Bu tarihte kayıt yok" / "Nothing logged on this day") replaces "Bugün kayıt yok" on any day other than today. The ARBs now have 572 keys.

**Remaining (not blocking):**
- Date ranges in ar (AR_COPYWRITER_LIST §1).
- Official Apple and Google sign-in buttons for release.
- Captures of "too old" (test-covered) and of badges with data.

## ✅ Pist (D-075) is signed off by Brand/Design: no P0, no P1.
