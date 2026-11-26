# Screen → Component Map (v1, Phase 2)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · Phase 2 (D-047)
- **Date:** 2026-11-26
- **Purpose:** to show that the design system covers every v1 screen. Each row lists the template (T1–T11), the main components, and anything screen-specific.
- **Sources:**
  - Screens and states: [SCREEN_INVENTORY.md](SCREEN_INVENTORY.md)
  - Components: [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)
- **States that apply everywhere:**
  - E: `LvEmptyState`
  - L: `LvSkeleton`
  - O: `LvOfflineBanner` with cached content and queued writes
  - X: `LvInlineError`, or `LvFullScreenError` when nothing is cached
  - The columns below note only deviations from these.
- **All screens:** light and dark, EN / TR / AR-RTL, text scale up to 200 %.

## Onboarding and auth (14)

| ID | Screen | T | Components | Notes |
|---|---|---|---|---|
| S-001 | Welcome | T8 | LvNeutralNotice layout, 3 × LvCard, LvButton primary/text | Text-only header `{app_name}` placeholder; no logo (D-032) |
| S-002 | Sign-in method | T3 | LvButton outline ×3 (Apple / Google / email) | Apple button per Apple HIG (system asset, not a brand asset of ours) |
| ~~S-003~~ | ~~Email code~~ | — | — | **Removed** (D-054, D-058) |
| S-004 | Restore account | T7 | LvTimeline, LvButtonPair | §13.2 |
| S-010 | Region | T3 | LvListRow radio list | Unlaunched → S-903 |
| S-011 | Age gate | T3 | LvMonthYearPicker | No default value |
| S-012 | Under 16 | T8 | LvNeutralNotice | Nothing stored server-side |
| S-013 | Guardian consent | T8 | LvNeutralNotice + `[counsel]` band | §13.3 placeholder; no data collection |
| S-014 | Privacy & consents | T3 | LvCard summary, LvToggle ×4 (off) | Marketing not rendered for 16–17 |
| S-015 | About you | T3 | LvTextField, LvChipSelect (units, digits) | No body data fields |
| S-016 | Your activities | T3 | LvChipSelect multi | |
| S-017 | Connect Health | T6 | Primer → S-331 | Skip is equal weight |
| S-018 | How par works | T4 | LvSheet, LvParBar example, LvRuleSummary excerpt | PAR_EXPLAINER_COPY §3.1–3.2 |
| S-019 | Your crew | T3 | LvTextField (code), LvButton tonal (create), text (skip) | 16–17: create → LvLockedRow where R-MIN-1 applies |

## Home (3)

| ID | Screen | T | Components | Notes |
|---|---|---|---|---|
| S-100 | Home | T1 | LvChallengeCard, LvInvitationCard, LvWeekSummary (compact), Fuel summary card with LvPrivacyLine, LvCrewEventItem | Fuel card: totals only; no target for 16–17 |
| S-110 | Notifications | T5 | LvListRow (icon, text, time) | No red badges |
| S-120 | Quick log | T4 | LvSheet, 2 × LvCard (Activity / Food) | Offline: queued |

## Arena (30)

