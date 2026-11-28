# Visual Redesign v1.1 — Home, Track, Fuel, Profile

- **Maintainer:** Brand & Product Design workstream
- **Status:** ✅ **Approved (D-061)**, urgent. Requested by governance after the Founder's simulator review ("the UI is bad"). Implement now; the P0 privacy fixes in [SCREEN_REVIEW.md](SCREEN_REVIEW.md) still apply in parallel.
- **Date:** 2026-11-26
- **Board:** [../system/redesign-board.html](../system/redesign-board.html) shows the 4 screens in light and dark.
- **Stays inside:** LEVEL (D-036). Amber is par-only. Fuel is private and non-competitive (D-017, D-043, D-049): no rings, goals, "remaining", amber, data-green or error. Arena and Crews are Phase 4 (D-056). No logo (D-032).
- **What changes:** typography for numbers, surfaces/elevation, a Home hero carrying the par line, the week chart, icons, the Health connect row, the Profile header, and Fuel cards. Components are unchanged except where noted.

---

## 1. Diagnosis (why it looked generic)

| Problem | Cause | Fix in v1.1 |
|---|---|---|
| No identity | The par line, the one signature element, never appeared outside Arena | A Home hero with the weekly par bar and the amber line (§4.1) |
| Numbers read like code | Plex Mono used for all values ("30  dk") | Plex Sans with tabular figures for all numbers; the unit is smaller and quieter (§2) |
| Flat, boxy | White cards with grey borders on beige, all the same weight | Borderless elevated cards, a single dark-green hero, radius 10, 8-pt rhythm (§3) |
| Dead charts | Flat `ink.secondary` blocks, no values, no today | Tinted bars, today in brand green, value labels, a par/day reference line, rest-day treatment (§5) |
| Empty screens | Content stopped halfway down | Home and Profile gain real sections (today strip, badges, grouped settings) |

## 2. Typography (token change)

Plex Mono is **retired for values**. It is kept only for tiny metadata such as error codes and the rule-version ID.

| Token | Before | **v1.1** | Use |
|---|---|---|---|
| `numeric.hero` | — | **Plex Sans 700, 48/52, −0.02em, `tnum`** | One per screen: Home hero %, Fuel day energy |
| `numeric.score` | Mono 600 28 | **Plex Sans 700, 32/36, −0.01em, `tnum`** | Today strip values, Profile stats, challenge score |
| `numeric.row` | Mono 600 18 | **Plex Sans 600, 17/22, `tnum`** | List values (activity minutes, food kcal) |
| `numeric.inline` | Mono 500 15 | **Plex Sans 500, 15/20, `tnum`** | Inline values |
| `numeric.unit` | — | **Plex Sans 500, 13/16, `ink.secondary`** | Unit after a number, 3 px gap: **"30** dk", **"1.260** kcal" |
| `numeric.meta` | — | Plex Mono 500, 12/16, `ink.tertiary` | Error code, rule version |
| `label` | — | Plex Sans 600, 13/16, `ink.secondary` | The quiet label under or over a big number |

- **Arabic:** Plex Sans Arabic with the same weights and tabular figures, +1 pt for `unit` and `label`.
- **Flutter:** `TextStyle(fontFamily: 'IBMPlexSans', fontFeatures: [FontFeature.tabularFigures()])`.
- **Rule:** a value and its unit are **two text spans**: `numeric.*` for the number, `numeric.unit` for the unit. Never one string with double spaces.
- **Screen titles:** `title1` (28/700) for tab roots, unchanged.
- **Section headers:** `headline` 17/600, with 32 above and 12 below.

## 3. Surfaces, radii and spacing

