# Go-to-market v1: markets, pricing, growth and ad budget (iOS)

- **Maintainer:** Growth (G) · **Date:** 2026-11-29 · **Status:** `Proposed`. Every price, budget and target here is a **hypothesis** for Founder discussion. Nothing is approved, published or spent.
- **Update 2026-11-29 (D-079, D-080):** the first public launch is **Turkey + USA** (D-079 corrects D-078, which had recorded the EU by mistake). Paid acquisition starts with a 14-day measurement test capped at ₺5,000 + USD 500 (D-080). **§8 is the launch plan** and overrides the Turkey-first sequence in §0.1, §1.2–1.3, the budget split in §4.2 and the KPIs in §5. The rest (principles, Premium boundary, pricing experiments, stop/scale rules) still applies.
- **Founder request (via governance):** "growthla beraber büyüme stratejisini ve abonelik fiyatlarını, hangi ülkenin mağazalarına çıkılacağını, reklam giderlerini vs konuşun".
- **Binding decisions:**
  - D-021: freemium; the private beta is free; prices only after experiments.
  - D-022: no spend, outreach or publication without the Founder.
  - D-025: global regions.
  - D-027: users 16+.
  - D-017: nutrition is never competitive.
  - D-032: no public name before trademark clearance.
  - D-055: E1 recruiting approved.
  - D-070: E1 evidence is required before the Free Private Beta opens.
  - D-071: iOS only.
  - D-076: in-app GPS.
- **Inputs:**
  - [MARKET_SCAN_2026-11-29.md](MARKET_SCAN_2026-11-29.md)
  - [COMPETITOR_MATRIX.md](COMPETITOR_MATRIX.md) §2a–2c
  - [VALIDATION_PLAN.md](VALIDATION_PLAN.md) §2–3
  - [MARKET_RESEARCH.md](MARKET_RESEARCH.md)
  - [RELEASE_READINESS.md](../product/RELEASE_READINESS.md)
  - [STORE_LISTING_DRAFT.md](../design/phase5/STORE_LISTING_DRAFT.md)
- **Labels:**
  - **[V]** verified from a primary source (store listing, official page, our own decision log).
  - **[S]** secondary source (vendor report, press). Vendor benchmarks are often self-interested.
  - **[E]** our estimate, with the arithmetic shown.
  - **[H]** hypothesis to test.
- **Limits:** no paid report was opened. No ad account exists, so **no CPI here is ours**. We have no user, retention or conversion data yet; E1 has not started.

---

## 0. Summary (for the Founder)

1. **~~Launch Turkey first~~ → Turkey + USA together (D-079, see §8).** The EU and UK follow later; Arabic last. *Original Growth recommendation, kept for the record:* Turkey first, then the EU and UK, then the US.
   - The Founder's network is in Turkey, E1 runs there (its research consent texts were reported reviewed by counsel, D-053/D-054), and learning is cheap there. The **app's** legal texts are still pending counsel for every market, Turkey included: privacy notice, KVKK consents, guardian text, location consent and retention (RELEASE_READINESS F-3).
   - The EU waits for counsel's confirmation of the GDPR texts (E1 checklist Q5/Q7) and Apple's EU trader-status setup.
   - Arabic waits for a copywriter (F-9).
2. **Keep the beta free (D-021). At public launch, Premium never touches scoring.**
   - Free covers: joining and creating Crews, every challenge mode, par, GPS, Apple Health sync, Fuel logging, export and deletion.
   - Premium covers: deeper history and insights, more Crews and challenge templates for organisers, cosmetics, and a Crew Pass.
   - **An invited friend never hits a paywall.**
3. **Prices to test (unchanged D-021 bands):**
   - Turkey: ₺79.90 / 99.90 / 129.90 a month; ₺499.90–799.90 a year.
   - Eurozone: €6.99–10.99 a month.
   - US: $7.99–11.99 a month.
   - Lead with the annual plan and a 7-day trial on the annual plan. All of this is [H] until the experiments in §2.6 run.
4. **Growth comes from Crew invites, not ads.** The first 90 days run on invites, the waitlist, E1, university clubs and ASO. Paid ads start only after retention signals exist (§4.3).
5. **Ad budget, three options, all at ₺0 until the Founder approves:**
   - Bootstrap: ₺0 paid.
   - Modest: about ₺15k a month in Turkey only, Apple Ads.
   - Push: about ₺40k a month plus about €1.5k a month once the EU is live.
   - Our Turkish CPI is **unknown** (no source found), so the first ₺5k is a measurement test, not a growth push.

---

## 1. Launch markets and sequence

### 1.1 Constraints that decide the order

