# UX Architecture — B3 (name-independent)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · information architecture, navigation and key flows. Wireframes come next, after approval.
- **Date:** 2026-11-25
- **Scope (governance, 2026-11-25):** the 5 tabs; onboarding with the 16+ age gate and regional consent; HealthKit / Health Connect permission flows; account deletion; Crew moderation (report/block); free tier with **no paywall screens**. Name-independent (D-032), no spend.
- **Built on:** D-006 (tabs), D-007, D-008, D-017, D-019, D-021, D-025, D-027, D-031, D-035–D-041 · CHALLENGE_RULES §5, §5.5 (R-MIN), §7–9 · PRIVACY_BY_DEFAULT §3, §5, §7, §8 · HEALTH_PLATFORM_INTEGRATION §4 · APPLE_COMPLIANCE_MATRIX AC-002/004/010/014/015/017/018 · DESIGN_TOKENS
- **Screen list:** [SCREEN_INVENTORY.md](SCREEN_INVENTORY.md) (IDs `S-xxx` are used below)

> **Evidence label.** Everything here is design reasoning, not user research. Task-time targets are hypotheses to test (G1 interviews, E3). Legal and regional items marked **[counsel]** depend on RK-020 / RK-022 and must not be treated as settled.

---

## 1. UX principles for v1

1. **"Where do I stand today?" first.** Home answers it in one screen, without scrolling for the first active challenge.
2. **Fast nutrition logging.** Repeat foods in ≤ 3 taps, a new food in ≤ 6 taps from any tab (hypothesis targets; see §5.5).
3. **Understandable scoring.** Every score is one tap away from its breakdown (par, counted, daily limit, pause).
4. **Private by default** (D-008). Fuel is never visible to others and never connected to Arena (D-017). Crew visibility is explained before it starts (CHALLENGE_RULES §5.4 step 5).
5. **No pressure mechanics.** No streak-loss shaming, no countdown urgency, no guilt copy, no paywalls (v1 free tier, D-021).
6. **Every screen ships in EN, TR and AR (RTL)** at default and largest accessibility text sizes (DD-014, DESIGN_TOKENS §6).
7. **16–17-year-olds get stricter defaults** (R-MIN-*), without the UI calling attention to their age.

---

## 2. Information architecture

### 2.1 Tab bar (D-006)

| Tab | Job | Primary content | Primary action |
|---|---|---|---|
| **Home** | Today at a glance | Active challenges (par lines), today's activity, today's Fuel summary (private), crew updates | Log activity · Log food |
| **Arena** | Challenges and Crews | My challenges (active / upcoming / finished), invitations, Crews, create a challenge | Create challenge |
| **Track** | Activity logging and history | Log activity, history, sources (Health connections), my pars | Log activity |
| **Fuel** | Nutrition logging (private) | Today by meal, add food, day totals, history | Add food |
| **Profile** | Me, progress, settings | Personal stats, XP and badges (personal), settings, privacy, safety, account | — |

**Why Crews live in Arena, not Profile.** The PRD draft listed Crews under Profile. Crews exist to run challenges, and the Crew card links straight to its active challenge. Putting them in Arena keeps the social and competitive layer in one place, and leaves Profile private. **Decided: D-043 (UX-1); PRD §2 updated by governance.**

### 2.2 Global elements
- **Quick log (＋)**: available on Home, Track and Fuel headers. A sheet offers "Activity" / "Food". It is not a sixth tab: a tab bar with an action in the middle hides meaning for VoiceOver users and breaks the 5-tab decision.
- **Notifications inbox**: a bell on Home only (invitations, challenge results, safety updates).
- **Offline banner**: global, non-blocking (§6).

### 2.3 Navigation map

