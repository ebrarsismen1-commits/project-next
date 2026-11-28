# Pist specs: components and app-wide mapping (D-075)

Status: **Approved direction** (DD-040, D-075). These are design specs for the Pist build: parts 3 and 4 of the hand-off to E2.
They supersede the v1.2 component styling in `phase3/REDESIGN_V1_2.md` and `phase3/FLUTTER_COMPONENT_SPECS.md` wherever the two conflict. Behaviour, a11y and copy rules from those docs still hold.
Tokens: `tokens/level.tokens.json` v2.0.1. Icons: `system/icons-v2/` (50 SVGs). Reference board: `system/directions-v2.html` (direction A).

The D-074 constraints still apply:
- **Volt:** only for "you" and the active state. Never in Fuel.
- **Amber:** only for par, as the finish line.
- **Bars:** a bar never passes the finish line.
- **Ties:** shown as "Ortak".
- **Arena:** no nutrition in Arena (D-017).
- **Minors:** see only % / rank / outcome / markers (D-069).
- **Fonts:** OFL only.
- **Brand:** no logo or name (D-032).

---

## 0. Pist grammar (applies to every screen)

**P-1 Lines, not boxes.** Grouping comes from lane lines (`border.lane`) and dashed day rules (`border.dashed`), never from filled cards or grey icon tiles. A surface fill (`surface`) is used only for sheets and the runner dot.

**P-2 One hero numeral per screen** (amended 2026-11-28, review round 1). A screen gets at most one hero-size Big Shoulders figure (≥ 48 pt: `pist.lap`, `pist.hero`, `numeric.mega` / `hero` / `display`). Data-size Big Shoulders (≤ 34 pt: `pist.stat`, `position`, `pct`, `rowValue`, `dayCell`) is allowed in strips, boards and rows. **Fuel never has a hero numeral** (review round 2, D-017): its daily total is data-size at most. A screen with no hero (Profile, for example) marks its key figure by placement and a label, not by size: on Profile, the par block sits first with the amber glyph, and the stat strip follows.

**P-3 Painted labels.** Section kickers use `typography.pist.label`: uppercase, +0.14em, `ink.tertiary`. Screen titles use `pageTitle`, uppercase. Uppercasing must be locale-aware (tr: i→İ). **User-entered text is never uppercased** (governance, 2026-11-29): challenge, Crew and person names keep the case the user typed, in the `pageTitle` face. The Home greeting uses two lines: a `pist.label` kicker ("İYİ AKŞAMLAR"), then the name in `pageTitle` as typed.

**P-4 Bare icons.** Icons are 24 pt (26 pt in activity rows), in `ink.primary`, with no tile behind them.

**P-5 Square corners for data, round for actions.** Chips use radius 3. Buttons are pill-shaped. Sheets use 20 at the top. Lanes and cells are square.

**P-6 Grain** is used **only inside the Home lap**, clipped to the stadium shape, which E2 built as the approved placement. The lap holds only the 92 pt numeral and the 12 pt label above it, so the label sits inside the clip at ≥ 3.5:1 against the grain, which is fine. Grain is never full-bleed, and never used on sheets, in Fuel, on consent, age or deletion steps, behind other text under 17 px, or in light mode. The par-step lap in onboarding (§4.3) reuses the same clipped grain.

---

## Part 3: components

### 3.1 Buttons (`LvButton`)

Every button is a pill.

| Variant | Height | Fill | Label | Use |
|---|---|---|---|---|
| primary | 52 (`size.buttonHeight`) | `brand.primary` (volt) | Plex 600 17, `brand.onPrimary` | One per screen, for the main forward action. **In Fuel, use `action.neutral` (ink) with `action.onNeutral`.** |
| secondary | 52 | transparent, 1.5 px `ink.primary` border | Plex 600 17, `ink.primary` | Alternative action. |
| tertiary | 44 | none | Plex 600 15, `ink.primary`, underlined at 2 px offset | Inline links ("Nasıl hesaplanıyor?"). |
| compact | 44 | same as primary | Plex 600 15 | Inline add ("+ Aktivite kaydet"), trailing-aligned. |
| destructive | 52 | transparent, `state.error` border and text | Plex 600 17 | Delete account, leave crew, delete entry. Never filled red. |

