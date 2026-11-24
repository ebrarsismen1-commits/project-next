# PROJECT NEXT — Brand Strategy (Phase B1)

Status: **DRAFT — awaiting Founder approval**
Date: 2026-11-24
Owner: Creative Direction / Product Design
Scope: Phase B1 only. No visual identity work has started.
Related: [NAMING_MATRIX.md](NAMING_MATRIX.md) · [Design Decision Log](../DESIGN_DECISION_LOG.md) · Shared: [PRD](../../product/PRD.md), [DECISION_LOG](../../product/DECISION_LOG.md)

> **Dependencies on shared decisions.** This document is `Proposed`. Brand direction and name are pending OQ-008 and OQ-009. It follows D-017 (nutrition personal, never competitive; no obsessive-logging mechanics), D-018 (Cross-Sport Challenges and Crews in core scope, mechanics still to validate), D-020 (legacy BI fully excluded, incl. island/coin/decoration mechanics), D-025 (target regions TR, Europe, Americas, Arab countries), D-027 (16+), D-008 and D-011/R-005.

Evidence labels used throughout:
- **[V]** Verified observation from a cited primary public source (date-stamped, may change).
- **[S]** Secondary source (review blog, aggregator, developer claim). Directionally useful, not authoritative.
- **[A]** Design/strategy assumption. Must be validated with research or data.

---

## 1. Executive summary

The cross-sport challenge idea is **not unique on its own**. At least four live products already let people with different sports compete on one scoreboard (Montera, FitHalo, GoJoe, GymRats — see §2.2). If PROJECT NEXT positions itself as "cross-sport challenges", it will look like a late entrant in a crowded App Store category. That is a market problem and an App Review 4.3 risk.

The defensible idea inside the Founder's proposition is the second sentence: **"Different starting points."** None of the competitors reviewed makes *fairness relative to your own baseline* the core of the brand. Recommended positioning: **competition that is fair because everyone races against their own standard**, a personal "par", while sharing a challenge with friends who do completely different sports.

Recommended name (pending approval and legal check): **Evenfield**, with **"par"** kept as the in-product scoring term. Alternative: **OnPar**. This changed in NAMING_MATRIX revision R1 after D-025 made Arab countries a target region ("OnPar" is heard as "On Bar"). Both names carry material conflict risk; neither is cleared.

---

## 2. Competitive landscape

### 2.1 Category leaders (reference set from the brief)

| Product | Core strength | What it teaches us | Gap PROJECT NEXT can use |
|---|---|---|---|
| **Strava** | Social graph for endurance athletes: segments, clubs, challenges. Acquired Runna (AI run coaching) in April 2025 and launched a joint Strava+Runna plan at $149.99/yr **[S]**. Paid tier reported at ~$79.99/yr US, regional variance **[S]**. Friend challenges sit in the paid tier **[S]**. | The feed + kudos loop is the social benchmark. Strava is moving "from logging to coaching". | Endurance- and GPS-centric. A Pilates or strength user feels like a second-class citizen [A]. No nutrition. |
| **Nike Run Club** | Guided runs, strong brand voice, free. | Coaching voice and audio guidance create emotional attachment [A]. | Running only. |
| **Hevy** | Strength logging, very fast set entry, social feed, Strength Level comparisons. Pro reported at $2.99/mo, $23.99/yr, $74.99 lifetime **[S]**. ~4.9★ on large rating counts **[S]**. AI "Hevy Trainer" launched Feb 2026 **[S]**. Public by default, private option exists **[S]**. | Logging speed is the product. Cheap Pro sets a price anchor. | Strength only. Comparison is against strangers of similar bodyweight, not friends doing other sports. |
| **MyFitnessPal** | Largest food database, brand recognition. Barcode scanner moved behind Premium in 2022 **[S]**. Premium $79.99/yr, Premium+ $99.99/yr **[V – official page]**. | Paywalled basics create resentment and a marketing opening [A]. | No social challenges. Ads in free tier **[S]**. |
| **YAZIO** | Clean nutrition logging, strong in DACH/EU, fasting. | Calm, structured nutrition UI [A]. | Not social, not competitive. |
| **Stridekick** | Friend activity challenges across trackers; Leaderboard / Streak / Target modes **[V – App Store]**. Free challenges reportedly capped at 10 people / 7 days **[S]**. | Simple named modes are easy to understand. | Step-centric. |
| **StepBet** | Money-stake step goals set from the user's own history **[V – App Store]**. Now credited to FitnessAI Inc. **[S]**. | Personal-baseline goals work. | Real-money stakes = 17+ rating and App Review friction. We must **not** copy stake mechanics. |

