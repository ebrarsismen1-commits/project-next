# Arabic copywriter list

Status: **waiting for a native copywriter.** This is external, paid work, escalated to the Founder (A11Y_RTL_SWEEP A-4). ar stays gated behind ENABLE_AR, and `app/lib/l10n/app_ar.arb` is a test-only placeholder.

This file collects the keys and rules the copywriter must handle specially, beyond translating every EN key.

## 1. RTL-sensitive keys (numbers and mixed runs)

| Key / string | EN | Why it's sensitive | Instruction for the copywriter |
|---|---|---|---|
| `homeHeroProgress` | "{done} of {par}" | **There's no ar string.** The EN fallback reorders inside the RTL paragraph: "0 of 55,500 steps" shows as "55,500 steps of 0" (Pist review round 1, P2-5). | Write a natural Arabic "X of Y" with `{done}` first in reading order (rightmost). Both values arrive pre-formatted with their unit, and the app wraps each in FSI…PDI. Never add particles or suffixes to the placeholders. |
| "N days left" strings (Home, Arena) | "{n} days left" | The EN fallback shows as "days left 6" | Use an ICU plural (Arabic: zero/one/two/few/many/other). |
| Questions such as "How is this scored?" | — | The EN fallback shows the "?" on the wrong side | Use the Arabic question mark "؟". |
| Every string with `{value}` plus a unit | — | Numbers and units must stay together | Keep the unit inside the placeholder (the app formats it). |

## 2. Rules

- **Week:** the par week is the server's **ISO week, Monday to Sunday**, in ar as well (governance, 2026-11-28). Day labels read Mon→Sun right-to-left. Never write that the week starts on Saturday.
- **Numerals:** Western digits (0–9), as the Pist number type uses. Every number is isolated (DD-032).
- **Percent:** "37%" with the sign after the number, as in the current ar captures. Review it with the copywriter.
- **Names:** brand-neutral terms only (D-032). "Apple Health" stays in Latin script (Apple's guidelines).
- **Health copy:** the purpose strings and consent text must match the counsel-approved meaning (D-053/D-054).

## 3. Interim: RTL-safe fallbacks (test-only placeholder ARB)

Until the copywriter delivers, a missing ar key must not show English that reorders in RTL:

1. **`homeHeroProgress`** in `app_ar.arb` (placeholder): `"⁨{done}⁩ / ⁨{par}⁩"`. It contains no English word, the slash is language-neutral, and each value is an isolate. In RTL it reads `{done}` on the right, then `/`, then `{par}`, which is the correct Arabic reading order.
2. **Any other missing key** that falls back to EN: wrap the whole EN string in LRI…PDI (`⁦…⁩`). The English sentence then keeps its own left-to-right order inside the RTL layout ("0 of 55,500 steps", "6 days left", "How is this scored?"), aligned to the start (right) edge.

These fallbacks are for test captures only. ar doesn't ship until the copy is native (A-4).