States:
- **Pressed:** opacity 0.85 and scale 0.98, over `motion.duration.fast`.
- **Disabled:** 38 % opacity, with an explanation beside it (never a silent disable).
- **Focus:** 2 px `focus` ring at 2 px offset.
- **Loading:** the label is swapped for three 4 px squares that pulse in sequence. Under Reduce Motion they are static.

Icons inside buttons are 20 pt and placed leading, with an 8 pt gap.

**AX5:** the label wraps to 2 lines, the height grows (minimum 52), and the button stays a pill.

### 3.2 Sheets (`LvSheet`)

- **Shape:** background `surface`, no grain. Top radius `radius.lg` (20), under `scrim`.
- **Grabber:** 36×4 at radius 2, in `line.strong`, 8 pt from the top.
- **Header:**
  - Kicker: `pist.label`, optional.
  - Title: Plex 600 22 (sentence case). Sheets use the calm Plex voice; uppercase Big Shoulders is reserved for full screens.
  - Close button: `close` icon, 44 hit area, trailing.
- **Body:** 16 pt gutters. Rows are separated by `border.lane`.
- **Footer actions:** primary, then secondary, stacked full width, pinned above the safe area. A 1 px `border.lane` sits above the footer whenever the content scrolls under it.
- **Rules sheets (CHALLENGE_RULES §7.7/§8.7/§9.7):** each rule gets a lane number in `pist.laneNumber`, in a 20 pt column, followed by Plex body text.
- **Detents:** medium and large. The sheet starts at medium when the content is 60 % of the screen or less.
- **Motion:** slides up over `motion.duration.slow` with decelerate easing. Under Reduce Motion it fades instead.

### 3.3 Segmented control (`LvSegmented`)

The control is a strip of lane cells, the same visual as the tab bar.

- **Container:** height 40, a 1 px `pist.laneLine` border, square corners, cells separated by 1 px `pist.laneLine`.
- **Cell label:** `pist.tab` (Big Shoulders 12, uppercase, +0.08em). Idle colour is `ink.tertiary`; the active one is `ink.primary`.
- **Active cell:** a 3 px `pist.tabEdgeActive` bar across the top inside edge (volt; **ink in Fuel**). No filled pill.
- **Motion:** the edge slides between cells (`motion.pist.tabEdge`).
- **Accessibility:** each cell is a "button, selected" with a 44 minimum hit area. With more than 4 segments, or labels over 12 characters, use a dropdown instead.
- **AX3+:** labels switch to Plex 600 15 sentence case. If they don't fit, the control becomes a vertical list with a leading `check`.

### 3.4 Chips and markers (`LvChip`)

| Kind | Fill | Text | Notes |
|---|---|---|---|
| neutral marker (`2 gün mola`, `3. gün katıldı`, late-sync) | `action.tonal` | `ink.secondary`, `typography.pist.chip` | radius 3, height 16, 6 pt horizontal padding |
| par marker (`Başlangıç hedefi`, `Dönüş hedefi`) | `accent.parContainer` | `accent.onParContainer` | The only amber chip. It describes a person's par, not a result. |
| status (`Par hedefinde`) | transparent, 1 px `ink.secondary` border | `ink.primary` | Volt is not used here. "On par" is not "you". |
| filter chip (Fuel meals, Arena lists) | transparent, 1 px `pist.laneLine` border | `ink.secondary`; selected `ink.primary` with a 1.5 px `ink.primary` border | Height 32, radius 3, hit area 44 |
| disputed / stepped back | `action.tonal` | `ink.secondary` | Wording comes from ARENA_COPY. Never red. |

Chips sit inline after the name. They wrap onto the unit line at AX3+, and they are never truncated; the row grows instead.

### 3.5 Banners (`LvBanner`)

Banners are full-bleed strips. The banner sits at the top of the content (or of the step, in flows), is scrolled into view, and is announced.

- **Structure:** a 3 px leading edge bar, a 20 pt icon, and Plex 15 text. An optional tertiary action sits trailing, or below at AX3+. Padding is 12/16. The background is `bg` with a 1 px `pist.laneLine` top and bottom border, not a filled box.

| Kind | Edge bar | Icon | Example keys |
|---|---|---|---|
| info | `ink.secondary` | `info` | offlineBanner, logBackdateHint |
| error | `state.error` | `errorOutline` | joinError*, logLimitCreate / logLimitEdit |
| sync | `ink.secondary` | `syncOff` | logNotSynced*, logTooOld* (neutral, never red, D-073) |
| success | `ink.primary` | `checkCircle` | logSaved, export ready |

