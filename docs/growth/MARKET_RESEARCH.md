# PROJECT NEXT — G1 Market Validation Report

**Status:** Proposed (Phase 1 deliverable 6) · **Date:** 2026-11-24, re-based on D-021 / D-025 / D-027 the same day · **Phase:** G1 validation (no prelaunch work started)
**Decisions applied:** D-021 pricing hypotheses (TR ₺79.90 / 99.90 / 129.90 monthly; ₺149–199 superseded) · D-022 conditional validation limits · D-025 target regions (TR, Europe, Americas, Arab countries) · D-027 minimum user age 16+. **No price in this document is Approved.**
**Companion docs:** [COMPETITOR_MATRIX.md](COMPETITOR_MATRIX.md) · [VALIDATION_PLAN.md](VALIDATION_PLAN.md) · [EXPERIMENT_LOG.md](EXPERIMENT_LOG.md)

**Evidence labels:** **[V]** verified primary source · **[S]** secondary source · **[E]** estimate · **[H]** hypothesis. **No customer interviews have been run yet.** Every statement about what users want is either a cited secondary finding or a hypothesis.

---

## 0. Executive summary

1. **The market is real, crowded and price-anchored low in Turkey.** Strava's standard plan on the Turkish App Store is ₺129.99/month or ₺799.99/year (≈₺67/month). Hevy is ₺29.99/month or ₺159.99/year, and MyFitnessPal is around ₺134.99/month [V, App Store TR, 2026-11-24]. ₺199/month would have been above every mass-market competitor we checked. That band is now superseded by D-021: the Turkey test set is **₺79.90 / ₺99.90 / ₺129.90 per month**, all hypotheses. The same discounting pattern shows up in the other target regions (COMPETITOR_MATRIX §2c), so prices must be set per region, not as one global USD price.
2. **Social competition has real behavioural evidence behind it, but not for our exact product.** In a randomised trial (STEP UP, JAMA Intern Med 2019, n=602), gamification with *competition* raised physical activity the most of three social designs, and the effect held during follow-up [V]. The participants were overweight adults on step goals, not young multi-sport users, so the evidence supports the mechanism but not the market.
3. **Freemium converts poorly, so the free base must be large.** RevenueCat's 2026 benchmark reports median Day-35 trial-to-paid of 10.7% for hard paywalls versus 2.1% for freemium [S, vendor report]. Health & Fitness D30 retention is commonly reported at 3–8% [S, vendor benchmarks]. **With our very generous free tier, a 2–4% payer rate is a realistic planning assumption, not a pessimistic one.**
4. **The nutrition table stakes rose in 2025.** MyFitnessPal acquired Cal AI, a photo-logging app reported at $30–40M annual revenue [S]. Young users will compare our manual logging with AI photo logging. That is a scope and cost risk, not a reason to change scope now.
5. **Our biggest untested risk is cross-sport scoring fairness.** It is the differentiator, and no competitor has solved it. If users don't perceive the scoring as fair, the ARENA module, and with it the growth loop, fails.
6. **Recommendation:** run the low-cost experiments and 15–20 interviews in VALIDATION_PLAN.md before any prelaunch spend. ₺5,000 is a planning cap, not spending authority: each paid item needs its own Founder approval (D-022). No domain, ads, publication or external contact without approval.

---

## 1. Market context

| Fact | Value | Label / source |
|---|---|---|
| Turkey population aged 15–24 (end of 2025) | 12.71M (14.8% of 86.09M) | [S] TÜİK "İstatistiklerle Gençlik 2025" via dunya.com, medyascope |
| Youth share trend | Falling (14.9% → 14.8% in a year) | [S] same |
| Turkey Digital Fitness & Well-Being market revenue 2024 | US$803–861M (two Statista pages disagree; probably includes wearables) | [S/E] Statista Market Insights, not verified |
| Strava global users | 180M+, 185+ countries | [S] Strava Year in Sport 2025 coverage |
| Strava clubs | ~1M clubs; new clubs nearly 4× in 2025 | [S] same |
| Users tracking several sports on Strava | 54% | [S] same. **Relevant to the cross-sport thesis** |
| Strava strategic moves | Acquired Runna (Apr 2025) and The Breakaway; Strava+Runna bundle ₺1,599.99/yr in TR | [S] Engadget, TechCrunch; [V] App Store TR |
| Apple TR price-tier change | Automatic tiers revalued 17 Nov 2025 because of lira depreciation | [S] 9to5Mac |
| Run-club culture in Istanbul | Active community events (e.g. Kadıköy runs with hundreds of RSVPs on Luma); no quantitative data found | [S, anecdotal] |

**What we could not verify:** Turkish fitness-app MAU, Turkish subscription penetration, Turkish downloads by app. These need Sensor Tower / data.ai (paid), or the proxy experiments in the validation plan. **We are not estimating a Turkish TAM/SAM/SOM in money yet.** A number built on these unknowns would be false precision.