| Constraint | Status | Effect | Label |
|---|---|---|---|
| Counsel approval of consent and privacy texts | Only the **research and interview** consent texts were reported reviewed (D-053/D-054); whether their international versions are covered is **unconfirmed** (E1 checklist Q5/Q7). The **app's** privacy notice, KVKK consents, guardian text, location consent and retention texts are **pending counsel** (F-3) | Blocks every public storefront until F-3 is done. Turkey still goes first because one jurisdiction's app texts are the smallest counsel job; the EU and US add GDPR and US reviews | [V] decision log |
| Privacy-policy URL and hosting | F-3 and F-4 are open | Blocks **any** public storefront, Turkey included | [V] RELEASE_READINESS |
| App name and trademark | F-2 / OQ-009 are open; D-032 forbids public use of a name before clearance | Blocks a public listing in every country. A trademark search per launch region adds cost, so fewer regions first is cheaper | [V] |
| EU distribution | Apple requires developers to declare **trader status** under the EU Digital Services Act before an app can be distributed in EU storefronts. A trader's address and contact details are shown publicly | Founder decision: an individual's details are published, or a company is set up first | [S] Apple developer news, 2024–25. Check in App Store Connect |
| Arabic | `ar` is hidden in the release build (A-4). There is no native copywriter (F-9). "Par" doesn't transliterate (PAR_EXPLAINER_COPY §6) | Arab-country storefronts get an EN-only listing at most, which is weak positioning there | [V] |
| Age | Our gate is 16+ (D-027). Apple's age ratings include a 16+ tier, and the questionnaire is F-7 | No marketing to under-18s anywhere. No paywall prompts aimed at minors (§2.2) | [S] Apple age-rating update, 2025. Verify in App Store Connect |
| Health rules | App Review Guideline 1.4.1 (no medical claims) and 5.1.3 (HealthKit data may not be used for advertising or sold) | Ad targeting never uses health data (also a brief constraint). Store copy stays claim-free | [V] App Review Guidelines |
| US state health-data laws | Washington's My Health My Data Act and similar laws treat fitness data as consumer health data | The US needs its own counsel check (kit Q5) | [S] |

### 1.2 Options

| Option | For | Against | Verdict |
|---|---|---|---|
| **A. Turkey only first** | One jurisdiction for the pending app legal texts (F-3); the Founder's network; E1 and university channels; TR-localised listing; probably the cheapest installs (unmeasured); no competitor in the scan is localised for TR [H] | Smaller paying market; TRY prices are low in USD terms | **Recommended for the public v1** |
| B. Turkey and the EU together | A bigger market; the EN listing exists | GDPR text confirmation, DSA trader status, EU trademark search, EN listing being finalised by Brand (T-7; EN captures exist); support load in two languages | Second step, about 4–8 weeks after Turkey if the gates in §1.3 pass |
| C. Global day one (D-025) | Maximum reach | Every legal gate at once; no localisation for most markets; spend spreads too thin to learn | Not recommended. D-025 stays the destination, not day one |

### 1.3 Sequence (gates, not dates)

| Step | Storefronts | Opens when | Language |
|---|---|---|---|
| 0. TestFlight external beta (free, invite-only) | — (TestFlight) | F-1, F-4 and F-5 done; E1 evidence (D-070) | TR + EN |
| 1. Public v1 | **Turkey** (optionally Northern Cyprus, which uses the TR storefront: verify) | Name cleared (F-2); privacy URL live (F-3); beta retention gate (§5) passed | TR |
| 2. Europe | Germany, Netherlands, Nordics, Ireland, plus the UK | Counsel confirms GDPR/UK texts in writing; DSA trader status; EU/UK trademark search; EN screenshots | EN (DE copy later) |
| 3. Americas | US, Canada | US counsel check (state health-data laws); EN listing proven in step 2 | EN |
| 4. Arab countries | Saudi Arabia, UAE (with RTL) | F-9 copywriter; native term for "par"; Gulf data-protection check | AR + EN |

The Turkish diaspora in Germany and the Netherlands is a plausible bridge into step 2, because the TR copy already serves it [H].

---

## 2. Pricing

### 2.1 Principles

1. **Never pay-to-win.** Nothing paid changes par, daily caps, score caps, ranking, board visibility or the trust checks. A test in the challenge engine should prove that a Premium flag has no effect on scoring [H, an Engineering task to propose].
2. **The invitee never pays.** Joining a Crew and taking part in any challenge is free forever. The loop in §3.1 depends on it.
3. **Privacy and safety are never paid.** Export, deletion, consent controls, pause days and Fuel privacy stay free.
4. **Core nutrition stays free** (D-021: core calorie, macro and activity features are free).

### 2.2 Free tier and Premium

| Feature | Free | Premium | Why |
|---|---|---|---|
| Join and take part in Crews and challenges (all three modes) | ✅ | ✅ | Loop and fairness |
| Create a Crew | ✅ 1 Crew, up to 10 members [H] | Up to 5 Crews, up to 25 members [H] | Organisers get more value; members are unaffected |
| Par, daily caps, scoring | ✅ same rules | ✅ same rules | Never pay-to-win |
| GPS recording (D-076), Apple Health sync | ✅ | ✅ | Core input; paywalling it would distort who can log |
| Activity history and insights | Last 8 weeks [H] | Full history, par trends, sport mix, year in review | Strava, Garmin and others monetise analytics [S] |
| Challenge templates and custom rules for organisers | Standard set | Custom durations, templates, recurring seasons | Organiser value; rules stay inside the engine's bounds |
| Fuel | Logging, daily totals | Saved meals, recipes, macro trends (never shared, D-017) | Personal convenience only |
| Cosmetics | Default | Lane themes and icons within Brand rules | Cosmetic-only premium, the way Motion does it [S] |
| Export and delete | ✅ | ✅ | Privacy |

