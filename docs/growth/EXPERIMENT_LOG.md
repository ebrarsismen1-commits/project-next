# PROJECT NEXT — Experiment Log

Every experiment is logged **before** it starts (hypothesis + pass threshold) and updated when it ends. Never edit a threshold after data arrives; add a note instead. Never record an interview, result or sign-up that did not happen (D-022).

| ID | Status | Start | End | Hypothesis | Pass threshold | Result | Decision | Owner |
|---|---|---|---|---|---|---|---|---|
| E0 | Desk part in progress (D-015): App Store TR, DE, GB, US, BR, SA, AE read. Google Play, other storefronts and in-app paywall checks pending (accounts: Founder only) | 2026-11-24 | — | Store listings and paywalls confirm desk price anchors per region | n/a (descriptive) | Partial: COMPETITOR_MATRIX §2a/§2c | — | G1 / Founder |
| E1 | Materials ready ([kit](E1_INTERVIEW_KIT.md)). Consent texts approved on Founder report (D-053/D-054; no written opinion on file). Recruiting request approved (D-055, O1). Founder checklist: [E1_FOUNDER_CHECKLIST.md](E1_FOUNDER_CHECKLIST.md). Blocked: Founder pre-flight (placeholders, counsel Q4/Q5/Q7, written approval on file) | — | — | ≥50% of P1 report a cross-sport fairness problem unprompted | ≥4/7 P1 strong · ≤1/7 fail | — | — | Founder |
| E2 | Copy drafted ([LANDING_PAGE_DRAFT.md](LANDING_PAGE_DRAFT.md)); NOT publishable: trademark clearance (D-032), data terms (RK-017), publication approval (D-022) | — | — | One of three "Fair Race" headlines (D-031) reaches qualified waitlist conversion | ≥8% best variant, ≥150 visitors/variant | — | — | Founder |
| E3 | Materials ready ([kit](E3_CONCIERGE_TEST.md)), aligned with C's E3_SCORING_INPUT (par-based Par Challenge, A/B cap 100 % vs 110 % (D-041; 120 % arm dropped); RPE kept only as hidden comparison variant). Blocked: recruitment approval, consent legal review | — | — | Mixed-sport groups complete a 14-day Par Challenge and rate it fair; C-H1–H4, H6, OD-15 | ≥50% completion, fairness ≥3.8/5, C-H2/H3 majority acceptance | — | — | Founder |
| E4 | Blocked with E2 (D-022) | — | — | ≥5% of sign-ups reserve Founding Pro at ₺79.90/mo (D-021 set: 79.90 / 99.90 / 129.90) | ≥5% at ₺79.90 and a drop by ₺129.90 | — | — | Founder |
| E5 | Desk part ready to run once competitor accounts exist (Founder). Diary blocked by recruitment approval | — | — | Global apps fail on ≥25% of common Turkish meals | ≥25% fail rate + ≥1 failure/user/day | — | — | Founder |

## Desk research log
| Date | Item | Finding | Source |
|---|---|---|---|
| 2026-11-24 | TR App Store IAP prices for 8 competitors | See COMPETITOR_MATRIX §2a | apps.apple.com/tr |
| 2026-11-24 | Benchmarks: freemium vs hard paywall conversion, H&F retention | See MARKET_RESEARCH §0, §7 | RevenueCat 2026, Adapty 2026, UXCam, Adjust |
| 2026-11-24 | Regional App Store prices (Strava, MFP, YAZIO, Hevy) for DE, GB, US, BR, SA, AE | See COMPETITOR_MATRIX §2c; regional test bands derived in VALIDATION_PLAN §2.1 (hypotheses) | apps.apple.com/{de,gb,us,br,sa,ae} |

## Change log
| Date | Change | Reason |
|---|---|---|
| 2026-11-24 | Pricing re-based on D-021; ₺149–199 superseded; regional bands added | D-021, D-025 |
| 2026-11-24 | E3 switched from minutes × RPE to C's par-based Par Challenge; RPE kept as labelled comparison | RK-019, D-018 |
| 2026-11-24 | Spend/publication limits applied to E1–E5; E2/E4 draft-only | D-022 |
| 2026-11-24 | Interviews and E3 restricted to 18+; international interview quota added | D-027 / RK-022, D-025 |
| 2026-11-25 | E3 arm B changed from a 120 % to a 110 % cap; Q6 asked to all groups; unit_type split added. Thresholds unchanged | D-041 (C2 synthetic simulations, SCORING_SIMULATIONS F3) |
| 2026-11-25 | "Personal Goal Race" renamed "Par Challenge" in G docs | D-037 |
| 2026-11-25 | E3 daily cap formula updated to D-038 (m = 2.0, daily cap ≤ 50 % of weekly par; sessions ≤ ceil(par/2)) | D-038 |
| 2026-11-25 | E3 daily cap upper limit changed from 50 % to 75 % of weekly par; session-unit rounding pending C | D-042 |
| 2026-11-25 | E3 session-unit daily cap rule filled in from C (ceil, par − 1 term, par 1 → 1) | CD-026 / CD-033 (C), D-042 |
| 2026-11-26 | E1 status: consent cleared on Founder report; recruiting request (channels, 24 interviews, screener, ₺200 voucher option, ~4-week timeline) drafted for Founder. No consent text changed | D-053, D-054, D-022 |
| 2026-11-26 | E1 recruiting approved; one-page Turkish Founder checklist added (pre-flight, form build with S1 gate, channel map, day-14 quota check) | D-055 |
| 2026-11-29 | GO_TO_MARKET_V1 drafted: TR-first sequence, freemium boundary (never pay-to-win), D-021 price bands as hypotheses, pricing experiments P1–P5, 3 ad scenarios with stop/scale rules, 90-day KPIs. No spend, no publication | Founder request via governance; D-021, D-022 |
| 2026-11-29 | GO_TO_MARKET_V1 §8 rewritten for the **Turkey + USA** launch (D-079 corrects D-078, which recorded the EU by mistake): US positioning and ASO, USD bands vs Motion, MoveTogether and Strava, US channels, US prerequisites (MHMDA, FTC HBNR, USPTO, Frankfurt hosting), a US beta cohort, KPIs per region, and the measurement test plan (₺5,000 + USD 500, 14 days, D-080). EU kept as a later phase | D-079, D-080 |