| ID | Screen | T | Components | Notes |
|---|---|---|---|---|
| S-200 | Arena | T1 | LvSegmented, LvChallengeCard, LvCrewCard | |
| S-210 | Invitation detail | T2 | LvInvitationCard (expanded), LvRuleSummary excerpt, LvButtonPair | No countdown |
| S-220 | Challenge detail | T2 | LvChallengeHeader, LvLeaderboardRow (preview), LvListRow actions | |
| S-221 | Leaderboard | T5 | LvLeaderboardRow (all states) | Offline: "Last updated" banner; 16–17 row reduced for others |
| S-222 | Row breakdown | T4 | LvSheet, LvListRow (par, counted, limit, pauses), chips | |
| S-223 | Rules summary | T2 | LvRuleSummary, LvTimeline | Rule version pinned |
| S-224 | Pause days | T4 | LvDayPicker (pause), LvButtonPair | "Your par shrinks to match" |
| S-225 | Result | T2 | LvResultBoard | No loser states |
| S-226 | Leave challenge | T10 | LvDialog | Neutral |
| S-230 | Create: mode | T3 | LvModeCard ×3 | Limits up front |
| S-231 | Create: crew | T3 | LvCrewCard radio list | E: "Create a crew first"; R-MIN-7 |
| S-232 | Create: schedule | T3 | LvDateField, LvChipSelect (duration), LvToggle (late join) | |
| S-233 | Create: activities | T3 | LvChipSelect multi | |
| S-234 | Create: review | T3 | LvListRow summary, LvRuleSummary, LvButton primary | |
| S-240 | Join: time zone | T3 | LvListRow radio | |
| S-241 | Join: metric | T3 | LvChipSelect | |
| S-242 | Join: your par | T3 | LvParHistoryChart, LvChip starter/comeback, LvListRow chooser | Starter clamped for 16–17 (value only, no comment) |
| S-243 | Join: planned days | T3 | LvDayPicker (count), LvDailyLimitNote | Values from engine (D-038, D-042) |
| S-244 | Join: what your crew sees | T3 | LvToggle list, LvCard preview row | 16–17: activity list LvLockedRow |
| S-245 | Join: rules & confirm | T3 | LvRuleSummary, LvButton primary | |
| S-250 | Crews | T5 | LvCrewCard | |
| S-251 | Crew detail | T2 | LvCrewCrest 72, LvMemberRow, LvChallengeCard, LvCrewEventItem | No chat (D-043) |
| S-252 | Create crew | T3 | LvTextField, LvCrestColourPicker | Cap 10 |
| S-253 | Invite | T4 | LvInviteCode | |
| S-254 | Join crew | T3 | LvCrewCard preview, LvButton | X: invalid/expired via LvNeutralNotice |
| S-255 | Members & admin | T5 | LvMemberRow | Remove → LvDialog |
| S-260 | Member actions | T4 | Menu (LvListRow ×2–3) | |
| S-261 | Report | T3 | LvChipSelect, LvTextField (≤ 500, private) | |
| S-262 | Block | T10 | LvDialog | Option to also leave |
| S-263 | Report sent | T8 | LvNeutralNotice | Link to S-523 |

## Track (14)

| ID | Screen | T | Components | Notes |
|---|---|---|---|---|
| S-300 | Track | T1 | LvWeekSummary, LvActivityRow, LvSourceStatusRow, LvListRow (My pars) | |
| S-310 | Log activity | T3 | LvChipSelect (family), LvMeasureField, LvDateField | Offline: queued snackbar |
| S-311 | Activity detail | T2 | LvActivityRow (expanded), LvListRow (counted in) | Merge explanation |
| S-312 | Delete activity | T10 | LvDialog destructive | Effect on challenges stated |
| S-320 | History | T5 | LvSegmented, LvActivityRow, LvCalendar | |
| S-330 | Sources | T11 | LvSourceStatusRow | |
| S-331 | Health primer | T6 | §13.1 | |
| S-332 | Connection result | T8 | LvNeutralNotice + LvListRow grants (Android) | iOS: no denial claims |
| S-333 | No data found | T8 | LvNeutralNotice, LvButton (log manually) | |
| S-334 | Disconnect | T7 | LvDialog with radio, destructive only for delete | |
| S-335 | HC unavailable | T8 | LvNeutralNotice, LvButton (Play Store / manual) | Android |
| S-336 | HC privacy rationale | T6 | Primer content, link to notice | Android; system intent |
| S-340 | My pars | T5 | LvListRow per unit, LvChip comeback | |
| S-341 | Par breakdown | T2 | LvParHistoryChart + data table | Neutral floor wording |

## Fuel (12)

