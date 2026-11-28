# Accessibility, RTL and store-review copy sweep (Phase 5, deliverable 5)

- **Status:** `Proposed` · D-070 · 2026-11-27
- **Inputs:**
  - Captures in `docs/engineering/screenshots/v1_2/` and `phase4/`.
  - `app/ios/Runner/Info.plist`.
  - The ARB files in `docs/design/phase3/l10n`.

## 1. Capture coverage

**Complete (dark, light, ar, AX5):** S-100, S-200, S-220, S-225, S-251, S-252, S-300, S-400, S-500.
**Partial:** S-221 (no ar), S-250 (ar and AX5 only).

**Missing AX5 and ar (P1, capture before submission):**

| Group | Screens | Why it matters |
|---|---|---|
| Onboarding | S-001, S-002, S-010, **S-011** age gate, **S-014** consents, S-015–S-018 | Review opens here; the age gate and consents must work at AX5 and in RTL |
| Permission | **S-331** Health primer | Store reviewers check pre-permission screens |
| Deletion | **S-531, S-533, S-534, S-536**, S-004 restore | Account deletion is a review item (AC-004) |
| Track / Fuel | S-310 log, S-410 search, S-412 portion | Core input flows at large text |
| Arena | S-210, S-226 Crew Goal, S-230, S-242–S-245 join | Long TR/AR strings in steps |

## 2. P0 / P1 findings

| # | Pri | Finding | Fix |
|---|---|---|---|
| A-1 | **P1** | `NSHealthShareUsageDescription` exists only in English, and there's no `tr.lproj/InfoPlist.strings` or `ar.lproj/InfoPlist.strings`, so Turkish users see an English HealthKit prompt | Add localized `InfoPlist.strings` for tr (and ar, as a placeholder until the copywriter) |
| A-2 | **P1** | The purpose string says Health data counts "in Track", but it also counts in challenges you join (Phase 4). Purpose strings must state every use | EN: "Reads your steps, workouts and distance so they count in your history and in the challenges you join. Read-only: nothing is written to Health. Never used for ads or sold." TR: "Adımlarını, antrenmanlarını ve mesafeni okur; böylece geçmişinde ve katıldığın mücadelelerde sayılırlar. Yalnızca okur, Sağlık'a hiçbir şey yazmaz. Reklam için kullanılmaz, satılmaz." The text must match the approved privacy text (D-054) |
| A-3 | P1 | The legal-text slots (`legalTextPending`) still show placeholders in S-014, the Fuel consent sheet and S-336 | Founder/counsel: the approved texts are needed before submission; release builds must not show the placeholder |
| A-4 | P1 | Arabic ARB is 0 of 561 keys; ar captures show English fallback | Ship v1 without ar as a selectable locale, or get the native copywriter (Founder). Don't submit with English-in-RTL (Keys and rules for the copywriter: [AR_COPYWRITER_LIST.md](AR_COPYWRITER_LIST.md).) |
| A-5 | note | Camera: no scanner package is in the build, so no `NSCameraUsageDescription` is needed. When the barcode scanner (S-411) lands, add the key and the S-413 primer | — |

No P0 was found in the reviewed captures. The Phase 3 and Phase 4 reviews closed all accessibility P0s.

## 3. In-app copy a reviewer will read (tr/en checked)

| Area | Keys | Verdict |
|---|---|---|
| Health primer | `healthPrimer*`, `primerChangeLater` | ✅ Matches what's read (steps, workouts, distance); the never-list is accurate. "Not now" has equal weight |
| Fuel consent | `fuelConsent*` | ✅ Neutral; the legal body comes from the approved text |
| Deletion | `deleteWhat*`, `deleteConfirm*`, `deleteDone`, `restore*` | ✅ 30-day window with the date, sessions closed (D-066), no guilt copy |
| Minors | `lockedNotAvailable`, `joinCrewSeesListMinor`, `markerLateJoinNoDay` | ✅ Never mentions age; matches D-069 |
| Age gate | `ageGate*`, `under16*` | ✅ No default; neutral refusal; nothing stored |

## Engineering sweep results (2026-11-27)
A-1, A-2, A-3 and A-4 are done by E2; 54 AX5 + 35 ar captures; overflow fixes accepted. Brand answers: new keys `joinErrorFull`, `joinErrorConsentRequired`, `joinErrorConsentAction`; TR `rulesCrew3` reworded (AX5 width); `exportBody` now includes challenges and crews. The rules version shows "1.1.0" (no internal id). At AX5 the notice title must stay at least as large as its body. The chip check must not overlap the icon. ar bidi artifacts are accepted while ar is gated off.
