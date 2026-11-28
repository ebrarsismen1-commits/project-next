# Go-to-market v1: markets, pricing, growth and ad budget (iOS)

- **Maintainer:** Growth (G) · **Date:** 2026-11-29 · **Status:** `Proposed`. Every price, budget and target here is a **hypothesis** for Founder discussion. Nothing is approved, published or spent.
- **Update 2026-11-29 (D-078):** the Founder chose **Turkey + EU together** for the first public launch. **§8 is the launch plan** and overrides the Turkey-first sequence in §0.1, §1.2–1.3, the budget split in §4.2 and the KPIs in §5. The rest (principles, Premium boundary, pricing experiments, stop/scale rules) still applies.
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

1. **~~Launch Turkey first~~ → Turkey + EU together (D-078, see §8).** UK and US later; Arabic last. *Original Growth recommendation, kept for the record:* Turkey first, then the EU and UK, then the US.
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
| B. Turkey and the EU together | A bigger market; the EN listing exists | GDPR text confirmation, DSA trader status, EU trademark search, EN screenshots still to capture (T-7); support load in two languages | Second step, about 4–8 weeks after Turkey if the gates in §1.3 pass |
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

1. ~~Market sequence~~: **decided, Turkey + EU (D-078).** The open TR+EU decisions are in §8.8.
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

## 8. Turkey + EU launch plan (D-078)

### 8.1 Which EU storefronts, and why

**Make the app available in all 27 EU storefronts; focus marketing on 4 countries [H].**
- Making the app available in more EU storefronts costs nothing extra. The DSA trader status and the GDPR texts cover the whole EU at once.
- Spending effort only where it can be measured keeps the budget learnable.

| Focus tier | Countries | Why | Label |
|---|---|---|---|
| **Tier 1 (marketing focus)** | **Germany, Netherlands** | The largest populations of Turkish origin in the EU (Germany about 3 m, Netherlands about 0.4 m), so the TR UI and the Founder's network bridge in. Large iOS markets. The planned EU hosting is in Frankfurt (F-4) | [S] Destatis / CBS figures as widely reported; check before external use |
| Tier 1b | Austria, Belgium | Turkish-origin communities; small extra cost through the same campaigns | [S] |
| Tier 2 (organic only at first) | Ireland, Sweden, Denmark, Finland | High English proficiency, so the EN listing works without localisation | [S] EF English Proficiency Index |
| Available, not marketed | Other EU storefronts | No localisation and no focus | — |

### 8.2 Language plan

| Surface | Turkey | EU, at launch | EU, next |
|---|---|---|---|
| App UI | TR | **EN**, with TR selectable for the diaspora (the app follows the device or in-app language) | DE (first EU localisation, since Germany is tier 1 and English use is lower there [H]) |
| Store listing | TR (STORE_LISTING_DRAFT v2) | **EN** listing in every EU storefront | DE listing in the German and Austrian storefronts |
| Legal texts | TR (KVKK) | EN (GDPR), from the same counsel job (F-3) | DE, if counsel requires a local language (kit Q7) |
| Screenshots | `__dark_tr` captures | **`__dark_en` captures, still to be made (T-7)** | DE captures |

Apple shows a listing only in the languages each storefront supports. A Turkish-language phone in Germany will probably see the EN (or DE) listing, not the TR one [S]. Check this in App Store Connect before relying on TR for diaspora acquisition.

### 8.3 EUR prices and how they coexist with TR

- **How App Store pricing works [S, Apple pricing docs]:**
  - Each subscription has a base storefront price. Apple generates equivalents for every other storefront and lets us override any storefront manually.
  - Apple is the merchant of record: it collects and remits VAT and handles the EU 14-day withdrawal right.
  - Euro storefronts generally share the same EUR price point.
- **Proposal [H]:**
  - Set the **Turkey prices manually** (D-021 band).
  - Set **one manual EUR price for all euro storefronts**.
  - Let Apple auto-generate the non-euro EU storefronts (PL, SE, DK, CZ, HU, RO, BG) and review them once.
  - Never let the TR price be derived from the EUR price.