### 2.2 Direct threats: cross-sport scoring already exists

| Product | Observation | Implication |
|---|---|---|
| **Montera** | Claims one "universal effort" metric across 99 sports, wearable integrations, leagues with prizes **[S – developer claim, no published method]**. | Closest positioning match. "Effort, not sport" is their message. We must not say the same thing. |
| **FitHalo** | Weekly unified score from Apple Health; activity, intensity, consistency, variety bonuses **[V – App Store]**. | Cross-sport scoring with friends is already shipped. |
| **GoJoe** | Team challenges with points weighted by activity type, with caps **[V – help center]**. | Workplace/team angle covered. |
| **GymRats** | Groups define their own point system; "any activity counts" **[V – site]**. | Low-complexity social cross-sport covered. |
| **Rivlo** | Social step/run/hike leagues and clubs **[V – App Store]**. | Also eliminates "Rivlo" as a name. |

**Conclusion [A]:** "Compete with friends across sports" is table stakes in 2026. Differentiation must come from (1) *how fair the scoring feels*, (2) *how understandable it is at a glance*, and (3) *the integrated, private FUEL module*, which none of the challenge apps above have.

### 2.3 UX pattern notes (inputs for B3)

Hands-on validation plan: [../research/COMPETITOR_AUDIT_PLAN.md](../research/COMPETITOR_AUDIT_PLAN.md). Scoring explainer copy: [PAR_EXPLAINER_COPY.md](PAR_EXPLAINER_COPY.md).

These are research notes. Anything about "feel" stays [A] until a hands-on audit in B3.

- **Visual hierarchy:** Strava and Hevy lead with the feed; MFP leads with the daily calorie equation. A challenge app needs a third model, *"Where do I stand today?"* first [A].
- **Navigation:** 5-tab bottom bars are the norm. Our five modules map cleanly; Arena must not be buried [A].
- **Onboarding:** baseline-setting (StepBet uses activity history [V]) is the moment where "fair" is earned or lost for us [A].
- **Activity logging:** Hevy shows speed beats richness [S]. Apple Health / Health Connect import should be the default path, manual logging the fallback [A].
- **Nutrition logging:** barcode + recents + copy-yesterday are the speed levers. Paywalling barcode is a known pain point (MFP) [S].
- **Challenge scoring:** Stridekick's three named modes are understandable [V]; Montera's "universal effort" is a black box [S]. **Transparent scoring is a brand opportunity.**
- **Social:** public-by-default (Hevy) conflicts with an inclusive brand; we should default to friends/crew-only [A].
- **Subscriptions:** category anchors are roughly $24–$80/yr [S]. Apple requires clear trial/renewal terms (App Review 3.1.2); specified in B3.
- **Accessibility:** not assessed yet; scheduled for B3 (VoiceOver, Dynamic Type, contrast).

---

## 3. Target audience

### Primary: "Mixed crews" [A — validate with 8–12 interviews before B3]
Friends, partners and colleagues, ~22–40, urban, smartphone-native, who **do different things**: one runs, one does Pilates, one lifts, one walks. They want to keep each other accountable, but no app treats them all as equals.