---

## 2. Competitive landscape (summary — full detail in COMPETITOR_MATRIX.md)

| Cluster | Players | Their strength | Their weakness vs our thesis [H] |
|---|---|---|---|
| Social activity networks | Strava, Garmin Connect | Network effects, data lock-in, 180M users | Per-sport competition, no nutrition, rising prices |
| Nutrition trackers | MyFitnessPal (+Cal AI), YAZIO, Diyetkolik, Lifie | Food databases, habit of daily logging | Little social layer, paywalled conveniences |
| Strength loggers | Hevy, Ladder | Loyal gym users; Hevy very cheap | Single-sport |
| Challenge apps | Stridekick, StepBet | Purpose-built challenges | Steps-only, small, US-centric; money stakes hard in TR |

**The honest read:** PROJECT NEXT is a *bundle* of three categories with incumbents in each. Bundles win only when the integration produces something none of the parts can, and here that is the fair cross-sport Crew challenge. If that is not compelling, users will keep Strava + YAZIO + WhatsApp.

---

## 3. SWOT

| **Strengths** [H] | **Weaknesses** [H] |
|---|---|
| Single app for activity + nutrition + group challenges | Five modules at launch = large surface to make excellent with a small team |
| Cross-sport scoring is a novel, explainable hook | No network effect at launch; a social app is empty until Crews exist |
| Local insight: Turkish language, foods, campus culture | Nutrition DB cost & quality for Turkish foods is unknown |
| Low cost base in Turkey vs. global competitors | Free tier is generous → low payer conversion (2.1% freemium median, [S]) |

| **Opportunities** | **Threats** |
|---|---|
| 54% of Strava users track multiple sports [S] | Strava adds better challenges / group features (it has the users and capital) [H] |
| Competition-based social gamification increases activity in an RCT [V] | AI photo logging (Cal AI → MFP) resets nutrition expectations [S] |
| User resentment of paywalls (MFP barcode, Garmin Connect+) [S] | TRY inflation erodes fixed prices; store price tiers move [S] |
| Run-club / group-fitness social trend among young adults [S, anecdotal] | Shrinking youth cohort in Turkey [S] |
| Turkish food DB gaps in global apps [S, weak evidence] | D30 retention in category is 3–8% [S]; social apps die without density |
| | Health-data regulation (KVKK special-category data, store policies), see G4 |

---

## 4. Target customer profiles (hypotheses, to be validated by interviews)

> These are **proto-personas**. They are built from secondary evidence and the Founder's audience hypothesis, not from interviews. Interviews will confirm, merge or kill them.

### P1 — "The Campus Crew Starter" (primary hypothesis)
- 19–24, university student in Istanbul, trains 3–4×/week with a mix of activities (gym, football, running, campus sports).
- Already in a WhatsApp/Instagram group with friends who "keep each other honest".
- Uses 1–2 free apps; pays for Spotify Student (₺60) and maybe one more subscription.
- **Hypothesised pain:** friends do different sports, so there is no fair way to compete; motivation fades after 2–3 weeks.
- **Why they matter:** they're the most likely *Crew creators*, and creators drive invitations.
- **Risk:** low willingness to pay.

### P2 — "The Body-Goal Tracker"
- 22–30, young professional, logs calories during a cut/bulk, often on MyFitnessPal or YAZIO, and trains at the gym.
- **Hypothesised pain:** two or three separate apps; Turkish foods missing or wrong; paywalled barcode.
- **Why they matter:** highest likelihood of paying (already used to nutrition subscriptions) [H].
- **Risk:** may not care about social challenges at all, and nutrition trackers are a crowded market.

### P3 — "The Social Joiner"
- 18–28, irregular exerciser, joins because a friend invited them; motivated by belonging, not metrics.
- **Hypothesised pain:** intimidated by performance-focused apps like Strava.
- **Why they matter:** they're the invitation conversion target and determine whether the loop compounds.
- **Risk:** highest churn; sensitive to unfair or elitist leaderboards.

### P4 — International user (Europe, Americas, Arab countries; in scope from launch per D-025)
- 18–30, same behavioural profile as P1–P3 but outside Turkey. Likely already on Strava/MFP/Hevy at local prices (COMPETITOR_MATRIX §2c).
- **Hypothesised difference:** stronger incumbent habits; English-first in Europe and the Americas; Arabic (RTL) in Arab countries.
- **G1 coverage:** a small remote interview quota (VALIDATION_PLAN §1.2), mainly to check whether P1–P3 pains travel. These interviews are not enough to size any region.
- **Age:** the product minimum is 16+ (D-027), but interviews and E3 recruit **18+ only** until consent rules for 16–17-year-olds are cleared per region (RK-022).

---