| Plan | Turkey (test band) | Euro storefronts (test band) | Note |
|---|---|---|---|
| Monthly | ₺79.90 / 99.90 / 129.90 | **€6.99 / 8.99 / 10.99** | EU anchors: Strava €10.99, Hevy €4.49 [V] |
| Annual (lead) | ₺499.90 / 649.90 / 799.90 | **€39.99 / 49.99 / 59.99** | Strava €74.99, Hevy €26.49 [V] |
| Crew Pass (5 people) | ≈ ₺1,049.90 | ≈ €79.99 | ≈ 1.6× the middle annual price |
| Trial | 7 days, annual only | 7 days, annual only | Same everywhere, for clean comparison |

- **Price gap and arbitrage:** at today's rates the TR band is far below the EUR band, the same pattern as Strava and MFP (COMPETITOR_MATRIX §2c). Purchases are bound to the Apple account's country, and changing that needs a local payment method, so arbitrage is limited [S].
- **Testing:** the EUR band is untested. P2 (Van Westendorp) needs ≥ 100 EU responses, which in practice only happens after launch (see §8.6). Until then the EUR price is a mechanical derivation, not evidence.

### 8.4 EU ASO and partnership channels

| Channel | EU proposal | Needs |
|---|---|---|
| ASO | EN keywords (multisport, fitness challenge, crew, friends, steps, running, cycling, walking, gps); a DE keyword set with the DE listing; custom product pages for runners, walkers and gym users | Name cleared (F-2/EU trademark) |
| Diaspora | Turkish student associations and community groups in Germany and the Netherlands that the Founder is already part of; same rules as E1 (no cold outreach) | Founder approval per channel |
| University sport (Hochschulsport, Dutch student sports clubs) | Crew per club, inter-club Par Challenge | Founder approval; EN materials |
| Running clubs (Berlin, Amsterdam, Vienna) | Mixed-pace Crew challenges using GPS (D-076) | Founder approval per club; no brand-name partners claimed without a signed agreement |
| Corporate wellness | Later; needs a DPA under GDPR | After product–market fit signals |

### 8.5 Budget scenarios, re-cut for TR + EU (monthly; ₺0 / €0 until the Founder approves each line, D-022)

EU CPI is assumed at **€2.5–4** [E]. It is derived from the Apple Ads Health & Fitness CPT for the UK ($1.35) and US ($1.59–1.88) [S] at about 50 % tap-to-install [E]. No German or Dutch figure was found. The TR CPI assumption ($0.8–1.5) is from §4.2. Both are placeholders until measured.

| | **Bootstrap** | **Modest** | **Push** |
|---|---|---|---|
| TR | ₺0 | ≈ ₺12,000 (Apple Ads TR) | ≈ ₺30,000 (Apple Ads + TikTok/Meta + micro-creators) |
| EU | €0 | ≈ €1,000 (Apple Ads DE + NL, EN listing) | ≈ €3,000 (Apple Ads DE/NL/AT/BE + micro-creators in the diaspora and run-crew niches) |
| Expected paid installs [E] | 0 | TR ≈ 240–440; EU ≈ 250–400 | TR ≈ 600–1,100; EU ≈ 750–1,200 |
| First test (before either scenario) | — | **TR ₺5,000 + EU €500 over 14 days**, measurement only | — |

The stop/scale rules (§4.3) apply **per region**. One region can scale while the other stops. EU paid spend also waits for the DE or EN listing and the EN screenshots.

### 8.6 Beta: Turkey only, or with EU testers?

**Recommendation [H]: a Turkey-core beta plus a small EU tester group (10–20 people, in 2–3 Crews), added once the GDPR app texts are approved.**

| Option | For | Against |
|---|---|---|
| Turkey only | Matches E1; one legal regime during the beta | The EN copy, GDPR flows, EU hosting latency and EUR pricing are untested on launch day |
| **Turkey + small EU group (recommended)** | Tests EN onboarding, the GDPR consent flow and the Frankfurt hosting before the public launch; gives the first EU price-survey responses | Needs the GDPR app texts (F-3) before the EU testers join; recruiting only through the Founder's network |
| Full EU beta | More EU signal | Spreads a ~50-person beta too thin; the loop only shows inside Crews |