**Minors (16–17):** they get the same free tier. We send no paywall prompts or upgrade nudges to minors. A purchase is possible only from the user's own settings [H; check with counsel and consumer law].

### 2.3 Plans

| Plan | Proposal | Evidence |
|---|---|---|
| Monthly | Test band in §2.4 | — |
| **Annual (lead plan)** | About 5–6.5× monthly; shown first | In Health & Fitness, annual plans are **60.6 %** of subscriptions and first-renewal retention is the lowest of all categories at **30.3 %** (Adapty 2026) [S]. Cheap annual plans retain better (RevenueCat 2025) [S] |
| Trial | 7-day free trial on the annual plan only; no trial on monthly [H] | Freemium median trial-to-paid is **2.1 %** vs 10.7 % for hard paywalls (RevenueCat 2026) [S]. A trial on the annual plan concentrates conversion where retention is better |
| **Crew Pass** (family/group) | One payer unlocks Premium for up to 5 Crew members; about 1.6× the individual annual price [H] | Strava launched a shared plan for any 4 people (Cycling Weekly) [S]; Strava Family is $139.99/yr vs $79.99 individual (≈ 1.75×) [V] |
| Student | 50 % off with Apple's student verification, later [H] | Strava gives students 50 % off [V]. Spotify Student in Turkey is ₺60/month [S] |
| Founding member (in beta) | E4 fake door: "reserve Founding Pro at ₺79.90" [H] | VALIDATION_PLAN E4. No money is taken in the beta (D-021) |

### 2.4 Price points to test (all [H], from VALIDATION_PLAN §2.1)

| Storefront | Competitor anchors (store, read 2026-11-24) | Monthly test | Annual test |
|---|---|---|---|
| Turkey | Strava ₺129.99/mo, ₺799.99/yr · MFP ₺134.99/mo · Hevy ₺29.99/mo, ₺159.99/yr [V] | **₺79.90 / 99.90 / 129.90** (D-021) | ₺499.90 / 649.90 / 799.90 |
| Eurozone (DE) | Strava €10.99/€74.99 · Hevy €4.49/€26.49 [V] | €6.99 / 8.99 / 10.99 | €39.99 / 49.99 / 59.99 |
| UK | Strava £8.99/£54.99 [V] | £5.49 / 6.99 / 8.99 | £34.99 / 44.99 / 54.99 |
| US | Strava $11.99/$79.99 · MoveTogether Pro $3.99/wk or $9.99/mo [V] · Motion free with cosmetic premium [V] | $7.99 / 9.99 / 11.99 | $49.99 / 59.99 / 69.99 |

- **Crew Pass test point:** about 1.6× the middle annual price. That is about ₺1,049.90 in Turkey, €79.99 in the Eurozone and $99.99 in the US.
- **Pressure check [H]:** Motion is free, and Hevy in Turkey costs ₺159.99 a year. The lowest Turkish band (₺79.90 a month) is still above Hevy's monthly price. Our value case rests on Crews and cross-sport par, not on tracking.
- Apple re-tiers prices when currencies move. Recheck the TRY points the week before launch.

### 2.5 Revenue sanity check [E]

These are illustrative numbers, not a forecast:
- 1,000 monthly active users × 2.1 % freemium conversion (RevenueCat median) ≈ **21 payers**.
- If 60 % of them pick annual at ₺649.90 and 40 % pick monthly at ₺99.90: ≈ 12.6 × ₺649.90 + 8.4 × ₺99.90 × 12 ≈ **₺18.3k a year**, before Apple's 15–30 % commission and VAT.
- **Implication:** subscription revenue in Turkey alone stays small for a long time. Growth in the EU and US, plus the Crew Pass, decides the business case. The Phase 6 financial model must say this.

### 2.6 Experiments that validate pricing (log them in EXPERIMENT_LOG before they run)

| ID | When | Method | Pass threshold (pre-registered) | Needs Founder |
|---|---|---|---|---|
| P1 (= E4) | Beta | Fake door "Founding Pro" at ₺79.90, with the drop measured at ₺129.90 | ≥ 5 % of active beta users tap reserve at ₺79.90 | Copy approval; no payment taken |
| P2 | Beta, week 4+ | In-app Van Westendorp and Gabor-Granger survey (4 + 3 questions), opt-in, 18+ only | ≥ 100 Turkish responses; a 4-week median of acceptable price ≥ ₺79.90 | Survey consent text (counsel) |
| P3 | Beta | MaxDiff-lite on the Premium features in §2.2 | The top 3 features cover ≥ 60 % of "most valuable" picks | — |
| P4 | Public v1 | Paywall price test, ₺79.90 vs ₺99.90 monthly with matching annual prices, split by cohort | Revenue per install over 30 days; ≥ 300 paywall views per arm [E] | A paywall/experiment tool (an account, possibly paid) |
| P5 | Public v1 | Crew Pass vs individual annual | Crew Pass share ≥ 20 % of annual purchases | — |

