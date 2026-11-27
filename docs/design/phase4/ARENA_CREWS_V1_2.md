# Arena and Crews — Phase 4 screens in v1.2 "Night track"

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · Phase 4 (D-067). Engineering 2 implements it.
- **Date:** 2026-11-27
- **Board:** [../system/arena-board.html](../system/arena-board.html)
- **Copy:** the keys live in the shared [../phase3/l10n](../phase3/l10n) ARB files; the review table is [ARENA_COPY.md](ARENA_COPY.md).
- **Built on:**
  - CHALLENGE_RULES rules-1.1.0: §3.2, §5 (incl. R-MIN), §6.3, §7–9, §10.2–10.6, §10.10, §13.
  - API_CONTRACT §4 (visibility, markers).
  - openapi `/crews/*` (invite links, fixed-set reactions, no chat).
  - MODE_NAMING (no "race").
  - PAR_EXPLAINER_COPY §3.
  - Tokens v1.2 (D-064/D-065).
  - D-017, D-043.
- **Unchanged rules:**
  - Amber marks par only.
  - Volt is the accent, and never appears in Fuel.
  - No cards.
  - KIT colours only on the crest.
  - No chat.
  - No public discovery.
  - No loss framing.

## 1. Arena visual rules

| Element | Rule |
|---|---|
| Board bar `LvBoardBar` (8 px, radius 4) | Track `line.default`. Fill `ink.secondary` for others, **volt for you only**. An amber par tick (2 px, glow in dark) sits at the end of every bar. The fill never passes the tick (DD-029). Ranks are never colour-coded |
| Your challenge hero | `LvParHero` (challenge variant): volt fill, amber tick 3 px |
| On par | Chip `boardOnPar` + check icon on `brand.primaryContainer`. Never colour alone |
| Markers `LvMarkerChip` | `STARTER` / `COMEBACK` use `parContainer` / `onParContainer` (par-related). `LATE_JOIN`, `PAUSED n`, `STEPPED_BACK`, `DISPUTED` use `surfaceSunken` / `ink.secondary`. Every chip has text |
| Crew identity | `LvCrewCrest` (square, radius 6, KIT colour + initials in `onCrew`). Measured: dark ≥ 7.3:1, light ≥ 4.88:1. Only on crests, never on bars or rows |
| Crew Goal meter | 12 px, track `line.default`, **fill `ink.primary`**: a shared goal, not a personal par, so no volt or amber. Reached = full fill + text + check |
| Reactions | Fixed set (CHEER, FIRE, CLAP, STRONG) as glyph + count in a `surfaceSunken` pill (32 h, 44 hit). No free text. Never on nutrition content |

## 2. Arena home (S-200)
- **Header:**
  - Title "Arena" with a `+` that opens Create. At the limit, the `+` is disabled with the reason `arenaLimitUser` / `arenaLimitCrew` (R-CRE-4).
  - `LvSegmented` [`arenaTabChallenges` | `arenaTabCrews`].
- **Challenges segment**, sections in `LvListGroup`s:
  1. **Invitations** (only if any): crest + `inviteFrom(name)` + mode · dates. Trailing: tonal `inviteJoin` and text `actionNotNow`. No countdown (R-INV-5).
  2. **`arenaActive`:** `LvChallengeRow`: crest 40, title 16/700, meta mode · `challengeDaysLeft`. Trailing: your % `numeric.score`, a mini bar (volt fill, amber tick) and your rank `label` "2/6". Crew Goal shows the crew % instead of a rank.
  3. **`arenaUpcoming`:** row with `arenaStartsOn(date)`. If your setup is incomplete, the chip `arenaSetupNeeded` opens the join flow (R-JOIN-3).
  4. **`arenaFinished`** (last 5 + "Tümü"): the outcome in ink, never red: `resultOnPar` / `resultPercent(percent)` / `crewGoalReachedShort` / `crewGoalNotReached(percent)` / `resultNoResult`.
- **Empty states:**
  - No crew: `arenaEmptyNoCrewTitle` / `Body`, primary `crewCreate`, text `crewJoinWithCode`.
  - Crew but no challenge: `arenaEmptyTitle` / `Body`, primary `createChallenge`.
- **Crews segment (S-250):** `LvCrewRow`: crest 40 + name + `crewMembers(count)` ("6/10 üye") + the active challenge line + chevron. Footer: primary `crewCreate`, text `crewJoinWithCode`.