- Job to be done: *"Help me stay consistent with people I like, without being humiliated by someone fitter than me."*
- Pain: Strava makes non-runners invisible; Hevy makes non-lifters irrelevant; step apps reward whoever walks most, not whoever kept to their own standard.

### Secondary
- **Returners:** restarting after a break, injury, pregnancy or a sedentary period. Baseline-relative scoring is uniquely welcoming to them.
- **Competitive amateurs:** want rivalry and rankings, bored of single-sport leaderboards.

### Not the target for v1
Elite athletes and data-maximalists (served by Strava/Garmin/WHOOP); corporate wellness buyers (a possible later B2B channel).

---

## 4. Brand positioning

**Positioning statement (recommended, Alternative A):**
For friends who train differently, **[Brand]** is the challenge-first fitness app that makes competition fair by scoring everyone against their own starting point, so a walker, a lifter and a Pilates regular can race for the same goal and any of them can win.

### 4.1 Three positioning alternatives

| | **A — The Fair Race** (recommended) | **B — The Crew Engine** | **C — The Whole-Athlete System** |
|---|---|---|---|
| Core idea | Everyone races their own par. Improvement vs. your own standard wins, not raw output. | Crews are the product. Accountability with people you know. | Train, fuel and compete in one place. Discipline across body and plate. |
| Hero module | ARENA (Personal Goal Race) | ARENA (Crews, Crew Goal) | HOME + FUEL + TRACK |
| Emotional benefit | "I can actually win this." | "I won't let my crew down." | "I'm in control of everything." |
| Differentiation vs. Montera/FitHalo | Strong: they normalize *effort*; we normalize *starting point* and show the math. | Medium: GymRats/Stridekick already do groups. | Medium: integration is the edge, but "all-in-one" is a crowded claim. |
| Fit with Founder proposition | Expresses "different starting points". | Expresses "shared challenges". | Expresses the five-module scope. |
| Main risk | Scoring must be genuinely fair and explainable, or the promise collapses. Baseline sandbagging. | Cold start: useless without friends. | Feature soup; weakest 4.3 story. |
| Brand tone | Sporty, sharp, sportsmanlike. | Warm, loud, locker-room. | Premium, calm, performance-lab. |

**Why A:** it is the only option that turns a *product mechanic* into a *brand promise*. B and C describe good features, not a position. B's crew mechanics and C's FUEL integration stay as supporting pillars under A.

### 4.2 Critique of the Founder brief
1. **"Cross-Sport" is no longer a differentiator.** Keep it as a capability, not the headline.
2. **All five modules in v1 is a scope risk.** FUEL competes with MyFitnessPal's database and YAZIO's polish. I am *not* changing this requirement. I recommend the brand never claims "the best nutrition tracker": FUEL's brand role is *fuel for the race*: fast, private logging that supports training. Per **D-017**, nutrition never counts toward any competitive score. Logging consistency may earn personal, non-competitive XP or badges only, with no mechanics that push excessive or obsessive logging (see §8.1).
3. **"Competitive" and "inclusive" pull in opposite directions.** The par mechanic resolves this. Without it, leaderboards push beginners out. Every B3 scoring decision should pass one test: *"Can the least fit person in the crew win?"*
4. **Baseline gaming is the #1 brand risk.** If users can lowball their baseline, "fair" becomes a joke. B3 needs a calibration period and anti-sandbagging rules (e.g. par derived from imported history, capped par changes mid-race).

---

## 5. Brand personality

Archetype blend: **The Competitor (60%) + The Good Sport (40%)** [A].

| We are | We are not |
|---|---|
| Athletic, sharp, direct | Aggressive, toxic, "no excuses" |
| Playful rivalry | Childish gamification (confetti, mascots, cartoon coins) |
| Inclusive by mechanism, not by slogan | Pastel self-care wellness |
| Transparent: we show the math | Black-box scores, fake urgency |
| Global, modern sports tech | Gym-bro or clinical |

---

## 6. Value proposition and emotional benefits