| Token | Light | Dark | Use |
|---|---|---|---|
| `surface` (card) | `#FFFFFF`, **no border**, `elevation.card` | `#12201B` + 1 px `rgba(238,242,238,0.06)` border, no shadow | All cards |
| `elevation.card` | `0 1px 2px rgba(15,26,22,.05), 0 4px 14px rgba(15,26,22,.06)` | none | |
| `surfaceHero` (new) | `#0F6B4F` (= brand.primary) | `#134A38` (= primaryContainer dark) | **Home hero only** |
| `onHero` / `onHeroMuted` (new) | `#FFFFFF` / `#CADED8` | `#EEF2EE` / `#BECDC6` | Text on the hero |
| `heroTrack` (new) | `rgba(255,255,255,0.22)` | `rgba(255,255,255,0.14)` | Par bar track on the hero |
| `heroFill` (new) | `#FFFFFF` | `#3FCF98` | Par bar fill on the hero |
| `accent.parOnHero` (new) | `#FFC233` | `#FFC233` | **Par line on the hero.** Still the par accent, so the amber rule holds |
| `iconTile` (new) | `#EEF0EB` bg, `ink.primary` icon | `#1B2C25` bg, `ink.primary` icon | 40 × 40 leading tiles for activities and sources |
| `chart.bar` (new) | `#7E9A8C` | `#557A6A` | Past days in week charts |
| `chart.barToday` | = `brand.primary` | = `brand.primary` | Today's bar |
| `chart.barEmpty` | `line.default` 2 px stub | `line.default` | Zero days |

- **Radii:**
  - `lg 10`: cards and the hero.
  - `md 6`: buttons, inputs, icon tiles, bar tops.
  - `sm 4`: chips.
  - `pill`: avatar only.
  - This retires the mix of 6 and Material's 12–28, including dialogs (radius `lg`).
- **Spacing (8-pt rhythm; 4 allowed only inside a component):**
  - Screen gutter 16; card padding 16; hero padding 24.
  - Between cards in a section: 12. Between sections: 32.
  - Section header to content: 12. List rows: 56 min height, 12 vertical padding.
- **Contrast (measured, WCAG 2.x):**

| Pair | Light | Dark | Needed |
|---|---|---|---|
| hero text `onHero` / `surfaceHero` | 6.49 | 9.00 | 4.5 |
| hero meta `onHeroMuted` / `surfaceHero` | 4.62 | 6.17 | 4.5 |
| par line `#FFC233` / `surfaceHero` | 4.02 | 6.31 | 3.0 |
| hero fill / hero track | 3.99 | 3.46 | 3.0 |
| `chart.bar` / `surface` | 3.05 | 3.51 | 3.0 |

## 4. Screens

### 4.1 Home (S-100)

Order, top to bottom:

1. **Greeting header** (replaces the bare "Ana sayfa" title):
   - `greetingMorning/Afternoon/Evening(name)` in `title1`. The time bands are 05:00–11:59, 12:00–17:59 and 18:00–04:59, local time.
   - Below it, the date in `label` (`DateFormat.MMMMEEEEd(locale)`, e.g. "26 Kasım Perşembe").
   - At the end: the quick-log `+` (`LvIconButton`, 44 × 44).
   - The tab label stays "Ana sayfa"; only the screen header changes.
2. **Par hero** (`LvParHero`, new): `surfaceHero`, radius 10, padding 24, full width. It has 4 states:

| State | Content |
|---|---|
| Has a steps par | `label` `homeHeroTitle` ("Kişisel haftalık par hedefin") with a 20 px `info` `LvIconButton` at the end (44 hit area) that opens a sheet with `homeHeroInfo`. `numeric.hero` percent (e.g. **%77**). `homeHeroProgress(done, par)` in `onHeroMuted` ("30.300 / 39.300 adım"). **`LvParBar` lg in hero colours** (track `heroTrack`, fill `heroFill`, par line `accent.parOnHero` 3 px). Footer row: `homeHeroDaysLeft(count)` at the start, `weekActiveDays(count)` at the end, both `onHeroMuted` 13/500. |
| Reached par (≥ 100 %) | Same layout. The percent shows "%100". The progress line is replaced by `homeHeroOnPar`. The line brightens once over 300 ms (none under Reduce Motion). No confetti. |
| Calibrating (no par yet) | `homeHeroCalibratingTitle`; body `homeHeroCalibratingBody(days)`. A neutral 4-segment progress in `heroFill` and `heroTrack` shows days logged out of 4 needed. **No amber line**: there is no par yet. |
| No data / not connected | Same as calibrating, plus a `LvButton.tonal` on hero ("Bağla" → S-331 primer, P0-1) |

   - **Semantics:** one node: "Kişisel haftalık par hedefin, yüzde 77, 39.300 adımın 30.300'ü, 3 gün kaldı".
   - Par is personal here: no ranks and no other people (D-035).