## 5. Jobs-to-be-done (hypotheses)

| Persona | Job statement | Current solution | Switching trigger to test |
|---|---|---|---|
| P1 | When my friends and I train in different ways, I want a fair way to compete, so that we stay motivated together. | WhatsApp group, screenshots, Strava for those who run | Does a friend group have a real argument about "who did more"? |
| P1 | When motivation dips mid-semester, I want an external commitment, so that I don't quit. | Gym buddy, New Year resolutions | Count of "I quit after X weeks" stories |
| P2 | When I'm on a cut, I want fast and accurate logging of Turkish meals, so that I hit macros without effort. | MFP/YAZIO + manual guesses | Time and frustration logging *mantı* or *ev yemeği* |
| P2 | When I see my progress, I want to compare it with past periods, so that I know the effort works. | Spreadsheets, app history | Willingness to pay for historical analytics |
| P3 | When a friend invites me, I want to contribute without being the weakest, so that I belong. | Not participating | Reaction to cross-sport, effort-based scoring vs. raw distance |

---

## 6. Positioning alternatives (historical; resolved by D-031)

| # | Positioning | Lead module | For | Against [H] |
|---|---|---|---|---|
| A | **"Every sport counts."** Fair challenges for friends who train differently. | ARENA | Unique, matches the thesis, explains Crews | Hinges on scoring fairness; niche if multi-sport groups are rare |
| B | **"Your Crew keeps you going."** Accountability with friends, with tracking included. | ARENA + HOME | Broad emotional benefit; fits P3 | Generic; Strava/Ladder claim similar |
| C | **"Track it all, win together."** Training + nutrition + challenges in one app. | All | Matches the full scope | Feature-list positioning; weakest differentiation |
| D | **"Built for Turkish tables and Turkish campuses."** Local-first. | FUEL + ARENA | Defensible locally | Doesn't travel to international markets |

**Decided (D-031):** positioning "The Fair Race" (Brand option A; closest to G option A above, with par-based scoring). E2 now tests headlines within it (LANDING_PAGE_DRAFT.md). The alternatives above are kept for the record.

---

## 7. Assumption status board

| # | Assumption | Status | Evidence |
|---|---|---|---|
| A1 | Social competition increases physical activity | **Supported (mechanism)** | STEP UP RCT: competition arm most effective, sustained in follow-up [V]. Population differs from ours. |
| A2 | Young adults want social, group-based fitness | **Partially supported** | Strava clubs ~4× growth in 2025, run-club trend coverage [S]. No Turkey-specific data. |
| A3 | Users want *cross-sport* fair competition | **Untested** | 54% of Strava users are multi-sport [S]. Whether they want to *compete* across sports is unknown. |
| A4 | Users want tracking + nutrition + challenges in **one** app | **Untested; mild counter-evidence** | Market leaders are specialists. Strava bundles coaching (Runna), not nutrition. |
| A5 | Personal tracking creates daily utility | **Partially supported, weak for retention** | Logging is a daily habit for nutrition-app users, yet category D30 retention is 3–8% [S]. |
| A6 | Social challenges create invitations (viral loop) | **Untested** | Stridekick's model (organiser invites friends) exists, but its scale is small (6 TR ratings). No k-factor data public. |
| A7 | Free core + Pro analytics will monetise | **Weakly contradicted at our price points** | Freemium median trial→paid 2.1% vs 10.7% hard paywall [S]. Health & Fitness first-renewal retention 30.3%, lowest of categories (Adapty) [S]. |
| A8 | ~~₺99–199/month~~ → D-021: ₺79.90 / 99.90 / 129.90/month is an acceptable Pro price in Turkey | **₺149–199 contradicted and superseded; D-021 set untested** | Strava ₺129.99/mo, MFP ~₺134.99/mo, Hevy ₺29.99/mo, Spotify Student ₺60 [V/S]. ₺129.90 equals Strava's monthly price, so it is the stress point of the set. |
| A9 | Monthly plans are the main revenue unit | **Contradicted** | In Health & Fitness, annual plans dominate (60.6% of subscriptions, Adapty 2026) [S]. Cheap annual plans retain far better than monthly ones (RevenueCat 2025) [S]. |
| A10 | Istanbul is the right beachhead | **Untested, plausible** | Density, universities, visible run-club scene [S anecdotal]. |
| A11 | Turkish food data is a real gap in global apps | **Weak signal only** | One YAZIO review [S, n=1]; local apps exist and compete on this. |
| A12 | ~~International expansion later~~ → D-025: a global launch (TR, Europe, Americas, Arab countries) is viable | **Untested; hard** | Competing head-on with Strava/MFP in their home markets at local prices (§2c). Adds GDPR, US state health-privacy, Gulf data-protection and Arabic RTL requirements. |
| A13 | Price sensitivity is similar across regions (one price ladder, converted) | **Contradicted by competitor behaviour** | Strava, MFP and Hevy all discount strongly by storefront (COMPETITOR_MATRIX §2c) [V]. |