**Functional**
- One challenge, any sport: walk, run, Pilates, strength (more later).
- Scoring relative to your own baseline, explained in one line.
- Fast, private food logging (calories and macros) that supports your training. Nutrition data never ranks you against others (D-008, D-011; link to Arena pending OQ-001).
- Crews, invites and leaderboards that don't humiliate.

**Emotional**
- *Belonging:* "My Pilates counts as much as your marathon training."
- *Winnable hope:* "I can finish level with my fitter friend by reaching my own par."
- *Pride without shame:* progress is measured against your own standard.
- *Accountability:* friends notice when you show up.

**Proof points (build first, claim later)**
- A "How par works" explainer inside the app.
- Score breakdown on every leaderboard row.
- No paywall on core logging such as barcode and manual entry (recommendation; business decision for the Founder).

---

## 7. Competitive differentiation summary

| Dimension | Montera / FitHalo / GoJoe | Strava / Hevy | MFP / YAZIO | **PROJECT NEXT (target)** |
|---|---|---|---|---|
| Who can win | Highest effort | Fastest / strongest | n/a | **Best performance vs. own par** |
| Scoring transparency | Low (proprietary) [S] | High but sport-specific | n/a | **High, shown per row** |
| Nutrition | No | No | Yes | **Yes, private and supportive (never ranked)** |
| Social unit | League / team | Followers / clubs | None | **Crew** |
| Tone | Esports-ish / corporate [A] | Athletic | Wellness | **Athletic + sportsmanlike** |

---

## 8. Tone of voice

1. **Coach on the sideline, not drill sergeant.** Short, direct, energetic.
2. **Talk like a teammate.** "You're 2 sessions off the pace" beats "You failed your goal".
3. **Show the math.** Honest numbers, never inflated.
4. **Celebrate the improver.** Name progress, not body shape. No weight-shaming, no before/after.
5. **No health claims.** Never "burn fat", "detox", "heal", or implied medical outcomes.

| Context | Do | Don't |
|---|---|---|
| Challenge invite | "Ana started a 14-day race. Her par: 3 Pilates sessions a week. Yours is set from your history." | "Ana challenged you! Don't be a loser!" |
| Behind on goal | "4 days left. One run puts you back on par." | "You're falling behind. Hurry!!!" |
| Win | "You reached 100 % of your par. You share the top spot." | "You crushed everyone! 🔥🔥🔥" |
| Food log | "Logged. 32 g protein so far." | "Good job eating healthy!" |
| Empty state | "No crew yet. Races are better with rivals." | "Nothing here :(" |

Language: English master copy. Target regions per **D-025**: Turkey, Europe, Americas, Arab countries → Turkish and Arabic are first-wave localizations; Arabic is written natively (RTL), not translated word for word. Further European and Latin American languages to be prioritised with Growth.

### 8.1 Fuel and XP copy rules (D-017, D-011/R-005, D-008)

Fuel is personal and private. Nutrition XP and badges are personal and never competitive. The copy must never push people to log more, eat less or feel guilty.

| Rule | Do | Don't |
|---|---|---|
| Nutrition XP is personal | "Logging badge unlocked: 7 days of meals logged. This one's just for you." | "You're #2 in your crew for logging!" |
| No competitive meaning | "Fuel stays private. It never counts in races." | "Log more meals to boost your par score." |
| No obsessive cues | One gentle reminder at a user-chosen time, easy to turn off. | "Don't break your streak!", countdown timers, repeated nags, "You haven't logged in 3 hours". |
| Missing days are fine | "Welcome back. Pick up where you like." | "You lost your 12-day streak." |
| XP rewards consistency, not volume | XP for logging a meal, capped per day. | Extra XP for logging every snack, for low totals, or for hitting a calorie "under" target. |
| Neutral numbers | "1,850 kcal · 96 g protein today." | "Great job, only 1,200 kcal!", "Over budget", red warning colours for eating. |
| No body or weight-loss outcomes | "Your weekly protein average." | "On track to lose 2 kg this month." |

