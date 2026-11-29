# Release readiness — iOS v1 (Free Private Beta)

- **Maintainer:** Governance session
- **Opened:** 2026-11-29. Founder instruction: "bu appin bitmesi lazım kritik yapıp yayına hazır hale getirin".
- **Target:** the TestFlight external beta first, then App Store review. iOS only (D-071).
- **State:** the app runs end to end on the simulator against a local backend. Every module is built and tested (pytest 263, flutter test 84, at a780d5e). The release blockers below are mostly **accounts, legal and hosting**, which only the Founder can do (D-030 excludes spend, contracts and external accounts).

Status values: **Done** · **In progress** · **Not started** · **Founder** (needs a Founder action).

## A. Founder actions (the critical path)

| # | Item | Why it blocks release | Status |
|---|---|---|---|
| F-1 | **Apple Developer Program** enrolment (paid, yearly) | Needed for TestFlight, App Store Connect, Sign in with Apple keys and push | **Done**: team BD7CG2C5RV; App ID `dev.projectnext.app` and the App Store Connect app (Apple ID 6840634142) exist (D-082) |
| F-2 | **App name and trademark check** (OQ-009; store name now "OnPar: Cross-Sport Challenges", D-082, with a known OnPar conflict to clear) | Sets the bundle ID, the store listing and the icon wordmark (D-032) | Founder |
| F-3 | **Counsel-approved legal texts**: privacy notice (needs a public URL), KVKK/GDPR consents, guardian text for 16–17, location consent (D-076), route retention, 12-month audit retention (G-9), purge ledger (D-077), crash-report toggle as a device preference rather than a consent purpose (T-6) | App Store requires a privacy policy URL; the release build fails while placeholders remain (A-3 gate) | Founder |
| F-4 | **Hosting decision** (ADR-0008): production API + Postgres in the EU/TR region, a domain and TLS | The app needs a reachable HTTPS backend | **Partly done**: free staging on Render + Supabase, Frankfurt (D-083), live at https://onpar-api.onrender.com. Production hosting (no sleep, backups, purge-ledger volume) still open |
| F-5 | **Google Cloud OAuth client** (Google sign-in) and **Apple Services ID/key** | Real sign-in replaces the DEV stub (ADR-0006) | Founder (after F-1) |
| F-6 | **Food data source** (RK-006) | Fuel has only 20 sample rows | Founder |
| F-7 | **App Store Connect answers**: privacy "nutrition label", age rating, Health/Fitness category, export compliance | Submission form; the drafts come from PrivacyInfo.xcprivacy and the compliance matrix | Founder (governance drafts) |
| F-8 | **E1 evidence** or a waiver before the public beta (D-070) | Product validation gate | Founder |
| F-10 | ~~EU DSA trader status~~. Not needed: the markets are Turkey + USA (D-079) | — | Not required |
| F-11 | **US privacy review** (state consumer health-data laws, e.g. Washington MHMDA; US privacy notice) and a hosting DPA, counsel to confirm (D-079), US minors are out of scope: the US is 18+ (D-081); counsel only confirms that self-declared age is enough. The EU Art. 27 representative is not needed | Required for the US storefront | Founder |
| F-9 | Arabic copywriter (optional for a TR/EN beta; ar is hidden in release, A-4) | Arabic launch | Founder (can defer) |

## B. Team work (no Founder action needed)

| # | Item | Owner | Status |
|---|---|---|---|
| T-1 | GPS recording: simulator demo record → summary → save; Live Activity | E2 | Done (e9419e5) |
| T-2 | **Production configuration**: API base URL via `--dart-define` per flavor; no DEV stub in release (compile-time guard + test); release build smoke (`flutter build ipa --no-codesign`) | E2 | Done (29e98cd) |
| T-3 | **Real Sign in with Apple / Google code path** behind config (ADR-0006), tested against local doubles; switched on once F-1/F-5 exist | E2 | Done behind config (29e98cd); live needs F-1/F-5 + pyjwt[crypto] |
| T-4 | **App icon and launch screen**, a figurative Pist lap mark with no letters (docs/design/brand/app-icon-v1). **Provisional for internal and TestFlight builds only:** D-032 counts a figurative mark as a logo, so F-2's clearance must cover it (or the Founder accepts it) before public release | Brand → E2 | Done, provisional (220b102) |
| T-5 | **Server deploy package**: Dockerfile, production settings (no DEV auth, secrets from env), migrations on deploy, health check, a backup plan; tested locally | E2 | Done (752d083); the image build waits on the Founder download OK |
| T-6 | **Error and crash visibility** without a paid vendor: structured server logs; an on-device crash log in the app, opt-in to send | E2 | Done (757ad91) |
| T-7 | Store listing v2 leading with cross-sport + Crews (from MARKET_SCAN_2026-11-29); screenshots from the Pist captures | Brand | Done: TR + US EN listing and both 6-shot screenshot sets approved by Brand |
| T-8 | App Store review notes: a demo account, how HealthKit and location are used, the minors policy | Governance + Brand | Draft done (APP_REVIEW_NOTES_DRAFT); needs T-11, F-4, F-1 |
| T-11 | **Review seed**: a reviewer account with a Crew, an active mixed-sport challenge and an invite code, creatable on prod by a one-off command | E2 | Done (b806bb0, TR/EN) |
| T-9 | Phase 5 audit leftovers: G-5 fairness harness (the anchor result is open), G-9 after F-3 | Challenge + E2 | In progress |
| T-12 | **Breach notification runbook** (FTC Health Breach Notification Rule, KVKK 72 h): who decides, timelines, templates (D-079) | Governance + E2 | Not started |
| T-13 | **US 18+ gate (D-081)**: sign-up refuses US-region under-18s and stores nothing; a 16–17 account cannot switch to `US`; app copy for the US refusal; tests | E2 | Done |
| T-14 | **Photo meal analysis infrastructure (D-084)**: analyzer interface + fake, `/fuel/photo-analyses` endpoint behind a flag, consent purpose, app capture → review → confirm flow, tests. The real AI provider waits on the Founder | E2 | Done with a fake provider; real provider waits on the Founder |
| T-10 | Full regression on a **real iPhone** (HealthKit + GPS outdoors), per [DEVICE_CHECKLIST_T10.md](../engineering/DEVICE_CHECKLIST_T10.md) | Founder holds the device; E2 runs it | Checklist ready; run pending |

## C. Done (evidence in the git history)

Arena, Crews and engine (Phase 4); deletion and export across all modules; consent enforcement; privacy manifest including precise location; localized HealthKit and location strings; no Health Connect on iOS; owner-scoped offline logs; ISO par week; Pist redesign signed off by Brand; release gate on legal placeholders; GPS API and screens.

See also: [MARKET_SCAN_2026-11-29.md](../growth/MARKET_SCAN_2026-11-29.md), [PHASE_STATUS.md](PHASE_STATUS.md).