- **Never amber:** amber is par-only.
- **Never volt:** a banner is not "you".
- **Dismissable** banners use a `close` icon (44 hit area). Errors stay until resolved.

### 3.6 Rows

- **Activity row (built):**
  - Bare 26 pt sport icon, title in Plex 600 16, meta in Plex 13 `ink.tertiary`.
  - Trailing value in `pist.rowValue` with the unit in Plex 600 12. Separated by `border.lane`.
  - Day groups use a `pist.label` header followed by a dashed rule.
- **Settings / list row:**
  - 24 pt bare icon and title (Plex 16), with the trailing value in Plex 15 `ink.secondary` and `forward` in `ink.tertiary`.
  - No tiles. Hit area 52. `edit` and `link` appear only as trailing affordances, never as leading decoration.
- **Apple Health source row (HealthKit guidelines):**
  - Label "Apple Health" as plain text, with the generic `health` heart in `ink.primary` or no icon.
  - **Never** imitate Apple's Health app icon (no white tile, no red/pink gradient heart) or use Apple artwork.
  - The status ("Bağlı", last sync time) is trailing, in Plex 15 `ink.secondary`.
  - The same rule applies to the Health primer and to S-014.

### 3.7 Tab-bar lane number

`pist.laneNumberIdle` now resolves to `ink.tertiary` (6.04:1, AA), as governance requested (token v2.0.1). The active one stays `pist.laneNumberActive` (volt, or ink in Fuel).

---

## Part 4: Pist across the app

### 4.1 Fuel (D-017: no race metaphor, no volt, no par)

Fuel keeps Pist's type and line grammar but drops every race graphic.

- **No hero numeral:** the day total is `pist.stat` (34) under a `pist.label` "BUGÜN", never lap or hero size. Calories are never the headline (D-017, DD-016).
- **Grain and lanes:** no grain. No laps or lanes. No finish lines, no amber, and no volt anywhere, including the tab edge and number, which are ink in Fuel (FuelScope).
- **Day screen:**
  - Title "BESLENME" in `pageTitle`, and a date strip as 7 cells, using the same cell grammar as Track. Today gets a 1.5 px `ink.primary` outline instead of volt.
  - Meals use `pist.label` headers ("KAHVALTI", "ÖĞLE", …) followed by a dashed rule.
  - Food rows follow the activity-row grammar with no icon: food name in Plex 16, portion as meta, energy trailing in `pist.rowValue` with the unit "kcal".
- **Macro split (DD-030):**
  - One full-width categorical bar, 8 tall, in the macro colours, with no end line and no target.
  - The legend is Plex 13.
  - The split is never drawn as lanes.
- **Minors (16–17):** no calorie targets, no deficit framing (R-MIN); otherwise the layout is unchanged.
- **Add food:** a primary button using `action.neutral` (ink). Search is a field with a `search` icon and a 1 px underline, not a box.

### 4.2 Profile

- **Header:**
  - The avatar is a 72 pt circle in `pist.runnerOther` with initials in Big Shoulders 28.
  - The name is in `pageTitle`, the handle in Plex 15 `ink.secondary`. The generic avatar is `person`.
- **"Your par" block:**
  - The one painted numeral on this screen. The current weekly par is in `pist.stat`, with the unit in Plex, under a `pist.label` "PAR HEDEFİN".
  - A 2×14 amber finish-line glyph sits before the label. No lap; Home owns the lap.
- **Badges:** `badge` icons in lane cells (3 columns, `border.lane` between them). A locked badge uses `ink.tertiary`. No nutrition badges (DD-016).
- **Settings groups:**
  - Groups are `pist.label` headers followed by settings rows: Hesap · Veri ve izinler · Sağlık kaynakları · Bildirimler · Hakkında.
  - "Hesabı sil" sits last, in destructive text, with no tile.

### 4.3 Onboarding (region → age gate → consents → profile → Health → par → crew)

- **Step chrome:**
  - The step indicator is a lane strip: N cells, completed ones filled `ink.secondary`, the current one with a volt top edge. A `pist.label` reads "ADIM 2/7".
