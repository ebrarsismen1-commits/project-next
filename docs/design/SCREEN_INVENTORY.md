# Screen Inventory — B3 (name-independent)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed`
- **Date:** 2026-11-25
- **Flows and rationale:** [UX_ARCHITECTURE.md](UX_ARCHITECTURE.md) · **Tokens/components:** [DESIGN_TOKENS.md](DESIGN_TOKENS.md), [b2/components.html](b2/components.html), [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) · **Screen → component map:** [SCREEN_COMPONENT_MAP.md](SCREEN_COMPONENT_MAP.md)

Legend for states: **E** = empty, **L** = loading (skeleton), **O** = offline, **X** = system error. ✓ = the screen needs a designed state; — = not applicable.
"Minor" = differences for 16–17-year-olds (R-MIN-*). Every screen ships in EN / TR / AR-RTL.

## 1. Inventory

### 1.1 Welcome, auth, onboarding

| ID | Screen | Purpose | E | L | O | X | Minor / notes |
|---|---|---|---|---|---|---|---|
| S-001 | Welcome | Positioning line + 3 cards; Create account / Sign in | — | — | ✓ | — | Name-free header until clearance (D-032) |
| S-002 | Sign-in method | Apple / Google (D-054, no email) | — | ✓ | ✓ | ✓ | Sign in with Apple required if social login exists (AC-010) |
| ~~S-003~~ | ~~Email code / password~~ | **Removed by D-058** (D-054: Apple + Google only) | — | — | — | — | |
| S-004 | Restore account | Shown if a deleted account signs in within 30 days | — | ✓ | ✓ | ✓ | |
| S-010 | Region | Confirm data region | — | — | ✓ | ✓ | Region not launched → S-903 |
| S-011 | Age gate | Month + year, no default | — | — | — | — | Before any health/nutrition data |
| S-012 | Under 16 | Neutral refusal | — | — | — | — | Local flag only; nothing to server |
| S-013 | Guardian consent required | Blocking, per region | — | ✓ | ✓ | ✓ | **[counsel]** placeholder (RK-022) |
| S-014 | Privacy & consents | Layered notice + separate toggles per API purpose | — | ✓ | ✓ | ✓ | No marketing toggle in v1 (D-058) |
| S-015 | About you | Display name, units, digits | — | — | — | ✓ | No weight/height/body goal |
| S-016 | Your activities | Sport families multi-select | — | — | — | — | |
| S-017 | Connect Health | Entry to S-331 (optional) | — | — | — | — | Skip = equal weight |
| S-018 | How par works | Onboarding card + sheet | — | — | — | — | PAR_EXPLAINER_COPY §3.1–3.2 |
| S-019 | Your crew | Join with code / create / skip | — | — | ✓ | ✓ | Minors: invite-only, no discovery (R-MIN-1) |

### 1.2 Home

| ID | Screen | Purpose | E | L | O | X | Minor / notes |
|---|---|---|---|---|---|---|---|
| S-100 | Home | Today: challenges, activity, Fuel (private), crew updates | ✓ | ✓ | ✓ | ✓ | Fuel card shows no target for minors |
| S-110 | Notifications | Invitations, results, safety updates | ✓ | ✓ | ✓ | ✓ | Minors: max 1 challenge notification/day, none 21:00–09:00 (R-MIN-6) |
| S-120 | Quick log sheet | Activity / Food | — | — | ✓ | — | Offline: logging queued |

### 1.3 Arena (challenges and Crews)