```mermaid
flowchart TD
  W[Welcome S-001] --> AU[Sign in / Create account S-002–S-004]
  AU --> OB[Onboarding S-010–S-019]
  OB --> H

  subgraph Tabs
    H[Home S-100]
    A[Arena S-200]
    T[Track S-300]
    F[Fuel S-400]
    P[Profile S-500]
  end

  H --> CHD[Challenge detail S-220]
  H --> NI[Notifications S-110]
  H --> QL[Quick log sheet S-120]

  A --> MC[My challenges S-200]
  A --> INV[Invitations S-210]
  A --> CR[Crews S-250]
  A --> CC[Create challenge S-230–S-234]
  MC --> CHD
  INV --> JN[Join setup S-240–S-245]
  CHD --> LB[Leaderboard + row breakdown S-221/S-222]
  CHD --> RU[Rules summary S-223]
  CR --> CRD[Crew detail S-251]
  CRD --> CRI[Invite S-253]
  CRD --> MOD[Report / block S-260–S-263]

  T --> LA[Log activity S-310]
  T --> HI[History S-320]
  T --> SRC[Sources / Health S-330–S-336]
  T --> PAR[My pars S-340]

  F --> FT[Today S-400]
  FT --> FS[Food search S-410]
  FS --> PO[Portion sheet S-412]
  FS --> BC[Barcode S-411]
  FT --> CU[Custom foods & meals S-420–S-422]
  F --> FH[Fuel history S-430]

  P --> ST[Stats & progression S-510]
  P --> SET[Settings S-520]
  SET --> PRV[Privacy S-521]
  SET --> CON[Consents S-522]
  SET --> SAF[Safety: blocked & reports S-523]
  SET --> ACC[Account S-530]
  ACC --> DEL[Delete account S-531–S-534]
  ACC --> EXP[Export data S-535]
```

### 2.4 Content hierarchy per tab

**Home (S-100)**
1. Header: greeting (no name pressure), date, bell, quick log.
2. Active challenges: up to 3 compact par cards (header component), sorted by days left. Each shows % of par, the par line and one factual line ("2 sessions to par · 4 days left").
3. Today's activity: counted today vs. daily limit in the active challenges (no new metric).
4. Fuel today: private card, "1,850 kcal · 96 g protein logged". **Adults:** shows a personal target only if the user turned one on (off by default, D-043), written neutrally ("of 2,200"), never "remaining" or "over"; the minimum allowed target comes from E/C's health-safety review (RK-026). **16–17:** no target, ever. The Fuel card never sits inside or next to a challenge card (D-017); the separator and the lock line make the boundary clear.
5. Crew updates: neutral events ("Ana reached par", "New challenge starts Monday"). No "X is beating you".

**Arena (S-200)**: segmented control *Challenges | Crews*.
- Challenges: Invitations (if any) → Active → Upcoming → Finished. Create button.
- Crews: list of Crew cards (KIT identity colours) → Crew detail.

**Track (S-300)**: Log activity button; this week summary (by unit, no ranking); History list; Sources (Health status chip); My pars.

**Fuel (S-400)**: date switcher; meals (Breakfast, Lunch, Dinner, Snacks; renamable); each meal has an inline "+"; day totals (energy + 3 macros, categorical colours); lock line "Private · never counted in challenges"; History.

**Profile (S-500)**: personal stats (activity only); XP and badges (personal, D-040; nutrition badges hidden for 16–17 per R-MIN-4); Settings.

---

## 3. Onboarding (S-010 – S-019)

Order matters: age and consent come **before** any health or nutrition data is entered (PRIVACY_BY_DEFAULT §7).