3. **Today strip:** 3 equal tiles in one card with hairline dividers, not 3 separate boxes.
   - Steps today (`todaySteps`), active minutes (`todayActiveMinutes`), workouts (`todayWorkouts`).
   - Each tile has its value in `numeric.score` and its label in `label` below.
   - Above 135 % text size, the tiles stack.
4. **This week:** section `homeSectionWeek` + an `LvWeekChart` card (§5). Tapping the card opens Track.
5. **Fuel:** section `homeSectionFuel` + `LvFuelSummaryCard` (§4.3 styles).
   - Privacy line first; then energy in `numeric.score` + unit; then a **compact split bar** (6 px) and the legend.
   - No entries: `fuelEmptyTitle` + `fuelAdd` button instead of zeros (P2-3).
6. **This month** (moved from Profile; a short teaser): one row card.
   - Content: `xpThisMonth(xp)` · `activeDaysThisMonth(count)` → Profile.
   - Activity only (D-040).

Empty Home (new user): greeting, then the hero in calibrating state, then the existing `homeEmpty*` card in place of the today strip. The week and Fuel sections stay, in their empty forms.

### 4.2 Track (S-300)

1. Header: `title1` "Takip" plus the `+` at the end.
2. **Week chart card** (`LvWeekChart`, full size, §5), with a header row: `label` `chartThisWeek` at the start and the week total at the end (`numeric.row` + unit).
3. **Sources:** `LvSourceRow`, redesigned and replacing the card with a floating button. It is one row inside a card:
   - Leading: `iconTile` with `favorite` (Material Symbols, filled when connected).
   - Title: "Apple Health" (or "Health Connect"). Subtitle: the status (`sourceNotConnected` / `sourceConnected(time)` / `sourcePartial(types)`) in `ink.secondary`.
   - Trailing:
     - Not connected: a **compact** `LvButton.tonal` (height 36, inside a 44 hit area), label `sourceConnect` ("Bağla"). It opens the S-331 primer (P0-1, P0-2).
     - Connected: `LvButton.text` `sourceSyncNow` ("Şimdi eşitle"). While syncing, a 16 px spinner replaces it, with semantics "Eşitleniyor".
   - The row never shows red for "not connected"; a sync failure uses `LvBanner.error` above the card.
4. **Recent activity:** a card list with **sport icons** (P1-2), shown in the table below. The `iconTile` is 40 × 40, radius 6, with a 22 px icon.

| Family | Material Symbol |
|---|---|
| walking | `directions_walk` |
| running | `directions_run` |
| cycling | `directions_bike` |
| swimming | `pool` |
| strength | `fitness_center` |
| pilates_yoga | `self_improvement` |
| team | `sports_soccer` |
| other | `bolt` |

   - Row: title = sport (`headline`-weight 16/600); subtitle = source · date-time; trailing = `numeric.row` "30" + `numeric.unit` "dk".
   - Merged rows show a 14 px `link` icon after the source.
5. **My pars** row card (`trackSectionPars` → S-340): chevron row whose subtitle is the steps par (e.g. "39.300 adım / hafta"), or `myParsEmptyTitle`.

### 4.3 Fuel (S-400): keep, upgrade