- **E1:** the approved international quota already includes 2 Europe interviews (D-055). Recommend **raising it to 4–6 EU interviews**, mainly in Germany and the Netherlands. This needs a new Founder approval (D-022). The incentive is the same O1 voucher, about ₺200 in local value, up to +4 × ₺200.
- EU testers are 18+ during research (RK-022), even though the GDPR consent age is at most 16 in every member state (Art. 8) [V].

### 8.7 90-day KPIs per region (all [H]; day 0 = beta opens)

| KPI | Turkey | EU | Note |
|---|---|---|---|
| Beta users by day 30 | ≈ 40–50 (5–8 Crews) | ≈ 10–20 (2–3 Crews) | Crew-first |
| Activation (joined or created a Crew within 7 days) | ≥ 60 % | ≥ 60 % | Same bar |
| Challenge completion | ≥ 50 % | ≥ 50 % | E3 threshold |
| Fairness rating | ≥ 3.8/5 | ≥ 3.8/5 | EU sample is small; anecdotal |
| D30 retention, Crew members | ≥ 15 % | ≥ 15 % (directional) | EU n < 30 means directional only |
| Price research | P1 reserve ≥ 5 %; P2 ≥ 100 responses | P2 starts; ≥ 100 responses only after launch | |
| Day 60 go/no-go | Public TR + EU launch together (D-078), if every gate in §8.8 is met | | |
| Days 60–90 | First CPI per region (test budgets); store rating ≥ 4.5 per storefront group; paywall conversion per region | | |

### 8.8 Extra prerequisites for TR + EU (critical path, Founder actions)

| # | Item | Why | Status |
|---|---|---|---|
| EU-1 | **GDPR app texts**, in one counsel job with KVKK (F-3): privacy notice, Art. 9 explicit consent for health and fitness data, location consent, retention, the guardian text (Turkey only, see EU-6), the EN versions | Required to publish in the EU | Founder (counsel) |
| EU-2 | **GDPR Art. 27 EU representative**: a controller outside the EU that offers services to people in the EU must appoint one, unless an exemption applies | A likely **recurring cost** (a representative service); counsel to confirm | Founder (counsel + spend) [V] GDPR Art. 27 |
| EU-3 | **DSA trader status** in App Store Connect: individual or company, with public address, phone and email | Apple won't distribute in EU storefronts without it | Founder [S] |
| EU-4 | **EU trademark search** (EUIPO) covering the name and the icon mark (F-2, D-032) | An EU-wide conflict would force a rename after launch | Founder (possibly paid) |
| EU-5 | **EU hosting** (F-4, Frankfurt proposed) and a DPA with the host | Data location and a GDPR processor contract | Founder |
| EU-6 | **Age:** our 16+ gate is at or above the GDPR Art. 8 digital-consent age in every member state (13–16), so EU 16–17-year-olds need no guardian consent for the information-society service itself; counsel confirms, including health data | Keeps the EU onboarding simple | Counsel [V] Art. 8, interpretation [H] |
| EU-7 | **EN screenshots and EN listing** (T-7) | The EU listing has no captures yet | Brand / E2 |
| EU-8 | E1 EU quota raised to 4–6 (optional) | Positioning evidence from the EU | Founder approval |

### 8.9 Sources added for §8

The two Apple help links are from memory and **not opened in this session**. Check them before citing.

- [GDPR text (EUR-Lex), Art. 8, 9, 13, 27](https://eur-lex.europa.eu/eli/reg/2016/679/oj)
- [Apple — Set a price for subscriptions / storefront pricing](https://developer.apple.com/help/app-store-connect/manage-subscriptions/manage-pricing-for-auto-renewable-subscriptions)
- [Apple — DSA trader requirements](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements)
- [EF English Proficiency Index](https://www.ef.com/wwen/epi/)
- Population figures of Turkish origin (Destatis, CBS): to be checked before any external use.
