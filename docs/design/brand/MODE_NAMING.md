# Challenge Mode Naming (D-033 rename proposal)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · final wording is B's call under D-033; approval via governance (D-030)
- **Date:** 2026-11-24
- **Inputs:** D-033 (OD-14: "Race" implies speed, which is not rewarded), D-031, D-032 ("par" stays the in-app term), D-034 (100 % cap), CHALLENGE_RULES §7–9

## 1. Requirements for the name

1. No speed or finishing-order implication (P5, "do not mislead").
2. Explains itself next to the other two modes: **Consistency Challenge** and **Crew Goal**.
3. Uses the approved in-app vocabulary ("par") where that makes it clearer.
4. Short enough for a card title in EN, TR and AR at large Dynamic Type sizes.
5. Works under both name candidates (Evenfield / OnPar) and under both E3 arms (100 % or 110 % cap, D-041).

## 2. Options

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| **Par Challenge** | Short (13 chars); uses the approved term; tells you the scoring at a glance; pairs well with "Consistency Challenge"; no speed implication | Requires users to learn "par" (mitigated by the onboarding card and "How par works") | **Recommended** |
| Personal Goal Challenge (C1's suggestion) | Self-explanatory without learning anything | Long (23 chars), generic, and "goal" suggests a typed-in target, which D-035 rejected (par is system-derived) | Fallback |
| My Par | Very short, personal | Doesn't say it's a competition; odd as a challenge type ("Create a My Par") | No |
| Par Match | Short, sporty | "Match" implies head-to-head and winning order | No |
| Own Standard Challenge | Literal | Long, clumsy | No |

## 3. Recommendation

**Mode names:** **Par Challenge** · **Consistency Challenge** · **Crew Goal**.

- Descriptor (one line under the title): *"Everyone aims for 100 % of their own par."*
- Turkish: **Par Challenge** stays in English only if the TR test (BRAND_STRATEGY §8, "par" vs "kendi çıtan") keeps "par". Otherwise **"Çıta Mücadelesi"** / **"Kendi Çıtan"** are TR candidates; test both in E3 interviews.
- Arabic: a native name built on "معيار" (standard), e.g. "تحدي المعيار", written and checked by a native copywriter. Not a transliteration of "par".
- Engineering identifiers: the mode enum can stay `PERSONAL_GOAL` (internal; no user-facing impact). I'm noting this for C/E, but it is their call.

### Brand-level "race" (separate from the mode name)
D-031 is named "The Fair Race", and some tagline candidates use "race". Recommendation:
- **Product UI:** no "race". Done in PAR_EXPLAINER_COPY rev. 3.
- **Internal positioning name** "The Fair Race": keep. It is internal shorthand.
- **Public taglines:** prefer the versions without "race" (e.g. *"Your sport. Your par. Same line."*), so that marketing doesn't promise speed that the product doesn't reward. The final tagline waits for name clearance (D-032).