1. Header: `title1` "Beslenme" plus the `+`. `LvPrivacyLine` directly under the title.
2. **Day card** (`LvFuelDayCard`, replaces `LvFuelDayHeader`):
   - Top row: the date switcher. The chevrons are `LvIconButton`s and the date sits between them (`fuelToday` / date).
   - Energy: `numeric.hero` "1.260" + `numeric.unit` "kcal".
   - **Split bar:** **10 px**, radius 4 at the ends, 2 px gaps, full width (DD-030). The caption `fuelSplitNote` sits under it in `label`.
   - **Legend as 3 columns:**
     - Each column: an 8 px colour square + macro name in `label`, then grams in `numeric.row` + "g" unit.
     - The columns stack above 135 % text size.
   - Uses only the macro colours.
3. **Meals:** each meal is its own card. Breakfast, Lunch, Dinner and Snacks are always shown.
   - **Header row:** meal name (`headline`) + meal total `numeric.inline` kcal (`ink.secondary`). At the end, an "Ekle" chip-button (`LvButton.text` with `add` icon, 44 hit area).
   - **Entries:** name 16/500; portion + macro line as a caption: "100 g · P 9 · K 58 · Y 3" in `ink.secondary` with 6 px macro squares. Trailing: `numeric.row` + "kcal" unit.
   - **Empty meal:** one muted line `mealEmpty` ("Henüz bir şey yok") + the Ekle button. No guilt.
4. **Never:** rings, goal bars, "kalan", amber, brand green as data, or error red. `brand.primary` appears only on the "Ekle" actions (interactive, not data), the same as everywhere else.

### 4.4 Profile (S-500)

1. **Identity header**, no card:
   - Avatar: 64 px circle on `primaryContainer` with initials in `onPrimaryContainer`, 24/700. This is not a crew colour.
   - Display name: `title2`. Below it, `profileMemberSince(date)` in `label`.
   - At the end: an `LvIconButton` `edit` → S-015 profile edit.
2. **Stats card:** one card with 3 columns and hairline dividers (the same component as the Home today strip). Values in `numeric.score`, labels in `label`:
   - active days this month;
   - workouts this month;
   - XP this month.
3. **Badges:** section `profileBadges` with a horizontal row of up to 4 `LvBadge`s plus "Tümü" (→ S-511).
   - Empty state: `badgesEmpty`.
   - Badges are line icons on `iconTile`. No amber and no crew colours.
4. **Settings, grouped:**
   - **Group 1** (`settingsSectionAccount`, "Hesap ve gizlilik"): Onayların › · Bildirimler › · Dil ve bölge › · Verilerimi indir ›.
   - **Group 2** (`settingsSectionHelp`): Yardım ve yasal ›.
   - **Sign out:** centred `LvButton.text` `accountSignOut`, **no chevron**, 24 below the groups.
   - **Delete account:** a separate card-less row at the bottom: `accountDelete` in `error` text, with no chevron and no icon. Tapping it opens S-531. That's still 1 tap from Profile; the requirement is ≤ 3.
   - Settings rows that aren't built in this slice are hidden, not shown disabled.

## 5. `LvWeekChart` (replaces `LvWeekSummary`)

> **Superseded 2026-11-28 (governance decision):** the par week is the server's **ISO week, Monday to Sunday, in every locale**, including ar, which no longer starts on Saturday. The week chart takes its start from the server's week, not from `MaterialLocalizations.firstDayOfWeekIndex`. In RTL the columns mirror (Monday on the right), but the order stays Mon→Sun.


- **Size:** height 168 inside the card (compact Home variant: 132). 7 columns; ~~the locale sets the week start (TR Monday; P1-1)~~ ISO week Mon–Sun for every locale (see the note above). The chart shows **the current calendar week**.
- **Bars:**
  - Width = column − 12, max 28; top radius `md 6`, flat bottom.
  - Past days use `chart.bar`; **today uses `chart.barToday`**.
  - Future days show only a `chart.barEmpty` stub.
  - Past zero days show the stub plus the label `chartRest`, 11/500 `ink.tertiary`, under the stub. It's a kind label with no judgement.