---

## 3. Growth strategy

### 3.1 The core loop: Crew invites

The organiser creates a Crew and shares an invite code or link (via WhatsApp or Instagram DM, sent by the user themselves). Friends install and join for free, each with their own par, so a walker and a runner compete fairly. The challenge ends with a shared top spot. Then a new challenge starts, or a member creates their own Crew.

| Lever | Proposal | Metric |
|---|---|---|
| Invite moment | Prompt at Crew creation and on the final screen of each challenge ("Start the next one with someone new"). No contact-list upload; the user shares a link | Invites sent per organiser |
| First-run for invitees | The invite link opens straight into the Crew preview, with a starter par if there is no history | Invite → install → join conversion |
| Re-engagement | Weekly challenge reset; no streak-guilt copy (Brand rules); no push notifications to minors (D-073) | Week-2 challenge start rate |
| K-factor | Invites per user × conversion | Target [H] ≥ 0.3 in the beta; ≥ 0.5 suggests the loop works |

### 3.2 Referral

- In the beta, a referral reward is **not monetary**: for example, a Founding badge, or a Premium month at launch.
- No cash or stake rewards (StepBet-style money is out; gambling rules). Rewards never affect scoring.
- Referral needs Founder approval of the reward, and counsel's view on rewards for 16–17-year-olds.

### 3.3 Content and ASO

- **Listing:** STORE_LISTING_DRAFT v2 leads with cross-sport + Crews. Keep that, because "fair through personal goals" is now claimed by Motion and MoveTogether (MARKET_SCAN) [S].
- **TR keywords:** test these against search popularity in Apple Ads once the account exists [H]: spor, mücadele, ekip, adım, koşu, yürüyüş, bisiklet, fitness, arkadaş.
- **Custom product pages:** one each for runners, walkers and gym users, so ads and links land on the matching screenshot [H].
- **Organic content (Founder or Brand accounts, after name clearance):**
  - short "walker vs runner, same challenge" clips using demo data only;
  - campus Crew stories, only with written consent from the people shown.
  - No before/after body content, and no weight claims.
- **Ratings:** ask only after a positive moment, such as finishing on par. Apple's rating prompt limits apply.

### 3.4 Partnerships

Partnerships need a Founder decision per partner. Growth doesn't contact anyone.

| Partner type | Offer | Fit | Order |
|---|---|---|---|
| **University sport clubs** (Turkey) | A Crew per club, an inter-club Par Challenge, a Founding badge | P1 persona; E1 channel B already approved for interviews (a new approval is needed for promotion) | 1st |
| Running clubs and run crews | Mixed-pace Crew challenges | GPS (D-076) plus par fairness across pace groups | 2nd |
| Gyms and studios (Pilates, CrossFit) | Member Crews mixing classes and steps | Cross-sport case | 3rd |
| Corporate wellness | A company Crew Goal (shared target, no ranking pressure) | A paid B2B channel later; needs DPA and contracts, and minors are excluded | After product–market fit signals |

### 3.5 Beta waitlist and E1

- **E1 first** (D-055 approved; D-070 requires it before the beta opens). The 24 interviews test "cross-sport par + Crews" against Motion and MoveTogether.
- **Waitlist:** LANDING_PAGE_DRAFT (E2) stays unpublishable until the name is cleared (D-032) and the data terms are approved. Until then, the waitlist is the E1 screener's opt-in (if counsel allows it) plus TestFlight invites from the Founder's network.
- **Beta cohort:** start with 5–10 real Crews of 4–8 people (about 50 users) rather than scattered individuals. The loop only shows inside Crews [H].

---

## 4. Ad budget

### 4.1 Cost benchmarks (none of these are ours)

| Metric | Value | Label and source |
|---|---|---|
| Apple Ads, Health & Fitness, median cost per tap, US | $1.59 (AppTweak, 2025 data); $1.88, with an IQR of $0.92–3.14 (RocketShip HQ) | [S] |
| Apple Ads cost per tap, UK / Canada (Health & Fitness) | $1.35 / $1.17 | [S] AppTweak |
| Apple Ads tap → install conversion | **50 %** assumed | [E] no Health & Fitness figure found; replace it with our own data after the test |
| ⇒ Apple Ads CPI, US | ≈ $1.6–1.9 ÷ 0.5 ≈ **$3.2–3.8** | [E] |
| Meta / TikTok CPI, fitness apps | ≈ $2–8 | [S] vendor blogs (Admiral Media / SEM Nexus 2026); low reliability |
| TikTok vs other paid social, Turkey | TikTok CPI 23 % lower than the average of other paid social channels | [S] TikTok × Adjust (a vendor-sponsored study) |
| **Turkey CPI, Health & Fitness, iOS** | **No source found** | Gap. The first test measures it |
| Health & Fitness D30 retention | ≈ 3–8 % | [S] vendor benchmarks (MARKET_RESEARCH §0) |

### 4.2 Three scenarios (monthly; ₺0 until the Founder approves each line, D-022)