- **Titles:** step questions use Plex 600 28 (sentence case). Uppercase Big Shoulders is too loud for consent and age questions. There is no grain on the region, age and consent steps.
- **Region and age gate:** pickers are settings rows, with the selected one marked by `radioOn`. No volt fill on options.
- **Consents (S-014):**
  - Each purpose is a row with a platform switch (volt when on), using the `consentPurpose*` keys with `{platform}`.
  - Legal text links are tertiary buttons. The legal text itself stays verbatim (D-053/D-054).
- **Health primer:** the generic `health` heart at 48 pt plus the "Apple Health" name in text (3.6). It appears before the system prompt.
- **Par step:** the first appearance of the lap. An empty lap with the amber finish line; `lapTrace` plays once as a lane reveal (0 % fill) to show "this is your lane". Copy comes from PAR_EXPLAINER_COPY. Under Reduce Motion it is static.
- **Crew step:** the join code field is LTR and isolated, in Plex Mono 22 with +0.2em spacing.
- **Sign in (S-002):** the official Sign in with Apple and Google buttons only, never restyled. Their brand rules override Pist.

### 4.4 Crews

- **Crest (`LvCrewCrest`, E2 proposal, approved 2026-11-28):**
  - A square on `surfaceSunken`, radius 3, with a 1 px `pist.laneLine` border.
  - The KIT crew colour (D-036) appears only as a 3 px edge bar on the start side, mirrored in RTL. It reads as the crew's lane colour, with no fill.
  - Initials are Big Shoulders **800** (a bundled weight) in `ink.primary`, at 0.45× the crest size.
  - Sizes: 32 in lists, 40 on challenge headers, 56 on crew home.
  - The crest is decorative (`excludeSemantics`); the crew name next to it carries the label.
  - The crew palette never uses volt or amber (the clay rule, DD-021).
- **Crew home:** the crest at 56 pt, the name in `pageTitle`, and members as a row of 24 pt runner dots with initials. Your dot is volt.
- **Crew Goal:**
  - A **single lane** across the screen, filled in `ink.primary`, not volt (a shared result, not "you").
  - The end mark is `ink.secondary`, not amber; a Crew Goal is not a par (DD-039).
  - The value is in `pist.stat` ("38 / 60 aktif gün").
  - Member contributions appear only by opt-in, as small dots on that lane, in units only.
- **Crew challenges:** the S-221 lane board as built.
- **Feed:**
  - System events use activity-row grammar with a 20 pt icon (`checkCircle` for reaching par, `challenge` for start/finish).
  - Fixed reactions (CHEER/FIRE/CLAP/STRONG) are compact chips with counts. No compose field (R-022).
- **Invite sheet:** an LvSheet with the code in Plex Mono 28, isolated and LTR. A `link` row for "Bağlantıyı paylaş", and `invite` for the system share sheet.
- **Minors:** board rows and Crew Goal dots show only % / rank / outcome / markers (D-069). No unit line, no pause count, no late-join day.

### 4.5 Remaining screens

| Area | Pist treatment |
|---|---|
| Log activity (S-310) | Activity type as a segmented control (3.3), or a list at AX3+. Fields with underline inputs. Banners per 3.5. The primary button saves. |
| Arena list | Rows with crest, name, and kind as a `pist.label`. Trailing: `pist.pct` plus a 60×2 mini lane with a finish tick. |
| Results (FINAL) | The board as built. No medals or confetti. "FINAL" appears as a neutral chip. |
| Empty states | One bare icon at 48 pt in `ink.tertiary`, a Plex 600 20 title, body text, and one primary button. No illustrations. |
| Loading | Skeleton lanes: 2 px `skeleton` lines in row shape. Shimmer is off under Reduce Motion. |
| Account deletion (S-531) | Calm Plex only: no grain, no uppercase titles. Destructive button per 3.1. |
| Light mode | Mono. Lanes in ink at 12 %, you = ink, volt only as text on ink, finish line `#A87400`, no grain. |
| RTL (ar) | Lanes and laps mirror and finish lines move to the left. Numbers are isolated. Arabic text uses IBM Plex Sans Arabic; Big Shoulders is used for Western digits only. |
| AX5 | Lap: ring above the numeral. Board rows become 2 lines. Segmented controls become lists. The tab bar keeps its size and uses the large-content viewer. |

---

## Icons added (v2.0.1)

`info`, `edit`, `link`, `syncOff`, `errorOutline` and `person` are in `system/icons-v2/`, in the same style. That makes 50 SVGs. `apple` and `google` remain the official marks.