| ID | Screen | T | Components | Notes |
|---|---|---|---|---|
| S-400 | Fuel today | T1 | LvFuelDayHeader, LvMacroLegend, LvMacroSplitBar (opt.), LvMealSection, LvFoodEntryRow, LvPrivacyLine | No target for 16–17; LvTargetDisplay only if adult opted in |
| S-401 | Meal detail | T2 | LvFoodEntryRow, LvButton (copy, save as meal) | |
| S-410 | Food search | T5 | LvSearchField, LvFoodSearchResult | E: "Create a food"; O: recents only |
| S-411 | Barcode scanner | T9 | LvBarcodeViewfinder | |
| S-412 | Portion | T4 | LvPortionSheet | Categorical macros |
| S-413 | Camera primer | T6 | §13.1 | First scan only |
| S-414 | Barcode not found | T8 | LvNeutralNotice, LvButton (create prefilled) | |
| S-420 | My foods | T5 | LvFoodSearchResult | |
| S-421 | Create food | T3 | LvTextField, LvMeasureField ×4 | |
| S-422 | Saved meals | T5 | LvListRow, LvFoodEntryRow | |
| S-430 | Fuel history | T5 | LvCalendar (dots only), weekly averages as text | No good/bad marks |
| S-431 | Personal targets | T11 | LvToggle (off), LvMeasureField with min bound, LvTargetDisplay preview | Adults only; not rendered for 16–17 (D-043, RK-026) |

## Profile and settings (17)

| ID | Screen | T | Components | Notes |
|---|---|---|---|---|
| S-500 | Profile | T1 | LvStatTile, LvBadge (recent), LvListRow (settings) | |
| S-510 | Stats & XP | T5 | LvStatTile, LvXpLedgerRow | Activity only |
| S-511 | Badges | T5 | LvBadge grid | Nutrition badges hidden for 16–17 |
| S-520 | Settings | T11 | LvListRow index | No subscription row rendered |
| S-521 | Privacy & visibility | T11 | LvToggle, LvLockedRow | 16–17 locked items |
| S-522 | Consents | T11 | LvListRow (version, date), revoke → LvDialog | §13.4 |
| S-523 | Safety | T5 | LvMemberRow (blocked), LvListRow (reports) | |
| S-524 | Notifications | T11 | LvToggle per type, quiet hours | 16–17 quiet hours fixed (shown as text) |
| S-525 | Language & units | T11 | LvListRow radio | Region change may need re-consent → S-014 |
| S-526 | Help & legal | T11 | LvListRow links | |
| S-530 | Account | T11 | LvListRow (methods, export, sign out, delete in error text) | |
| S-531 | Delete: what happens | T7 | LvTimeline, LvButton text (export) | §13.2 |
| S-532 | Delete: crews you own | T7 | LvCrewCard + radio (transfer / close) | Only if applicable |
| S-533 | Delete: re-auth | T3 | LvButton outline / LvCodeField | |
| S-534 | Delete: confirm | T7 | LvButtonPair destructive | No guilt copy |
| S-535 | Export data | T8 | LvNeutralNotice, LvButton | |
| S-536 | Signed out / deleted | T8 | LvNeutralNotice | Shows deletion date |

## Global (5)

| ID | Screen | T | Components | Notes |
|---|---|---|---|---|
| S-900 | Offline banner | — | LvOfflineBanner | |
| S-901 | Full-screen error | T8 | LvFullScreenError | |
| S-902 | Update required | T8 | LvNeutralNotice | |
| S-903 | Region not available | T8 | LvNeutralNotice | |
| S-904 | Notification primer | T6 | §13.1 | After the first join, never at launch |

**Count check:** 14 + 3 + 30 + 14 + 12 + 17 + 5 = **95**. This matches SCREEN_INVENTORY. S-003 was later removed by D-058, so **94** screens remain in v1. No v1 screen needs a component outside DESIGN_SYSTEM.md.