| Step | Screen | Content and rules |
|---|---|---|
| 0 | S-001 Welcome | One line of positioning ("Everyone aims for their own par.") and 3 short cards (Every sport counts · Better with your crew · Fuel stays private). Buttons: *Create account* / *Sign in*. Name-free placeholder header until clearance. |
| 1 | S-002 Sign-in method | Sign in with Apple (required if any social login is offered, AC-010), Google (Android/iOS), email. Email = passwordless code or password (E decides). |
| 2 | S-010 Region | Pre-filled from store country; the user confirms. Sets `data_region` → which consent texts, minimum age and features apply (PRIVACY_BY_DEFAULT §8). If the region is not launched: neutral "Not available in your region yet" (no waitlist capture in-app without consent). |
| 3 | S-011 Age gate | Month + year pickers, **no pre-filled default, no hint of the "right" answer**. One line explains why ("We ask so we can apply the right protections"). |
| 3a | S-012 Under 16 | Neutral refusal: "Sorry, you need to be 16 or older to use the app." No retry hint; a local non-identifying flag blocks immediate retry; nothing is sent to the server. |
| 3b | (16–17) | No separate screen. Sets `is_minor`; stricter defaults apply silently. **[counsel]** If the region requires guardian consent, insert **S-013 Guardian consent required** (blocking; copy and mechanism by counsel). |
| 4 | S-014 Privacy & consents | Layered notice: short summary first, full text one tap away (versioned per region). **Separate toggles**, each explained in one line: (a) processing of health-related data (*required* to use Track/Fuel; Track/Fuel stay locked without it), (b) optional product analytics (**off by default**), (c) marketing email (**off by default; hidden for 16–17**). No "Accept all" that hides choices; "Continue" is enabled once (a) is decided. |
| 5 | S-015 About you | Display name (shown to your Crew; no real name needed), units (metric/imperial), digits (Western/Eastern Arabic, AR locales). **No weight, height or body goal asked.** |
| 6 | S-016 Your activities | Multi-select of sport families (walking, running, cycling, swimming, strength, Pilates/yoga, classes, team sports, other). Used for default units and suggestions only. |
| 7 | S-017 Connect Health (optional) | Pre-permission explainer → system sheet (§4). *Skip for now* is equal in size and weight to *Connect*. |
| 8 | S-018 How par works | The onboarding card from PAR_EXPLAINER_COPY §3.1 → "How it works" sheet. Explains starter par if no history. |
| 9 | S-019 Your crew | *Join with invite link/code* · *Create a crew* · *Skip*. Equal weight. Skip lands on Home with an empty state that explains Crews. |

- **Interruptions:** progress is saved after each step; the age gate result is final for the session.
- **No paywall, no trial offer, no rating prompt** anywhere in onboarding.
- **Language:** language follows the device; switchable in onboarding header (globe icon) because region ≠ language (e.g. Arabic speakers in Europe).

---

## 4. Health permission flows (D-019; AC-014, AC-015, AC-016; GP Health Connect)

### 4.1 Data requested (only these)
Steps · workouts · activity duration · distance (+ source metadata). **Read-only.** No heart rate, sleep, weight or nutrition in v1.

### 4.2 iOS — HealthKit
1. **S-331 Pre-permission explainer** (shown from onboarding or Track → Sources): lists the 4 data types in plain words, what they're used for ("to count your activity in your own challenges and history"), what we never do ("never for ads, never sold, never shared beyond the progress you choose to share with your Crew"), and that it can be changed any time in Settings and in the Health app.
2. System HealthKit sheet (per-type toggles, controlled by iOS).
3. **S-332 Result**:
   - HealthKit does not reveal read denials (AC-015). So the app never says "you denied access". It says: "Connected. If workouts don't appear within a few minutes, check which data types are allowed in Health → Sharing → Apps."
   - First sync progress (non-blocking), then a summary "Found 14 workouts from the last 28 days" (used for par calibration).
4. **Nothing appears after sync** → S-333 *No data found* help: manual logging CTA plus how to check permissions. No blame.
5. **Revoke:** Track → Sources → Apple Health → *Disconnect* → S-334 asks: keep or delete imported data (consent revocation, PRIVACY_BY_DEFAULT §3), and explains how to remove access in the Health app.

### 4.3 Android — Health Connect
1. **Availability check:** if Health Connect isn't installed/updated (older Android) → S-335 explains and offers the Play Store link, or manual logging.
2. **S-331 Pre-permission explainer** (same content).
3. Health Connect permission screen (system). Our **privacy rationale screen** (required by Health Connect) = S-336, reachable from the system dialog's privacy link: a short, plain-language summary plus the full privacy notice.
4. **S-332 Result**: Health Connect *does* report grants. Partial grant → list what's on/off with *Change* (deep link to Health Connect settings). Denied → "No problem. You can log activities by hand." + manual CTA.
5. **Revoke**: same as iOS (S-334).

### 4.4 Rules for both
- Asked **in context**, never at first launch before the user knows why.
- Denial never blocks the app; manual entry is a full alternative (CHALLENGE_RULES §5.2 item 4).
- Purpose strings (AC-014) are owned by B: drafts in SCREEN_INVENTORY §3.
- Device data is not automatically fraud-proof (D-019); the UI never marks manual entries as "less valid".

---

## 5. Key task flows