## 3. Create a challenge (S-230 → S-234): full screen, no tab bar, "Adım n/4"
| Step | Content |
|---|---|
| 1 Mode | Three radio rows (72 h): icon tile + name 17/700 + descriptor (`modeParDesc` / `modeConsistencyDesc` / `modeCrewGoalDesc`). Each has a "Nasıl çalışır?" link to the rules sheet (§7). Below: `createLimitsNote` |
| 2 Crew + template | Crew radio list (crests). Template chips: Par "Hareket et" / "Sadece dakika"; Crew Goal "Aktif günler" / "Dakikalar". **Crew Goal:** `createPledge` stepper (1–6 days or 30–420 min per week; max 5 days for minors). Name field (3–40, `createNameHelp`) |
| 3 Schedule | Duration chips from the template (the default pre-selected). Start date (tomorrow to +30 days, `createStartHelp`). Toggle `createLateJoin` (on) + `createLateJoinHelp(day)` with the computed cutoff |
| 4 Review | Summary list + `createInviteNote` + primary `createPublish`. Then `createPublished` + the share actions (§6.2) |

Errors: `createNameError`, `createNameModeration` (neutral). At the limit, step 1 Continue is disabled with the reason.

## 4. Join (S-210 → S-245): full screen, "Adım n/5"
| Step | Content |
|---|---|
| Invitation | Crest + name (`onboardingTitle`), mode descriptor, dates, up to 6 avatars + "+n", the first 3 rules + "Tüm kurallar". Primary `inviteJoin`, text `actionNotNow`. Late join: banner `joinLateBanner` (R-LATE-2) |
| 1 Time zone | Pre-filled; `joinTzHelp` (locked for the challenge) |
| 2 Unit (Par / Consistency) | Unit chips with icons; `joinUnitHelp` |
| 3 Your par | **Par:** `LvParHero` preview "Par hedefin: 39.300 adım / hafta" + `joinParLocked` + toggle `joinComeback` (no reason asked; when used, disabled with `joinComebackUsed(date)`). No history → `joinStarterTitle` + 3 levels (`joinStarterLight` / `Medium` / `Strong`) with values; minors clamped with no age mention. **Consistency:** system days-par line + `joinDaysParHelp`. **Crew Goal:** pledge + your active-day rule |
| 4 Planned days (Par) | Day count 2–7 → live note "5 aktif günle günde en fazla 15.700 adım sayılır." (engine values) + `joinPlanHelp` |
| 5 What your crew sees | "Ekibin görür" list (%, rank, par and unit, pause count, markers) / "Yalnızca sen görürsün" (counted detail, reasons). Toggles default **off**: `joinShareActivities`; Crew Goal `joinShareContribution`. **16–17:** both `LvLockedRow`. `rulesVersion(version)`. Primary `joinConfirm` |

## 5. Challenge detail (S-220 → S-226)
**Header:**
- Back; menu with Kurallar · Mola günleri · Ayrıl · (creator, before start) İptal.
- Mode label, title, crew chip, dates, days left.
- Your hero: % mega, `homeHeroProgress`, bar, `challengeTodayCap(value)`, your markers.
- Link `boardHowScored` (R-VER-4).

**Board (S-221):** `LvBoardRow` (≥ 64 h).

| Slot | Content |
|---|---|
| Rank | `numeric.row` + chip `boardShared` on ties (R-PGR-5); unranked shows "–" |
| Avatar | 32 initials; you get a 2 px volt ring + chip `boardYou` |
| Name | 16/600; secondary: unit · par |
| End | % (max "%100"; the E3 110 % flag follows PAR_EXPLAINER §4) |
| Below | Bar + markers: `markerStarter`, `markerComeback`, `markerLateJoin(day)`, `markerPaused(count)`, `markerDisputed`, `markerSteppedBack` |

- Unranked rows go under `boardNotRanked`. At 100 % the row shows the `boardOnPar` chip, and everyone at 100 % is rank 1 with `boardShared`.
- **Tap a row →** breakdown sheet (S-222) with par/week, window target, counted, daily cap, pause count, one help line per marker (`markerStarterHelp` …) and the rule version. Others' rows show only Crew-visible fields (API §4).
- **Reactions:** long-press or "…" opens the 4 glyphs. No self-reaction. No reaction notifications 21:00–09:00.
- **Wording:** no red, no "son", no "geride".

**Crew Goal (mode 3):**
- `LvCrewGoalMeter` (ink) + `crewGoalProgress(done, goal)` + % mega + `crewGoalPledge(p)` · days left.
- Reached early: `crewGoalReached(day)`. If a late joiner pushes it back under: `crewGoalReopened`, with no blame.
- **Members show status only:** `memberParticipating` / `memberPaused(count)` / `memberSteppedBack` / `memberLeft`.
- **Amounts only for members who opted in** (small "12 gün", no bar).
- Your own line is always visible to you: `crewGoalYours(mine, share)` + `crewGoalCapNote` at 1.5×.
- No ranking.