The Turkey CPI is assumed at **$0.8–1.5** [E]. It is a placeholder chosen to be well below the US, and it **must be replaced** by the test result. TRY and EUR amounts are budgets in their own currency; we don't convert between them.

| | **Bootstrap** | **Modest** | **Push** |
|---|---|---|---|
| When | Beta and the first public weeks | Public Turkey v1, after the retention gate (§4.3) | Turkey retention holding, and the EU live |
| Monthly paid budget | **₺0** | **≈ ₺15,000** (Turkey) | **≈ ₺40,000** (Turkey) **+ ≈ €1,500** (EU) |
| Channels | Crew invites, university clubs, organic content, ASO, E1 network | Apple Ads search, Turkey only (exact-match competitor and category keywords) ≈ 80 %; one micro-creator test ≈ 20 % | Apple Ads Turkey/EU ≈ 50 %; TikTok or Meta Turkey ≈ 30 % (needs the measurement setup in §4.4); 3–5 micro-creators ≈ 20 % |
| Expected paid installs [E] | 0 | ≈ 300–550 a month (₺15k ÷ CPI of ₺27–50, i.e. $0.8–1.5 at the day's rate) | Turkey ≈ 800–1,500; EU ≈ 300–450 (€1,500 ÷ €3.3–5) |
| What it buys | Learning without spend | **Our first real CPI and paid-cohort retention** | Scale if the unit economics hold |

**Influencers:** micro-creators only (fitness on campus, run crews, mixed-sport). Every sponsored post is labelled as an ad, under Turkey's influencer advertising rules (Reklam Kurulu guidance) and platform rules [S, verify with counsel]. No minors as creators or targets. No body or weight claims.

**Targeting rules (every scenario):** 18+ audiences only. No health-data or health-condition targeting (brief; Guideline 5.1.3). No lookalikes built from Health or Fuel data. Keywords and creative stay claim-free.

### 4.3 Stop and scale rules (pre-register before the first ad)

| Rule | Trigger |
|---|---|
| **Gate before any paid spend** | Beta D30 retention of Crew members ≥ 15 % [H; above the 3–8 % category range because Crews should lift it]; challenge completion ≥ 50 % (E3 threshold); crash-free sessions ≥ 99 % |
| First test | ₺5,000 over 14 days on Apple Ads Turkey. Purpose: measure CPI, tap-to-install and D7. No scaling decision before this ends |
| **Stop** a channel | CPI > 2× the test median for 7 days, or a paid-cohort D7 < 50 % of the organic D7, or any policy or complaint issue |
| **Scale** a channel (+50 % a step, at most once a week) | Paid-cohort D7 ≥ 80 % of organic, **and** cost per *activated* user (joined or created a Crew within 7 days) ≤ ₺150 [H] |
| Kill the paid plan entirely | After ₺20k cumulative spend with no channel meeting the scale rule, go back to Bootstrap and rethink positioning |

### 4.4 Measurement without breaking privacy [H, for Engineering and counsel]

- v1 has **no third-party ad SDK**. Use Apple Ads attribution (AdServices) and SKAdNetwork postbacks. No ATT prompt is needed while we don't track across apps.
- Meta and TikTok need their SKAdNetwork IDs in the app and conversion values set by our app. That is an Engineering change; propose it only if the Push scenario is approved.
- Activation and retention come from our own server-side aggregates (D-073 G-6 style), never per-user ad profiles.

---

## 5. KPIs and milestones: first 90 days

Day 0 is the day the TestFlight external beta opens. Every target is [H]; we judge the plan against them and change it if they're missed.

| Window | Milestone | KPI (target) | Source |
|---|---|---|---|
| Before day 0 | E1: 18 interviews or more done and synthesised (D-070); F-1, F-4, F-5 done | P1 fairness-problem rate vs the E1 threshold (≥ 4/7 strong) | EXPERIMENT_LOG |
| Days 0–14 | 5–10 Crews, about 50 beta users | Activation (joined or created a Crew within 7 days) ≥ 60 %; crash-free ≥ 99 % | Server aggregates, T-6 logs |
| Days 14–30 | First full challenges finish; E3-style fairness survey | Challenge completion ≥ 50 %; fairness rating ≥ 3.8/5; K-factor ≥ 0.3 | In-app survey (consented) |
| Day 30 | Pricing research in the beta (P1–P3) | Founding Pro reserve ≥ 5 %; ≥ 100 Van Westendorp responses | §2.6 |
| Days 30–60 | Growth to about 150–300 beta users through invites and clubs | D30 retention of Crew members ≥ 15 %; week-2 challenge restart ≥ 40 % | Server aggregates |
| Day 60 | **Go/no-go for public Turkey v1** (Founder) | Paid-spend gate in §4.3 met; name cleared; privacy URL live | This doc |
| Days 60–90 | Public Turkey launch; optionally the ₺5k Apple Ads test | First CPI measured; store rating ≥ 4.5; paywall conversion measured (P4) | App Store Connect, Apple Ads |
| Day 90 | Founder review: EU step 2, the pricing decision, the scenario choice | All of the above, plus the cost per activated user | — |

**Not measured, by design:** anything from Health or Fuel data for marketing, or individual-level ad tracking.

---

## 6. Founder decisions this document asks for

1. ~~Market sequence~~: **decided, Turkey + USA (D-079).** Measurement test cap decided (D-080). The open TR+US decisions are in §8.5 (prerequisites) and §8.6 (the E1 US quota).
2. Premium boundary (§2.2): approve the principles (never pay-to-win; invitees never pay).
3. Whether to start the pricing experiments P1–P3 in the beta (no money taken).
4. Budget scenario after the gate: Bootstrap, Modest or Push. Separately, the ₺5k Apple Ads measurement test (an account is needed after F-1).
5. EU prerequisites: DSA trader status (individual or company), and written counsel confirmation of the GDPR texts.
6. Optional paid items: the Sensor Tower Turkey report (MARKET_SCAN step 4), and a paywall/experiment tool.

## 7. Open gaps

- **Turkey CPI and conversion data are missing.** Fill them from the Adjust Türkiye 2026 full report (free ebook, needs a sign-up, so it's the Founder's call) or from our own test.
- Competitor paywalls haven't been checked inside the apps (E0 account part, Founder).
- E1 hasn't started. Every persona and positioning claim here is still an untested hypothesis.

## Sources

- Our docs: MARKET_SCAN_2026-11-29 (Motion, MoveTogether, Strava group challenges, market size); COMPETITOR_MATRIX §2a–2c (store prices read 2026-11-24); VALIDATION_PLAN §2.1 (test bands); MARKET_RESEARCH (RevenueCat and Adapty benchmarks); DECISION_LOG D-021…D-077.
- [AppTweak — Apple Ads benchmarks](https://www.apptweak.com/en/aso-blog/apple-ads-benchmarks)
- [RocketShip HQ — Apple Ads category CPT benchmarks](https://www.rocketshiphq.com/?p=5321)
- [SplitMetrics — Apple Ads cost benchmarks](https://splitmetrics.com/blog/apple-search-ads-cost)
- [TikTok × Adjust — Türkiye meta-analysis](https://ads.tiktok.com/business/en/blog/tiktok-adjust-meta-analysis-turkiye)
- [Adjust — Türkiye app trends 2026](https://www.adjust.com/blog/turkiye-app-trends-2026/)
- [Admiral Media — mobile app marketing benchmarks 2026](https://admiral.media/mobile-app-marketing-benchmarks-2026/)
- [SEM Nexus — app UA benchmarks by vertical 2026](https://semnexus.com/app-user-acquisition-benchmarks-by-vertical-2026/)
- [RevenueCat — State of Subscription Apps 2026](https://www.revenuecat.com/state-of-subscription-apps-2026/)
- [Adapty — State of In-App Subscriptions 2026](https://adapty.io/state-of-in-app-subscriptions-2026)
- [Apple — App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) (1.4.1, 5.1.3)
- [Cycling Weekly — Strava shared plan](https://cyclingweekly.com/news/strava-rolls-out-shared-subscription-plan-which-can-be-shared-among-any-4-friends-family-members-or-teammates)
- To verify in App Store Connect before relying on them: EU DSA trader-status requirement; current age-rating tiers.

---

## 8. Turkey + USA launch plan (D-079, D-080)

D-079 supersedes D-078. The first public storefronts are **Turkey and the United States**. The EU is a later phase (§8.9).

### 8.1 US positioning

- **Lead message [H]:** "Every sport. One crew." Cross-sport par plus invite-only Crews. Do not lead with "fair": Motion and MoveTogether already claim fairness through personal goals in the US store (MARKET_SCAN) [V/S].
- **Against Motion** (free, steps only, adaptive step goals) [V]: our weekly par works across runs, rides, lifts, walks and GPS sessions, not only steps.
- **Against MoveTogether** (Pro $3.99/wk or $9.99/mo; multi-device competitions) [V]: friend Crews with no chat and no strangers; the core is free; no weekly plan.
- **Against Strava** (group challenges on raw totals; non-subscribers can join only 3) [S]: a walker can beat a runner by reaching their own par; joining is always free.
- **No claims** about health outcomes, weight or medical benefit (App Review 1.4.1; FTC Act §5 on deceptive health claims [S]).

### 8.2 US ASO (EN)

- **Listing:** STORE_LISTING_DRAFT v2 EN text (subtitle "Every sport. One crew."). The EN captures exist (S-100, S-221_mixed, S-251_crew, S-230_final, S-400_entries, S-321-live, plus S-320/S-322). Brand is finalising the EN listing (T-7).
- **Keywords [H]:** start with the v2 set (multisport, fitness challenge, crew, friends, steps, running, cycling, walking, workout, gps, habit). Test *step challenge*, *group fitness challenge*, *workout with friends* and *running club* in Apple Ads before moving them into the keyword field.
- **Custom product pages:** runners (S-321-live first), walkers (S-100), mixed Crew (S-221_mixed).
- **Competitor brand keywords:** don't bid on them in the test (brand and policy risk) [H].

### 8.3 USD prices (all [H]; test, don't announce)

| Plan | US test band | Anchors (US store) |
|---|---|---|
| Monthly | **$7.99 / $9.99 / $11.99** | MoveTogether Pro $9.99/mo or $3.99/wk [V] · Strava $11.99 [V] · Hevy $3.99 [V] · Motion free with cosmetic premium [V] |
| Annual (lead) | **$49.99 / $59.99 / $69.99** | Strava $79.99/yr [V] · Hevy $23.99/yr [V] |
| Crew Pass (5 people) | ≈ $99.99 | Strava Family $139.99/yr [V] |
| Trial | 7 days, annual only | — |
| Weekly plan | **None** | MoveTogether's weekly plan is a pattern we avoid [H] |

- **Coexistence with Turkey:** set both storefronts manually, TR (₺, D-021 band) and US ($). Let Apple's auto-equivalents fill other storefronts only if they are opened later. Purchases are bound to the Apple account's country, so arbitrage between the TR and US prices is limited [S].
- **Taxes:** Apple collects US sales tax and Turkish VAT as merchant of record [S].
- **Pressure check:** MoveTogether sits at the middle of the band. If the P2 survey in the US beta cohort puts the acceptable price below $7.99, add a $5.99 arm before launch.

### 8.4 US channels (no cold outreach; each needs the Founder's approval)

| Channel | Proposal | Notes |
|---|---|---|
| **Apple Ads US** | Search results, exact-match category keywords; one Search Match discovery ad group | Health & Fitness median CPT about $1.59 (AppTweak, 2025 data) or $1.88, IQR $0.92–3.14 (RocketShip HQ) [S]. At about 50 % tap-to-install [E], CPI ≈ **$3.2–3.8** [E] |
| Running clubs and run crews | Mixed-pace Crew challenge using GPS (D-076); the Founder contacts only clubs they have a link with | No partner logos or claims without a signed agreement |
| Campus recreation | University rec departments and intramural clubs; the US version of the Turkish university-club channel | NIRSA is the umbrella body for campus recreation [S]. Approach only through existing contacts |
| Reddit and communities | The Founder posts only in communities they already belong to, following each subreddit's self-promotion rules; an "I built this" post with a feedback request, no spam, no paid posts | One post per community. Product Hunt is an option later (it counts as publishing, so approval is needed) |
| Micro-creators | Later, Push scenario only; FTC endorsement disclosure required [S] | No minors, no body claims |

### 8.5 US prerequisites (critical path)

| # | Item | Why | Owner |
|---|---|---|---|
| US-1 | **US privacy notice and consumer health-data terms** in the same counsel job as KVKK (F-3) | Fitness, GPS and food data can count as "consumer health data" | Founder (counsel) |
| US-2 | **Washington My Health My Data Act** and similar laws (Nevada SB 370, Connecticut's amendments to the CTDPA) | MHMDA applies to an app of any size: a separate consent to collect and another to share consumer health data, a linked consumer-health-data privacy policy, and a private right of action [S]. The consent flow may need a US-specific screen | Counsel; Engineering if the flow changes |
| US-3 | **FTC Health Breach Notification Rule** | Applies to health apps not covered by HIPAA, including apps that draw data from several sources [S]. Needs a breach-notification runbook | Counsel + Engineering |
| US-4 | **Comprehensive state privacy laws** (CCPA/CPRA and others) | Most have revenue or volume thresholds a beta won't reach; counsel to confirm [S] | Counsel |
| US-5 | **Minors (16–17)** | **Decided (D-081): the US launches at 18+**, so no US account is a minor and the state minors' social-feature laws do not reach Crews. Counsel confirms that self-declared age is enough assurance | Counsel (confirm) |
| US-6 | **US trademark search (USPTO)** covering the name and the icon (F-2, D-032) | A US conflict would force a rename after launch | Founder (possibly paid) |
| US-7 | **Hosting:** Frankfurt (F-4) is acceptable [H] | US law has no general data-residency rule for this kind of app [S]. Latency of about 90–120 ms transatlantic is fine for a sync-based app [E]. Counsel checks whether US users' data held in the EU brings GDPR processor duties for the host, and the KVKK transfer basis for Turkish users. **A US region is needed only if counsel or measured latency says so** | Founder / counsel / E2 |
| US-8 | Final EN listing (T-7) | Captures done; text being finalised | Brand |

**No longer on the critical path (D-079):** DSA trader status and the GDPR Art. 27 representative. They move to the EU phase (§8.9).

### 8.6 Beta cohorts

| Cohort | Size | How | When |
|---|---|---|---|
| Turkey core | ≈ 40–50 people (5–8 Crews) | Founder's network and E1 channels, TR onboarding | After E1 (D-070) |
| **US (EN onboarding)** | ≈ 10–20 people (2–3 Crews) | Founder's own US contacts plus their friends (Crew invites). No cold outreach | Once the US privacy notice and health-data consent (US-1/US-2) are approved |

- **E1:** the approved quota has 2 interviews in the Americas (D-055). Recommend **raising it to 4–6 US interviews**, using the EN guide (kit §4b). That needs a new Founder approval (D-022). Incentive O1 is about $5–6 in local voucher value per interview [E: ₺200 at the day's rate].
- The US cohort tests EN onboarding, the US consent flow, latency from Frankfurt, and the first USD price-survey answers (P2).

### 8.7 KPIs per region (all [H]; day 0 = beta opens)

| KPI | Turkey | US | Note |
|---|---|---|---|
| Beta users by day 30 | ≈ 40–50 | ≈ 10–20 | Crew-first |
| Activation (joined or created a Crew within 7 days) | ≥ 60 % | ≥ 60 % | |
| Challenge completion | ≥ 50 % | ≥ 50 % | E3 threshold |
| Fairness rating | ≥ 3.8/5 | ≥ 3.8/5 | US n is small, so directional only |
| D30 retention, Crew members | ≥ 15 % | ≥ 15 % (directional) | This is the beta gate (D-080) |
| Price research | P1 reserve ≥ 5 %; P2 ≥ 100 responses | P2 starts; ≥ 100 responses after launch | |
| Day 60 | Go/no-go for a combined public TR + US launch (D-079) if the gates in §8.5 and the beta gate are met | | |
| Days 60–90 | Measurement test (§8.8) and its results per region; store rating ≥ 4.5 per storefront; paywall conversion per region | | |

### 8.8 Measurement test plan (D-080: ₺5,000 TR + USD 500 US, 14 days)

**Runs only when all of these hold:**
- the beta gate is met (D30 ≥ 15 %, completion ≥ 50 %, crash-free ≥ 99 %);
- the public listing is live in both storefronts;
- the Founder has created the Apple Developer and Apple Ads accounts and the payment method (F-1);
- the Founder has approved each campaign launch.

Growth configures nothing and spends nothing itself.

| Item | Turkey | US |
|---|---|---|
| Budget cap | ₺5,000 (≈ ₺357/day) | $500 (≈ $36/day) |
| Campaigns | Apple Ads search results: (a) exact-match category keywords (TR set §3.3), about 80 %; (b) Search Match discovery, about 20 % | Same split with the EN set (§8.2) |
| Targeting | 18+ only; no health-data or health-condition audiences; no competitor brand keywords | Same |
| Landing | TR custom product page (mixed Crew) | EN custom product pages (runner and mixed Crew) |
| Attribution | Apple AdServices; activation and retention from server-side aggregates; no third-party SDK (D-080) | Same |
| Expected installs [E] | ≈ 100–185 (at the placeholder CPI of $0.8–1.5) | ≈ 130–155 (at $3.2–3.8) |

**What it measures:**
- cost per tap, tap-through rate and tap-to-install conversion;
- CPI;
- D1 and D7 retention of the paid cohort against the organic cohort;
- **cost per activated user** (joined or created a Crew within 7 days);
- invites sent per paid user.

**Pre-registered reading, written before launch:**
- Read the results on day 21, so the last installs reach D7.
- **Promising:** paid D7 ≥ 80 % of organic D7, and cost per activated user ≤ ₺150 (TR) or ≤ $15 (US) [H]. A promising result goes to the Founder with a proposed Modest budget; spending more needs a new Founder decision (D-080).
- **Not promising:** CPI > 2× the benchmark, or paid D7 < 50 % of organic. Stop that region and go back to organic.
- No mid-test scaling. Pausing is allowed at any time for policy or complaint issues.

**Re-cut budget scenarios after the test (monthly, ₺0 / $0 until the Founder approves):**

| | Bootstrap | Modest | Push |
|---|---|---|---|
| Turkey | ₺0 | ≈ ₺12,000 | ≈ ₺30,000 |
| US | $0 | ≈ $1,000 (Apple Ads) | ≈ $3,000 (Apple Ads + micro-creators) |
| Expected paid installs [E] | 0 | TR ≈ 240–440; US ≈ 260–310 | TR ≈ 600–1,100; US ≈ 790–940 |

### 8.9 EU: later phase

The EU work from D-078 is kept for when the Founder opens the EU:
- markets: Germany and the Netherlands first (Turkish-origin populations), Austria and Belgium next;
- EUR band: €6.99 / 8.99 / 10.99 a month, €39.99–59.99 a year;
- EU prerequisites: GDPR texts with Art. 9 explicit consent, the Art. 27 representative and the DPA (RELEASE_READINESS F-11), DSA trader status, an EUIPO trademark search, and Art. 8 age checks.

Frankfurt hosting already suits the EU phase.

### 8.10 Sources added for §8

- US store prices: COMPETITOR_MATRIX §2b (read 2026-11-24); MoveTogether and Motion: MARKET_SCAN_2026-11-29.
- Apple Ads benchmarks: [AppTweak](https://www.apptweak.com/en/aso-blog/apple-ads-benchmarks), [RocketShip HQ](https://www.rocketshiphq.com/?p=5321).
- Laws, cited from general knowledge and **not re-read in this session**; counsel confirms: Washington My Health My Data Act (RCW 19.373); Nevada SB 370; Connecticut SB 3 (2023); FTC Health Breach Notification Rule (16 CFR 318, amended 2024); FTC Endorsement Guides (16 CFR 255); CCPA/CPRA.
- NIRSA (campus recreation association): named as an umbrella body only, with no contact.