| ID | Screen | Purpose | E | L | O | X | Minor / notes |
|---|---|---|---|---|---|---|---|
| S-200 | Arena | Segments: Challenges / Crews | ✓ | ✓ | ✓ | ✓ | |
| S-210 | Invitation detail | Mode, crew, dates, rules summary; Join / Not now | — | ✓ | ✓ | ✓ | Max 2 reminders, no guilt (R-INV-5) |
| S-220 | Challenge detail | Header (par line), my status, actions (log, pause, leave) | — | ✓ | ✓ | ✓ | |
| S-221 | Leaderboard | Rows: on par / behind / starter / hold / not ranked | ✓ | ✓ | ✓ (last updated) | ✓ | Minors: only %, rank, outcome visible to others (R-MIN-2) |
| S-222 | Row breakdown sheet | Par, counted, daily limit, pauses, markers | — | ✓ | ✓ | ✓ | |
| S-223 | Rules summary | Pinned rule version | — | ✓ | ✓ | ✓ | |
| S-224 | Pause days sheet | Pick days; "goal shrinks to match" | — | — | ✓ | ✓ | |
| S-225 | Challenge result | Final board; co-winners (OD-04) | — | ✓ | ✓ | ✓ | No "loser" states (P4) |
| S-226 | Leave challenge | Neutral confirm | — | — | ✓ | ✓ | |
| S-230 | Create: mode | Par Challenge · Consistency Challenge · Crew Goal | — | — | ✓ | — | Limits explained up front (3/user, 3/crew) |
| S-231 | Create: crew | Choose crew | ✓ | ✓ | ✓ | ✓ | R-MIN-7 restriction |
| S-232 | Create: schedule | Duration, start, late join | — | — | — | — | |
| S-233 | Create: activities | Allowed families | — | — | — | — | |
| S-234 | Create: review & publish | Summary | — | ✓ | ✓ | ✓ | |
| S-240 | Join: time zone | PTZ confirm | — | — | — | — | |
| S-241 | Join: metric / unit | Cross-sport templates | — | — | — | — | |
| S-242 | Join: your par | System-derived par + breakdown; comeback; starter chooser | — | ✓ | ✓ | ✓ | Starter values clamped for minors (R-MIN-3) |
| S-243 | Join: planned days | 2–7 with live daily limit | — | — | — | — | Values from C (D-038) |
| S-244 | Join: what your Crew sees | Explicit sharing consent (AC-017) | — | — | — | — | Minors: activity list locked off (R-MIN-2) |
| S-245 | Join: rules & confirm | Pinned rules; Join | — | ✓ | ✓ | ✓ | |
| S-250 | Crews list | Crew cards (KIT identity colours) | ✓ | ✓ | ✓ | ✓ | |
| S-251 | Crew detail | Members, active challenge, events, actions | ✓ | ✓ | ✓ | ✓ | No free-text chat in v1 (UX-3) |
| S-252 | Create crew | Name, crest colour (KIT), invite | — | — | ✓ | ✓ | Cap 10 members (OD-02) |
| S-253 | Invite to crew | Link / code / share sheet | — | ✓ | ✓ | ✓ | |
| S-254 | Join crew (code/link) | Preview crew → join | — | ✓ | ✓ | ✓ (invalid/expired) | |
| S-255 | Members & admin | List, remove member (admin) | — | ✓ | ✓ | ✓ | Admin policy OD-01 |
| S-260 | Member actions menu | Report · Block · (Remove if admin) | — | — | — | — | Also from leaderboard rows and events |
| S-261 | Report | Reason, optional note, send | — | — | ✓ | ✓ | Reporter hidden from the reported user |
| S-262 | Block confirm | Effects explained; also offers Leave crew | — | — | ✓ | ✓ | Silent block |
| S-263 | Report sent | What happens next | — | — | — | — | |

### 1.4 Track

| ID | Screen | Purpose | E | L | O | X | Minor / notes |
|---|---|---|---|---|---|---|---|
| S-300 | Track | Week summary, history entry, sources, my pars | ✓ | ✓ | ✓ | ✓ | |
| S-310 | Log activity | Family → fields → date → save | — | — | ✓ (queued) | ✓ | Backdating hint (R-ACT-3) |
| S-311 | Activity detail / edit | Source, counted in which challenges | — | ✓ | ✓ | ✓ | Duplicate explanation (RK-013) |
| S-312 | Delete activity | Confirm, effect on challenges | — | — | ✓ | ✓ | |
| S-320 | History | List + calendar | ✓ | ✓ | ✓ | ✓ | |
| S-330 | Sources | Apple Health / Health Connect status; manual | — | ✓ | ✓ | ✓ | |
| S-331 | Health pre-permission | Data types, purpose, never-list | — | — | — | — | |
| S-332 | Connection result | iOS: no denial claims; Android: partial grants listed | — | ✓ | ✓ | ✓ | |
| S-333 | No data found | Help + manual CTA | — | — | — | — | |
| S-334 | Disconnect | Keep or delete imported data | — | — | ✓ | ✓ | Consent revocation |
| S-335 | Health Connect unavailable | Install/update or manual | — | — | — | — | Android only |
| S-336 | Health privacy rationale | Required by Health Connect | — | — | — | — | Android only |
| S-340 | My pars | Par per unit, next update, comeback status | ✓ | ✓ | ✓ | ✓ | |
| S-341 | Par breakdown | 4-week history → par, floor, change band | — | ✓ | ✓ | ✓ | Neutral wording for floor ("uses your longer history") |

### 1.5 Fuel (private)

| ID | Screen | Purpose | E | L | O | X | Minor / notes |
|---|---|---|---|---|---|---|---|
| S-400 | Fuel today | Meals, inline "+", day totals, lock line | ✓ | ✓ | ✓ (queued) | ✓ | Minors: no targets anywhere |
| S-401 | Meal detail / edit | Items, edit, copy, save as meal | ✓ | — | ✓ | ✓ | |
| S-410 | Food search | Recents/favourites first, then database | ✓ (no results → create) | ✓ | ✓ (recents only) | ✓ | |
| S-411 | Barcode scanner | Camera scan | — | ✓ | ✓ (lookup queued) | ✓ | |
| S-412 | Portion sheet | Unit chips, stepper, macro preview | — | — | — | — | Categorical macro colours (DD-024) |
| S-413 | Camera pre-permission | Why the camera is needed | — | — | — | — | Only on first scan |
| S-414 | Barcode not found | Create custom food prefilled | — | — | — | — | |
| S-420 | My foods | Custom foods list | ✓ | ✓ | ✓ | ✓ | |
| S-421 | Create custom food | Name, serving, energy, macros | — | — | ✓ | ✓ | |
| S-422 | Saved meals | Create/edit saved meals | ✓ | ✓ | ✓ | ✓ | |
| S-430 | Fuel history | Calendar, weekly averages (neutral) | ✓ | ✓ | ✓ | ✓ | No "good/bad day" marks |
| S-431 | Personal targets (adults, optional) | Energy/macros, neutral display | — | — | ✓ | ✓ | **Not available to minors**; D-043: off by default, no remaining/over wording, minimum bound from E/C health-safety review (RK-026) |

