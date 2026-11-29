# US launch (D-079): copy that is TR- or KVKK-specific, and its US equivalent

- **Owner:** Brand.
- **For:** governance, then the Founder and counsel (F-3).
- **Date:** 2026-11-29.
- **Scope:** UI copy in `phase3/l10n/app_{en,tr}.arb` and the store listing. Legal texts (the privacy notice, consent bodies and guardian notice) are counsel's and load verbatim (D-053/D-054); this list says **which ones need a US version**. It replaces the EU list for v1 (EU_GDPR_COPY_FLAGS, deferred).
- **Not legal advice:** these are flags for counsel. US law here is state-by-state, and applicability depends on the facts (users, revenue, data).

## A. Needs a US version from counsel: legal texts

| # | Item | TR today | What a US version needs | Severity |
|---|---|---|---|---|
| US-1 | **Privacy policy** (`consentReadFull`, and the public URL for the App Store) | KVKK aydınlatma metni | A US privacy policy that covers the state privacy laws (California CCPA/CPRA and the other comprehensive state laws):<ul><li>categories collected, purposes, retention;</li><li>"we do not sell or share personal information";</li><li>the rights to know, delete and correct;</li><li>**sensitive personal information**: health data and precise location;</li><li>how to make requests, and a contact.</li></ul> | **Blocker** |
| US-2 | **Consumer health data** (steps, workouts, distance, Fuel) | KVKK açık rıza | Washington's **My Health My Data Act**, and similar laws in Nevada and Connecticut, require:<ul><li>a **separate consent to collect** consumer health data;</li><li>a separate consent to share it (we don't share);</li><li>a standalone **Consumer Health Data Privacy Policy** linked prominently.</li></ul>Our per-purpose, off-by-default toggles fit the mechanics. The consent text and the separate policy are counsel's, including whether Washington users can be served without it. | **Blocker** |
| US-3 | **Minors 16–17 and the guardian notice** (S-013, R-MIN) | Under TR law, under-18s need a guardian | COPPA (under 13) doesn't apply, given the 16+ gate. But **state minor and social-media laws** (e.g. Texas SCOPE Act, Utah, Florida) can apply to social features (Crews) for under-18s: parental tools, age assurance, limits. Counsel must decide between two options:<ul><li>(a) US 16–17 stays allowed, with R-MIN protections plus whatever those states require;</li><li>(b) **the US launches at 18+** (simplest).</li></ul>S-013 stays **TR-only** unless counsel says otherwise. | **Decided: (b) 18+ in the US (D-081)** |
| US-4 | **Precise location** (`consentPurposeLocation`, D-076) | Pending counsel | Precise geolocation is "sensitive" data under CPRA and the other state laws, and several require **opt-in consent**. Ours is opt-in, When In Use only, and recording-only, which fits. The policy must disclose it. MHMDA also bans geofencing around health facilities; we don't do that. | High |
| US-5 | **Deletion window** (30 days) | D-043 | CCPA gives 45 days to act on a deletion request. A 30-day user-restorable window fits; state it in the policy. | Low |
| US-6 | **Health breach notification** | — | The FTC Health Breach Notification Rule covers non-HIPAA health apps: it requires a breach response plan, not UI copy. The "never sold, no ads" claims must stay true, including for any SDK (FTC Act). | Process |
| US-7 | **Data location and transfer** | KVKK transfer rules | If TR users' data is hosted in the US (or US users' data in TR), KVKK Art. 9 transfer rules apply to the TR side. This depends on F-4. | High |
| US-8 | **Crash reports** (T-6) | Device preference | Opt-in, scrubbed on the device, no identifiers. This fits; disclose it in the policy as diagnostics. | Low |

## B. UI copy and product

| # | Item | Proposal | Status |
|---|---|---|---|
| B-1 | `exportBody` includes recorded routes (GPX) | Covers "right to know" exports too | ✅ Done |
| B-2 | **Region picker** (S-010) | It has Türkiye / Europe / The Americas / Arab countries, and "The Americas" is too broad. Add **"United States"** / **"Amerika Birleşik Devletleri"** as an available region, with the others "not available yet". The region list must match counsel (D-025). If counsel needs it for US-2, add a **state** question for US users. | Proposed (counsel and governance) |
| B-3 | **Default units for US users** | At S-015, preselect **Imperial (mi, lb)** when region = United States. The user can still change it. | Proposed (E2) |
| B-4 | **US English** in the app EN copy | judgment, Favorites, color, kilometers; calories shown as "cal" | ✅ Done in the design ARBs |
| B-5 | **Imperial GPS** | `recPaceValueMi`, `recSpeedValueMph`, `recSplitAnnounceMi`; splits per mile | ✅ Keys added; E2 to wire |
| B-6 | **Privacy contact** row in Settings → About | Opens the policy's contact and rights section (US-1) | Proposed, text waits on US-1 |

## C. Store (US)

- **App Privacy "nutrition label"** (F-7):
  - **Health & Fitness** and **Precise Location**: linked to the user, used for app functionality, not tracking.
  - **Diagnostics** (crash reports): opt-in, not linked to the user.
  - **Contact info**: the name from Sign in with Apple and Google.
- **Age rating:** the 16+ in-app gate; 18+ for US-region accounts (D-081).
- **No US-specific listing claim changes.** "Not a medical device" plus no disease claims fits FDA general wellness.