Notifications for Fuel are **off by default** except one optional daily reminder the user opts into. This is a proposal for B3 and Engineering.

### 8.2 Age-appropriate tone (16+, D-027)

The youngest users are 16. Copy, visuals and mechanics follow these rules:
- No alcohol, gambling, sexual innuendo or drug references (also why "Heats" and the Arabic "On Bar" reading score lower).
- No body-shaming, appearance comparison or before/after framing; no weight or BMI talk in social surfaces.
- Rivalry stays good-natured: no insults, taunts or "loser" language, including in suggested crew messages and auto-generated nudges.
- No pressure to spend, no "limited-time" urgency on subscriptions (also an App Review honesty point).
- Social features show only crew-level visibility by default (DD-006); copy never encourages sharing personal data with strangers.
- **Fuel for 16–17-year-olds** (C recommendation, CHALLENGE_RULES R-MIN-4, RK-022): no calorie targets and no deficit framing at all. Fuel shows what was logged (foods, protein, carbohydrate, fat, energy as a neutral number if shown at all) without a goal, "remaining" or "over/under" language. No nutrition XP or badges anywhere. The copy never mentions age; the variant is simply the default experience for that age band. Engineering/B3 decide the exact screens; legal review via RK-022.
- Region-specific consent ages (RK-022) are handled in onboarding (B3), not in the brand tone.

---

## 9. Naming criteria

1. **Concept fit:** fairness / own starting point / shared race.
2. **Distinctiveness:** not a generic category word; ownable in Health & Fitness.
3. **Global pronunciation:** EN, TR, ES, DE, FR, PT, AR speakers at first read.
4. **Short:** ideally ≤ 2 syllables, ≤ 10 letters, fits an app-icon label.
5. **No negative meanings** in major languages (checked EN, TR, ES, DE, FR, IT, PT; AR/JA/ZH need native review).
6. **Low visible conflict** in App Store, trademark registers and big brands.
7. **Domain and handle feasibility:** exact .com not required; a credible .app / .fit / getX path is.
8. **Product-language extensibility:** generates internal vocabulary (score units, verbs, crew terms).
9. **Not imitative:** no Strava/Hevy/Nike-adjacent sounds ("Strivo" rejected for this reason).

Full scoring: [NAMING_MATRIX.md](NAMING_MATRIX.md).

---

## 10. Global market suitability

- Short, Latin-alphabet, English-rooted names travel best for global sports tech [A].
- Turkish check is mandatory (founder market): e.g. **Kova** means "bucket" in Turkish and is penalized.
- "Par" is globally understood via golf, but brings App Store search noise from golf apps.
- No wagering vocabulary (Bet, Stake, Wager): age-rating and App Review consequences.

---

## 11. Brand messaging framework

**Brand promise:** *Everyone gets a fair shot.*

**Tagline candidates** (final choice in B2):
1. **Your sport. Your par. Same race.** (works with either name, since "par" is the in-product term)
2. Different sports. Different starts. One race.
3. Fair game for every body.
4. **Level the field. Then race.** (recommended with Evenfield, R1)

> The Founder's line *"Different sports. Different starting points. Shared challenges."* is accurate but reads like a feature list. Recommended use: **App Store description lead and onboarding line**, not the tagline.

**Messaging pillars**

| Pillar | Message | Product proof |
|---|---|---|
| 1. Fair by design | You race your own par, so anyone can win. | Personal Goal Race, visible score math |
| 2. Every sport counts | Walk, run, Pilates, lift: one leaderboard. | Cross-sport logging in TRACK |
| 3. Better with your crew | Accountability with people you actually know. | Crews, Crew Goal, invites |
| 4. Fuel the race | Log food in seconds, privately. Fuel supports your training; it is never a competition. | FUEL quick log; private by default (D-008); no calorie comparison (D-011/R-005) |