---

## 8. Pricing implications (input to the WTP research plan — no final price recommended)

- **Benchmarks per month (TR):** Hevy ≈ ₺13 (annual) to ₺30 · YAZIO ≈ ₺30–35 (annual) · Diyetkolik ≈ ₺42 (annual) to ₺90 · Strava ≈ ₺67 (annual) to ₺130 · MFP ≈ ₺135 monthly.
- **Monthly test set (D-021, hypotheses):** ₺79.90 / ₺99.90 / ₺129.90. ₺149–199 is superseded.
- **Annual and regional options** are to be evaluated (D-021). The proposed test bands are in VALIDATION_PLAN §2.1. They are research inputs only, and the final price stays a Founder decision (OQ-006).
- Annual plans dominate the category (A9), so every monthly test point is paired with an annual equivalent.
- **Crew-level pricing** is worth testing (Stridekick's "organiser pays" model). One Pro user unlocking advanced Crew management for 8 friends may convert better than individual analytics.
- Fees, VAT and digital service tax are modelled in G4. Store commissions are 15% under the small business / first-year subscription programmes and 30% standard (verify in G4).

---

## 9. Phase G1 recommendation & decision request

**Proceed to validation fieldwork (VALIDATION_PLAN.md) before any G2 prelaunch work.** Status after D-021/D-022:
1. Interview programme approved conditionally (D-022). Recruitment messages, incentives and consent use still need separate Founder approval and legal review (RK-017).
2. Experiments approved as a plan. ₺5,000 is a planning cap only, and each paid item needs its own approval.
3. Proto-personas, including the international P4 (D-025), remain to be confirmed by interviews.
4. ~~₺199 in the test set~~: resolved by D-021.

**Kill / pivot signals we commit to in advance:**
- Fewer than 30% of interviewed P1s report a "different sports, can't compete fairly" problem unprompted → reposition away from A (cross-sport).
- Fewer than 25% of E3 (concierge Crew test using CHALLENGE_RULES modes) groups complete a two-week challenge → revise the mechanism first; core scope changes only with Founder approval (D-018).
- Fewer than 3% of landing-page visitors from target channels join the waitlist under any positioning variant → the message isn't landing.

## Sources
- TÜİK youth statistics (via press): <https://www.dunya.com/ekonomik-veriler/genc-nufusta-dusus-egilimi-genclerin-yuzde-233u-ne-egitimde-ne-istihdamda-haberi-825105>, <https://medyascope.tv/2026/05/14/turkiyede-genc-nufus-orani-yuzde-148e-geriledi/>
- Statista Turkey Digital Fitness & Well-Being: <https://www.statista.com/outlook/hmo/digital-health/digital-fitness-well-being/turkey>
- Strava Year in Sport 2025: <https://www.bikeradar.com/news/strava-year-in-sport-2025>, <https://the5krunner.com/2025/12/04/strava-2025-year-in-sport-report-apple-watch-coros-gen-z/>
- Strava–Runna: <https://www.engadget.com/apps/strava-buys-uk-based-personalized-running-plan-app-runna-133044850.html>
- STEP UP RCT (Patel et al., JAMA Intern Med 2019): <https://pmc.ncbi.nlm.nih.gov/articles/PMC6735420> · BE FIT (2017): <https://pmc.ncbi.nlm.nih.gov/articles/PMC5710273> · iDiabetes: <https://pmc.ncbi.nlm.nih.gov/articles/PMC8144928>
- RevenueCat State of Subscription Apps 2026: <https://www.revenuecat.com/state-of-subscription-apps-2026/> · 2025: <https://revenuecat.com/state-of-subscription-apps-2025>
- Adapty State of In-App Subscriptions 2026: <https://adapty.io/state-of-in-app-subscriptions-2026>
- Retention benchmarks: <https://uxcam.com/blog/mobile-app-retention-benchmarks/>, <https://www.adjust.com/blog/what-makes-a-good-retention-rate/>, <https://businessofapps.com/data/health-fitness-app-benchmarks>
- Cal AI: <https://appfigures.com/resources/insights/20250228/4-this-is-where-ai-shines-(and-generates-millions)>, <https://letsdatascience.com/news/cal-ai-sells-to-myfitnesspal-after-rapid-growth-f789c949>
- Apple TR price change: <https://9to5mac.com/2025/10/30/new-app-store-prices-for-poland-switzerland-and-turkiye-coming-november-17/>
- Istanbul running clubs: <https://theculturetrip.com/europe/turkey/articles/istanbuls-best-running-clubs/>, <https://luma.com/mtlmu33n?locale=tr>
- Competitor sources: see COMPETITOR_MATRIX.md