### 5.1 Join a Par Challenge (CHALLENGE_RULES §5.4)
Invitation (S-210) → *Join* → S-240 time zone (pre-filled) → S-241 metric/unit (cross-sport templates) → S-242 **your par** (system-derived, with breakdown; *comeback* toggle; starter par chooser if no history) → S-243 planned active days 2–7 with the resulting daily limit shown live (D-038 values from C) → S-244 **What your Crew will see** (explicit sharing consent, AC-017; for 16–17 the activity list toggle is shown locked off with "Not available on your account", R-MIN-2) → S-245 rule summary (pinned version) → Joined.

### 5.2 Create a challenge
Arena → Create → S-230 choose mode (Par Challenge · Consistency Challenge · Crew Goal; each with a one-line explainer) → S-231 choose Crew → S-232 duration (14/21/28/42), start date, late join on/off → S-233 allowed activity families → S-234 review & publish. Limits (3 per user / 3 per Crew, D-033) explained at the entry point, not as an error at the end.

### 5.3 Log an activity (manual)
Quick log → Activity → S-310: family → duration / distance / steps / sessions (fields depend on the family) → date/time (backdating limit R-ACT-3 shown as a hint) → *Save*. Feedback shows only factual effects ("Counts in 2 challenges · today's limit: 45 of 100 min").

### 5.4 Pause days
Challenge detail → *Pause days* → choose days (future or today) → confirm "Your goal for this challenge shrinks to match. No reason needed." (P4).

### 5.5 Fast food logging (priority flow)
Target hypotheses (validate in usability tests, §8): **repeat food ≤ 3 taps · searched food ≤ 6 taps · barcode ≤ 4 taps + scan**.

| Path | Taps (from Fuel tab) |
|---|---|
| Meal "+" → **Recent** item → (portion pre-filled with last used) → *Add* | 3 |
| Meal "+" → type 3–4 letters → result → portion → *Add* | 5–6 |
| Meal "+" → *Scan* → (scan) → confirm portion → *Add* | 4 + scan |
| Meal "⋯" → *Copy from yesterday* → *Add all* | 3 |
| Meal "+" → *Saved meal* → *Add* | 3 |

- Search results order: recent & favourites first, then the food database (source per FOOD_DATA_SOURCES, E1), clearly labelled when data is user-created.
- **Portion sheet (S-412):** unit chips (g, piece, cup, serving), stepper, live macro preview (categorical colours, no judgement).
- **Barcode not found** → *Create custom food* pre-filled with the barcode.
- Barcode and search are **free** (D-021).

### 5.6 Crew moderation: report and block (AC-002, RK-005)
Entry points: long-press / "⋯" on a crew member row, on a crew event, or on a leaderboard row (S-260).

| Action | Flow | Effect |
|---|---|---|
| **Report member or content** | S-261: reason (harassment or bullying · inappropriate name or picture · suspicious activity data · spam · something else) → optional note → *Send* → S-263 confirmation with what happens next | Goes to moderation (policy C3/E). Reporter identity is not shown to the reported user. Activity-data flags follow the dispute lifecycle (CHALLENGE_RULES §10.9; for minors R-MIN-5). |
| **Block member** | S-262: explains effects → *Block* | They can't invite you, send you challenge invitations, or see your profile outside shared Crews. **In a shared Crew:** you stop seeing their events and they stop seeing yours. Their challenge rows remain as "Hidden member" (keeps rankings consistent). Offer *Leave this crew* too. |
| **Leave crew** | Crew detail → *Leave* → confirm | Neutral; active challenges handled per R-LEAVE rules. |
| **Remove member** (crew admin) | Crew detail → member → *Remove* | Policy (who is admin, OD-01) per C/E. |
| **My safety** | Profile → Settings → Safety (S-523) | Blocked list (unblock), my reports and their status. |

- Blocking is **silent** (the blocked person is not notified).
- No free-text chat in v1 is assumed (reduces UGC risk); if E/C add any free text, filtering is required (AC-002).

### 5.7 Account deletion (AC-004, PRIVACY_BY_DEFAULT §5)
Profile → Settings → Account → **Delete account** (≤ 3 taps from Profile; never hidden behind support email):
1. S-531 What happens: account deactivated now; data permanently deleted after **30 days** `[E proposal]`; your rows in past challenges become anonymous; Crews you created: transfer or close (choose on S-532 if applicable); Health access: remove it in Health / Health Connect too.
2. S-535 offer: *Export my data first* (optional, not a blocker).
3. S-533 re-authenticate (Sign in with Apple / Google / email code).
4. S-534 final confirm: type-free; one destructive button "Delete account"; secondary "Cancel". No guilt copy, no retention offers.
5. Done screen → signed out. Signing in within 30 days offers *Restore account*.
- If the user has an active subscription in future versions: link to store subscription management (not needed in v1, no paywall).