- **Value labels:**
  - Today's value is always shown above its bar in `numeric.inline` 13/600 `ink.primary`, compact format (`NumberFormat.compact(locale)`: "8,9 B" in TR, "8.9K" in EN).
  - Other days show their value on tap or long-press, in a tooltip with the full value ("Salı · 8.900 adım").
  - Screen readers get every day, e.g. "Salı, 8.900 adım".
- **Day labels:** `DateFormat.E(locale)` 12/500. Today's label is `ink.primary` 600 with a 4 px `brand.primary` dot above it.
- **Reference line**, drawn across the plot:
  - If the user **has a steps par**, the line sits at **par ÷ 7**. It uses `accent.par` (2 px, solid), extends the full width, and carries the end label `chartParPerDay(value)` in 11/600 `onParContainer` on a `parContainer` chip. This is the par line, so amber is allowed (D-036). It's personal, with no other people (D-035).
  - If there's **no par yet**, the line sits at the user's 4-week daily average, as **`ink.tertiary` 1 px dashed**, labelled `chartAvgPerDay(value)`. **It is not amber**, because it isn't par.
  - Fewer than 7 days of history: no line.
- **Scale:** the max of (week max, reference × 1.25), rounded up to a nice number. Nothing below 0. There are no gridlines; the reference line is the only horizontal.
- **Motion:** bars grow with `motion.duration.fill` 450 ms, `easing.decelerate`, staggered 30 ms per bar, first appearance only. Under Reduce Motion they're static.
- **RTL:** columns run start → end (Monday at the right in `ar`). The par label chip sits at the end edge (left in RTL).
- **Never** colours days by success or failure, and never shows streaks.

## 6. Component changes (summary for Engineering)

| Component | Change |
|---|---|
| `LevelNumerics` | Swap to Plex Sans `tnum` styles (§2); add `hero`, `unit`, `meta` |
| `LevelColors` | Add `surfaceHero`, `onHero`, `onHeroMuted`, `heroTrack`, `heroFill`, `parOnHero`, `iconTile`, `chartBar`, `chartBarToday`, `chartBarEmpty` |
| `LvCard` | No border in light + `elevation.card`; dark: hairline border at 6 % alpha; radius 10 |
| `LvParBar` | New `onHero` colour variant (`heroTrack` / `heroFill` / `parOnHero`) |
| **`LvParHero`** (new) | §4.1 |
| **`LvStatStrip`** (new) | 3 columns, dividers, stacks above 1.35× text; used on Home and Profile |
| **`LvWeekChart`** (new) | §5; replaces `LvWeekSummary` |
| **`LvSourceRow`** | §4.2 item 3; replaces the current card with a floating button |
| `LvActivityRow` | `iconTile` + per-sport icon + split value/unit |
| **`LvFuelDayCard`** | §4.3; split bar 10 px; 3-column legend |
| `LvMealCard` | Card per meal, header total, per-entry macro caption, empty line |
| **`LvProfileHeader`** (new) | Avatar, name, member since, edit |
| `LvDialog` | Radius 10, title `title2`/600 (P2-5) |
| `LvListRow` | Action rows (sign out) have no chevron. Destructive row: red text, no chevron |

## 7. New copy (EN · TR); also in the ARB files