**Audience hooks**
- Mixed crews: "Finally, a leaderboard your whole group can share."
- Returners: "Start where you are. That's your par."
- Competitive amateurs: "Win by hitting your own standard, not by being born faster."

**Words we own:** par, crew, race, pace, on par. ("Above par" only if OD-15 picks a bounded cap; under the current 100 % cap it is not a ranked state. "Race" pending OD-14.)
**Use with care:** "streak" — activity only, always forgiving (rest days and missed days never reset progress to zero with a loss message); never used for nutrition logging (D-017).
**Words we avoid:** burn, shred, detox, cheat meal, lose X kg fast, "ate least", bet, guaranteed, #1.

---

## 12. Apple compliance notes (brand level)

- **4.3 (Spam, saturated categories):** the challenge category is crowded (§2.2). A distinctive name and visuals do **not** guarantee approval. Our case must rest on *functional* differentiation (baseline-relative scoring + crews + integrated FUEL), documented in App Review notes at submission.
- **1.4.1 / accuracy:** no health or weight-loss outcome claims in the name, tagline or screenshots.
- **2.3.7 / metadata:** no competitor names (Strava, MyFitnessPal) in keywords or subtitle.
- **5.3:** no real-money stakes; no betting vocabulary.
- **5.1.1(v):** in-app account deletion (handled in B3).

---

## 13. Open questions for the Founder

1. Launch markets: global English + Turkish? A priority market (US, UK, DACH, TR)?
2. Do you accept baseline-relative scoring ("par") as the core brand mechanic? This is the strategic bet, and it depends on OQ-002 and on the Challenge Engine (C) workstream's scoring rules.
3. Business model (OQ-006): freemium with Pro? Willing to keep barcode scanning free?
4. Budget for an aftermarket domain? onpar.com and evenfield.com both point to Afternic (marketplace) nameservers; price unknown.
5. Budget and timing for a professional trademark search (USPTO, EUIPO, TÜRKPATENT; Nice classes 9, 41, 42, 44).

---

## Sources

- Strava / Runna: [Tom's Guide](https://www.tomsguide.com/wellness/fitness/strava-just-bought-the-ai-run-coaching-app-runna-heres-what-it-means-for-you), [Marathon Handbook](https://marathonhandbook.com/strava-and-runna-launch-joint-subscription/), [Front Office Sports](https://frontofficesports.com/article/strava-runna-fitness-app-purchase-deal/), [T3 – Strava 2026](https://www.t3.com/active/strava-2026-future-and-challenges), [Lilach Bullock – Strava cost](https://www.lilachbullock.com/strava-subscription-cost/)
- MyFitnessPal: [Official Premium page](https://www.myfitnesspal.com/premium-plus), [Digital Trends – barcode paywall](https://digitaltrends.com/phones/myfitnesspal-barcode-scanning-not-free-premium-subscription)
- Hevy: [AI Tools Bakery review](https://aitoolsbakery.com/blog/hevy-review/), [Android Authority review](https://cellphoneplans.androidauthority.com/CellPhones/Guides/hevy-app-review)
- Stridekick: [App Store](https://apps.apple.com/us/app/stridekick-2-0/id1484402218), [Techbloat](https://www.techbloat.com/software/stridekick/)
- StepBet: [App Store](https://apps.apple.com/us/app/stepbet-walk-get-active-win/id1056175729), [Money Crashers](https://www.moneycrashers.com/stepbet-review/)
- Cross-sport competitors: [Montera listing](https://www.hunted.space/dashboard/montera-2), [FitHalo App Store](https://apps.apple.com/ca/app/fithalo/id6736888802), [GoJoe help](https://intercom.help/gojoe/en/articles/5297492-what-is-a-most-points-challenge), [GymRats](https://www.gymrats.app/), [Rivlo App Store](https://apps.apple.com/us/app/-/id6756506796)
- Naming conflict sources: see [NAMING_MATRIX.md](NAMING_MATRIX.md).
