# EU launch: copy that is TR- or KVKK-specific, and its GDPR equivalent

> **DEFERRED (D-079, 2026-11-29):** v1 launches in Turkey and the USA. EU localisation comes later, so this list is parked until then. B-1 (export includes routes) is done and applies everywhere. For the US see [US_COPY_FLAGS.md](US_COPY_FLAGS.md).

- **Owner:** Brand.
- **For:** governance, then the Founder and counsel (F-3).
- **Date:** 2026-11-29.
- **Scope:** UI copy in `phase3/l10n/app_{en,tr}.arb` and the store listing. Legal texts themselves (the privacy notice, consent bodies and guardian notice) are counsel's and load verbatim (D-053/D-054). This list only says **which ones need an EU version**, and where UI copy must change.
- **Linked from:** STORE_LISTING_DRAFT (EU section).

The region picker (S-010: Türkiye / Europe) already decides "which privacy rules apply" (`regionBody`). Everything below hangs off that choice.

## A. Needs an EU (GDPR) version from counsel: legal texts

| # | Item | TR today | What changes for EU | Severity |
|---|---|---|---|---|
| A-1 | **Privacy notice** (`consentReadFull` opens it) | KVKK aydınlatma metni | A GDPR Art. 13 notice, which must list: the controller and contact; a DPO or EU representative (Art. 27) if the controller isn't in the EU; purposes and **lawful basis** per purpose; retention; recipients and processors; **international transfers** (TR ↔ EU hosting, ADR-0008); rights (access, rectification, erasure, portability, objection, withdrawing consent); and the **right to complain to a supervisory authority**. EN copy. | **Blocker** for EU |
| A-2 | **Consent bodies** for health purposes (steps, workouts, distance) and Fuel | KVKK açık rıza | GDPR Art. 9(2)(a) **explicit consent** for special-category (health) data: per purpose, as a clear affirmative act, not a condition of the service, and withdrawable at any time. The UI already does this mechanically (separate toggles, off by default). The text must say so in GDPR terms. | Blocker |
| A-3 | **Guardian notice** (S-013, `guardianTitle`) for 16–17 | Under TR law, minors under 18 need a guardian | Under GDPR Art. 8 the digital-consent age is at most 16 in every member state, so **16–17-year-olds in the EU consent themselves**. I propose that S-013 is shown **only when region = Türkiye**. Counsel must confirm this, including Art. 9 health consent by a 16–17-year-old in each target state. The R-MIN product protections stay for everyone. | Blocker (logic + text) |
| A-4 | **Location consent** (`consentPurposeLocation`, D-076) | Pending counsel | Location isn't health data, but its lawful basis (consent) and route retention must be in the EU notice. | High |
| A-5 | **30-day deletion window** (`deleteConfirmBody` and the others) | Approved for TR (D-043, "legal check per region") | GDPR Art. 17 says "without undue delay". Counsel must confirm that a 30-day user-restorable window is acceptable in the EU, and say so in the notice. If not, the EU gets a shorter window; the copy uses `{date}` and needs no change. | High |
| A-6 | **Cross-border transfer** of data between TR and the EU | KVKK Art. 9 transfer rules | Both directions need a mechanism (standard contractual clauses, an adequacy decision or explicit consent) depending on where hosting lands (F-4). This is notice text only; there's no UI change unless consent is the mechanism. | High |
| A-7 | **Crash reports** (`settingsCrashReports`, T-6) | Device preference | Under ePrivacy Art. 5(3) and GDPR, storing and sending crash data from the device needs consent unless it's strictly necessary. Ours is opt-in and off by default, which fits. Counsel should confirm the "preference, not a consent purpose" framing holds in the EU. | Medium |

## B. UI copy changes

| # | Key | Change | Status |
|---|---|---|---|
| B-1 | `exportBody` | Portability (Art. 20) must cover all of the user's data. It omitted **GPS routes** (D-076). Now: "…your account, activity, recorded routes (GPX), food logs, challenges, crews and settings." | ✅ Done (EN/TR) |
| B-2 | `regionEurope` | "Europe" is ambiguous (the UK, Switzerland and Norway aren't in the EU, though the UK GDPR is close). I propose **"European Economic Area (EEA) or UK"** / **"Avrupa Ekonomik Alanı (AEA) veya Birleşik Krallık"**, if counsel agrees that the same rules apply to the UK. | Proposed, counsel decides |
| B-3 | `consentIntro` | Already GDPR-aligned ("stays off until you turn it on", "change any of them later"). | OK, no change |
| B-4 | `consentFooter` | "You can use the app without turning any of these on." This is the "not a condition of service" point, and it's correct. | OK, no change |
| B-5 | Settings | **The right to complain** to a supervisory authority, and a **privacy contact**, should be reachable in-app. I propose a "Privacy contact" row in Settings → Hakkında that opens that section of the notice. | Proposed, text waits on A-1 |

## C. Store listing (EU)

- **The EN listing claims are EU-safe:** no data sale, no ads, in-app deletion, 16+, not a medical device.
- **Trader status:** DSA trader status must be declared (Founder, F-7). Without it there is no EU distribution, and the trader contact appears publicly on EU listings.
- **Age rating:** 16+ is our in-app gate. The App Store questionnaire applies to all storefronts.

## D. Not affected

- Copy that is R-MIN-based (16–17 product protections, D-069): it applies in every region.
- Health and location purpose strings (InfoPlist): they are region-neutral and true everywhere.
- ar: stays hidden.