| Key | EN | TR |
|---|---|---|
| `greetingMorning` | Good morning, {name} | Günaydın, {name} |
| `greetingAfternoon` | Good afternoon, {name} | İyi günler, {name} |
| `greetingEvening` | Good evening, {name} | İyi akşamlar, {name} |
| `homeHeroTitle` | Your personal weekly par | Kişisel haftalık par hedefin |
| `homeHeroInfo` | Based on your recent weeks and updated daily. Your longer history keeps one quiet month from lowering it too much. When you join a challenge, it sets its own par for that challenge, so the two can differ. | Son haftalarına dayanır ve her gün güncellenir. Uzun dönem geçmişin, tek bir sakin ayın onu fazla düşürmesini engeller. Bir mücadeleye katıldığında o mücadele kendi par hedefini belirler; bu yüzden ikisi farklı olabilir. |
| `homeHeroCalibratingBodyGeneric` | Keep your steps syncing and we'll set it. | Adımların kaydedilmeye devam etsin, hedefin belirlenecek. |
| `myParsUpdatesDaily` | Your personal par updates daily from your recent weeks. | Kişisel par hedefin son haftalarına göre her gün güncellenir. |
| `homeHeroProgress` | {done} of {par} | {done} / {par} |
| `homeHeroDaysLeft` | {count, plural, =0{Last day of the week} =1{1 day left} other{{count} days left}} | {count, plural, =0{Haftanın son günü} other{{count} gün kaldı}} |
| `homeHeroOnPar` | You've reached your par this week. | Bu hafta par hedefine ulaştın. |
| `homeHeroCalibratingTitle` | Your par is on its way | Par hedefin hazırlanıyor |
| `homeHeroCalibratingBody` | {count, plural, =1{As your steps sync, your par will be set in about 1 day.} other{As your steps sync, your par will be set in about {count} days.}} | Adımların eşitlendikçe hedefin yaklaşık {count} gün içinde belirlenecek. |
| `weekActiveDays` | {count, plural, =0{No active days yet} =1{1 active day} other{{count} active days}} | {count, plural, =0{Henüz aktif gün yok} other{{count} aktif gün}} |
| `todaySteps` | Steps today | Bugünkü adım |
| `todayActiveMinutes` | Active minutes | Aktif dakika |
| `todayWorkouts` | Workouts | Antrenman |
| `homeSectionMonth` | This month | Bu ay |
| `xpThisMonth` | +{xp} XP | +{xp} XP |
| `activeDaysThisMonth` | {count, plural, =1{1 active day} other{{count} active days}} | {count} aktif gün |
| `chartThisWeek` | This week | Bu hafta |
| `chartToday` | Today | Bugün |
| `chartRest` | Rest | Dinlenme |
| `chartParPerDay` | Par/day {value} | Günlük par {value} |
| `chartAvgPerDay` | 4-week avg {value} | 4 haftalık ort. {value} |
| `mealEmpty` | Nothing here yet | Henüz bir şey yok |
| `profileMemberSince` | Member since {date} | Üyelik: {date} |
| `profileEdit` | Edit profile | Profili düzenle |
| `badgesEmpty` | Badges you earn will show up here. | Kazandığın rozetler burada görünecek. |
| `badgesSeeAll` | See all | Tümü |
| `settingsSectionAccount` | Account & privacy | Hesap ve gizlilik |
| `settingsSectionHelp` | Help | Yardım |

`{done}`, `{par}`, `{value}` and `{date}` arrive pre-formatted with their units through `NumberFormat` and `DateFormat`. TR keeps variables free of case suffixes (DD-036).

**D-062 (personal Home par):**
- The hero value is `steps_par_week`, the personal par. It is never called "challenge par", and the hero never shows a challenge's banded or locked par.
- When `steps_par_week` is null, show the calibrating state. Use `homeHeroCalibratingBody(count)` only if the API returns the number of days still needed; otherwise use `homeHeroCalibratingBodyGeneric`.
- On S-340, the steps row uses `myParsUpdatesDaily`.

## 8. Acceptance (Brand checks on the next capture)

1. Home shows the hero with the amber line, the today strip, the week chart with today highlighted and the par/day line, and Fuel without zeros. Nothing is empty below the fold on a 6.3" phone.
2. No Plex Mono on any value. Numbers are Sans `tnum`; units are smaller and quieter.
3. Cards are borderless and elevated in light, and hairline-tinted in dark. Radius is 10 everywhere for cards and dialogs.
4. Each activity has its own sport icon, and the Health row is a clean connect row that opens the primer.
5. Profile has the identity header, the stat strip, badges, grouped settings, sign-out without a chevron, and delete at the bottom.
6. Fuel: the colour probe still passes, with no amber, data green, error, rings or goal.
7. Variants: light, dark, `ar` RTL and AX5 for all 4 screens.