### 1.6 Profile and settings

| ID | Screen | Purpose | E | L | O | X | Minor / notes |
|---|---|---|---|---|---|---|---|
| S-500 | Profile | Stats, XP, badges, settings entry | ✓ | ✓ | ✓ | ✓ | |
| S-510 | Stats & progression | Activity stats, personal XP ledger (D-040) | ✓ | ✓ | ✓ | ✓ | Activity only |
| S-511 | Badges | Personal badges | ✓ | ✓ | ✓ | ✓ | Nutrition badges hidden for minors (R-MIN-4) |
| S-520 | Settings | Index | — | — | — | — | Reserved (not rendered) subscription slot |
| S-521 | Privacy & visibility | What Crews see, profile visibility | — | ✓ | ✓ | ✓ | Minors: locked toggles shown as locked with reason |
| S-522 | Consents | Each consent, version, revoke | — | ✓ | ✓ | ✓ | Revoke → offer deletion of affected data |
| S-523 | Safety | Blocked members, my reports | ✓ | ✓ | ✓ | ✓ | |
| S-524 | Notifications | Per-type toggles, quiet hours | — | ✓ | ✓ | ✓ | Minors: fixed quiet hours |
| S-525 | Language, region, units, digits | Locale settings | — | — | — | ✓ | Region change may need re-consent |
| S-526 | Help & legal | Privacy notice, terms, rules versions, contact | — | ✓ | ✓ | ✓ | |
| S-530 | Account | Sign-in methods, export, delete, sign out | — | ✓ | ✓ | ✓ | |
| S-531 | Delete: what happens | 30-day window, anonymised rows, Health note | — | — | ✓ | — | |
| S-532 | Delete: crews you own | Transfer or close | ✓ | ✓ | ✓ | ✓ | Only if applicable |
| S-533 | Delete: re-authenticate | Apple / Google / email code | — | ✓ | ✓ | ✓ | |
| S-534 | Delete: confirm | Single destructive action | — | ✓ | ✓ | ✓ | No guilt copy |
| S-535 | Export data | Request JSON export | — | ✓ | ✓ | ✓ | |
| S-536 | Signed out / deleted | Confirmation | — | — | — | — | |

### 1.7 Global

| ID | Screen | Purpose |
|---|---|---|
| S-900 | Offline banner | Non-blocking, global |
| S-901 | Full-screen error | Unrecoverable load errors with retry |
| S-902 | Update required / maintenance | Neutral, with status link |
| S-903 | Region not available | From S-010 |
| S-904 | Notification permission pre-prompt | In context, after first challenge join; never at launch |

**Count:** 95 screens and sheets, 94 after S-003 was removed (D-058) (14 onboarding · 3 Home · 30 Arena · 14 Track · 12 Fuel · 17 Profile · 5 global), excluding system dialogs. No paywall or subscription screen is in v1 (D-021).

## 2. Screens that differ for 16–17-year-olds (summary)
S-019/S-231/S-254 (invite-only, R-MIN-1/7) · S-100/S-400/S-430 (no Fuel targets) · S-431 (not available) · S-221/S-244/S-521 (sharing locked, R-MIN-2) · S-242 (clamped starter par, R-MIN-3) · S-110/S-524 (notification limits, R-MIN-6) · S-511 (no nutrition badges, R-MIN-4). None of these screens says "because you are under 18". Locked items say "Not available on your account".

## 3. Permission purpose strings — drafts (AC-014; B owns wording, E checks accuracy)

| Key | Draft (EN) |
|---|---|
| `NSHealthShareUsageDescription` | "Reads your steps, workouts, activity time and distance so they count in your history and in the challenges you join. Never used for ads or sold." |
| `NSHealthUpdateUsageDescription` | **Not requested**: v1 is read-only (D-019). |
| `NSCameraUsageDescription` | "Uses the camera to scan food barcodes. No photos are saved." |
| `NSMotionUsageDescription` | **Not requested**: steps come from Apple Health. |
| Notifications (pre-prompt S-904) | "Get a heads-up when a crew challenge starts or ends. You can choose which ones." |
| Health Connect rationale (S-336) | Plain-language summary of the same purposes + link to the full privacy notice. |

TR and AR versions are written natively (AR needs a native copywriter; escalated earlier as external/spend).

## 4. Out of scope for v1 (explicitly not designed)
Paywall/subscription screens · logo/wordmark/app icon/splash with name (D-032) · public discovery of Crews or people · free-text chat · prizes (5.3) · live GPS route maps (D-019) · watch apps.