### 5.8 Free tier (D-021)
- v1 has **no paywall, no Pro badges, no locked features, no upsell screens**. Every core feature is free: activity and food logging (incl. barcode), Crews, all 3 challenge modes, history.
- IA keeps **one reserved slot** for a future subscription entry in Profile → Settings (not rendered in v1). When monetization starts (post-beta), App Review 3.1.2 disclosures and a fair paywall get their own B3 iteration.

---

## 6. System states (apply to every screen)

| State | Pattern |
|---|---|
| **Loading** | Skeletons in the shape of the final layout (no spinners on full screens). Par bars render as empty tracks, never 0 % fills that could be misread as "no progress". |
| **Empty** | One sentence of what will be here + one action. No sad illustrations. E.g. Fuel: "Nothing logged today. Add your first meal when you're ready." |
| **Offline** | Global banner "You're offline. Changes will sync when you're back." Logging works offline (queued); leaderboards show "Last updated hh:mm". Creating challenges and joining need a connection: buttons disabled with a reason. |
| **Error (system)** | Uses `state.error` only for real errors, with retry. Never for activity/food values. |
| **Sync conflict / duplicate** | Neutral explanation from E's duplicate rules (RK-013): "This workout was recorded by two sources; we counted it once." |
| **Pending / on hold** | `state.hold` styling (neutral) with "Why?" (PAR_EXPLAINER_COPY §3.7). |
| **Permission missing** | Inline card with the reason and a single fix action. |

---

## 7. Accessibility and localisation requirements for wireframes
- Dynamic Type to the largest accessibility size; rows reflow; no truncated scores.
- VoiceOver/TalkBack order: rank → name → % of par → state. The par bar exposes `progressbar` semantics with "80 percent of par".
- Touch targets ≥ 44 pt; destructive actions never adjacent to primary actions.
- RTL mirroring per DESIGN_TOKENS §6; every flow is reviewed in AR.
- Reduce Motion respected (DESIGN_TOKENS §5).

---

## 8. Usability test scenarios (for the next step; run only with approved recruiting)
1. "Log yesterday's 40-minute Pilates class." (manual activity, backdating)
2. "Add the same breakfast as yesterday." (copy meal, ≤ 3 taps)
3. "Your friend says you're at 80 %. Find out why and what counts today." (row breakdown, daily limit)
4. "You're ill this week. Make sure the challenge doesn't penalise you." (pause)
5. "Connect your phone's health data, then stop sharing it." (permissions + revoke)
6. "Someone in your crew is being unpleasant. Make sure you don't see them any more." (block)
7. "Delete your account." (≤ 3 taps to the start of the flow)
8. AR participant: repeat 2 and 3 in Arabic (RTL comprehension).
Success = completion without help + time on task + "could you explain the score?" check. Recruiting needs approval (escalated earlier); no results will be invented.

---

## 9. Open questions for governance — resolved by D-043 (2026-11-25)

| # | Question | Proposal |
|---|---|---|
| UX-1 | Move Crews from Profile (PRD §2 draft) to Arena | Yes (§2.1) → **Approved** |
| UX-2 | May adults set an optional personal energy/macro target in Fuel? (D-007 requires calorie tracking; D-017 allows personal goals) | Yes, optional, neutral display, never for 16–17 → **Approved with conditions:** adults only, off by default, no "remaining/over", safe minimum bound set by E/C after a health-safety review (RK-026) |
| UX-3 | Free-text in Crews (chat, comments) in v1? | No (keeps AC-002 scope small); reactions only, from a fixed set → **Approved: no free-text chat in v1** |
| UX-4 | Account deletion grace period 30 days (E proposal) | Accept; confirm with counsel per region → **Approved: 30 days, clearly disclosed; legal check pending** |
| UX-5 | Guardian-consent screen S-013 | Placeholder until counsel answers RK-022 → **Approved: stays a placeholder** |