**Pause (S-224):**
- Sheet with a calendar of the remaining days. Today is selectable only if nothing has been counted today.
- `pauseLeft(count)`, `pauseHelp`, primary `pauseConfirm`.

**Leave (S-226):**
- Dialog `leaveTitle` / `leaveBody` (no rejoin; Crew Goal contributions stay), destructive `leaveConfirm`, text `actionCancel`.
- Option `stepBackOption` leads to `stepBackBody` (neutral; suggests a professional; no medical claims).

**Result (S-225):**
- `resultOnPar` / `resultPercent(percent)` + `resultCoWinners(count)` + the frozen board + `boardHowScored`.
- The amber tick brightens once. No confetti, no losers.
- Crew Goal: `crewGoalReachedShort` / `crewGoalNotReached(percent)`.
- No ranking: `resultNoResult`.

## 6. Crew (S-251 → S-263)
**Detail:**
- Crest 72 + name + `crewMembers`.
- Pills: primary `crewInvite`, tonal `createChallenge`.
- Active challenges.
- Members: avatar + name + role chip `crewFounder` + "…" menu (Report · Block · admin Remove).
- `crewFeed`: **system events only**: `feedJoined(name)`, `feedChallengeStarted(name)`, `feedChallengeEnded(name)`, `feedReachedPar(name)`, `feedCrewGoalReached`. Each has reactions. **No compose field** (R-022).
- Footer: text `crewLeave` (ink) → dialog `crewLeaveBody`.
- Only you in the crew: `crewEmptyTitle` + `crewInvite`.

**Invite sheet:**
- Code in `numeric.display` 48, LTR, grouped "KD7Q-29XM".
- `crewInviteExpires(date)`.
- Primary `crewShareLink` (system share with `crewShareMessage(crew, link)`); text `crewCopyCode` → snackbar `crewCodeCopied`.
- Note `crewInviteNote`.
- At 10 members, disabled with the reason `crewFull`.

**Join with code:**
- 8-char field (uppercase, paste).
- Preview: crest + name + count, **no member list**.
- Primary `crewJoinConfirm`.
- Errors: `crewCodeInvalid` / `crewCodeExpired` / `crewFull`.

**Moderation:**
- `reportAction`, `blockAction`, admin `removeAction`. Remove is disabled mid-challenge with the reason `removeNotDuringChallenge` (R-REM-2).
- **Report:** reasons `reportReasonHarassment` / `Spam` / `Inappropriate` / `Cheating` / `Other`; private note ≤ 500 (`reportNoteHelp`); `reportAnonymous`; primary `reportSend` → notice `reportSentTitle` / `Body`.
- **Block:** dialog `blockTitle(name)` / `blockBody`, destructive `blockConfirm`, checkbox `blockAlsoLeave`.
- **Activity disputes:** `disputeFlag` (ANTI_CHEAT). Minors: flags visible only to the flagged user (R-MIN-5).

## 7. Rules sheets (S-223)
- Large sheet. `rulesTitle` + numbered rules:
  - Par: `rulesPar1`–`6` (§7.7).
  - Consistency: `rulesCons1`–`5` (§8.7).
  - Crew Goal: `rulesCrew1`–`4` (§9.7).
- Footer `rulesVersion(version)` + `rulesPinned`, plus a link to the S-018 explainer.
- No "race" anywhere.

## 8. 16–17 variants (never mention age; locked items read "Hesabında kullanılamıyor")
| Where | Difference |
|---|---|
| Create | Crew Goal pledge max 5 days. R-MIN-7 server-side → `createBlockedMinor` |
| Join | Par and starter bounds clamped (values only). Both sharing toggles locked |
| Board (others viewing a minor) | % · rank · outcome · markers (no `SELF_CONFIRMED`). No unit/par line, no activity list, no amounts |
| Disputes | Flags visible to that user only |
| Notifications | None 21:00–09:00, max 1/day (fixed) |
| Everyone | No nutrition in Arena (D-017); no discovery |

## 9. Acceptance
1. Amber appears only on par ticks, par lines and par markers. Volt marks only you and actions. The Crew Goal meter is ink.
2. No colour-coded ranks, no red, no "behind" wording. Ties show "Ortak"; at most 100 % unless the E3 flag is on.
3. The Crew Goal shows member amounts only if they opted in; your cap note is visible only to you.
4. No compose field in Crews; reactions from the fixed set only.
5. The invite code stays LTR in RTL; the join preview shows no member list.
6. Minor captures show locked toggles and the reduced projection.
7. Captures in dark, light, ar and AX5: Arena home, Par detail, Crew Goal detail, create step 1, join steps 3 and 5, crew detail, invite sheet.
