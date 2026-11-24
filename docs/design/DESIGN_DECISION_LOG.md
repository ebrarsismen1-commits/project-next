# PROJECT NEXT — Design Decision Log

- **Maintainer:** Brand & Product Design workstream
- IDs use the `DD-` prefix so they don't collide with shared `D-` entries in [../product/DECISION_LOG.md](../product/DECISION_LOG.md). All entries are `Proposed` unless they restate a Founder-approved `D-` decision. Only the Founder sets `Approved`.

| ID | Date | Phase | Decision | Status | Rationale |
|---|---|---|---|---|---|
| DD-001 | 2026-11-24 | B1 | Full independence from the legacy BI app: no reuse of name, logo, pastel identity, gamification or UI. | Restates D-012 (Approved) | Definition pending OQ-004; until then nothing from the legacy product is used. |
| DD-002 | 2026-11-24 | B1 | ✅ Resolved by **D-031** (Approved, delegated). Recommend positioning **A — The Fair Race** (baseline-relative "par" scoring as the brand promise). B (Crew Engine) and C (Whole-Athlete System) kept as supporting pillars. | **Proposed** — awaiting Founder | Cross-sport scoring already exists (Montera, FitHalo, GoJoe, GymRats). Fairness vs. own starting point is the unclaimed space. Depends on OQ-002. See BRAND_STRATEGY §4. |
| DD-003 | 2026-11-24 | B1 | Recommend **OnPar** as primary name, **Evenfield** as alternative. | **Proposed** — superseded by DD-011 proposal (R1) | Tied at 78/100; OnPar wins on the declared tie-break. Both have material conflicts (Mayo Clinic "OnPar"; "Even Field®"). See NAMING_MATRIX §3–5. |
| DD-004 | 2026-11-24 | B1 | No real-money stakes or betting vocabulary in brand or product. | **Proposed** | App Review 5.3; consistent with RK-009. |
| DD-005 | 2026-11-24 | B1 | FUEL is framed as "fuel for the race", not a best-in-class nutrition tracker claim. Module scope unchanged. | **Proposed** | Avoids a head-on claim against MyFitnessPal/YAZIO; keeps all five modules (D-006). Nutrition never ranks users (D-011/R-005); Fuel↔Arena link pending OQ-001. |
| DD-006 | 2026-11-24 | B1 | Social visibility defaults to crew/friends-only, not public. | **Proposed** — detail in B3 | Extends D-008 (nutrition private by default) to activity/social visibility. |
| DD-007 | 2026-11-24 | B1 | Visual identity (B2) not started. | **Unblocked** for name-independent work by D-032 (2026-11-24) | Working protocol: stop after each phase. |
| DD-008 | 2026-11-24 | B1 | Desk linguistic screen of the 5 shortlisted names (AR, JA, ZH, KO, RU, HI + TR/ES/PT/DE/FR recheck). No 🔴 found; ranking unchanged. Native-speaker validation still required. | **Proposed** | [brand/LINGUISTIC_SCREEN.md](brand/LINGUISTIC_SCREEN.md). Key flag: OnPar read as "On Bar" by Arabic speakers. |
| DD-009 | 2026-11-24 | B1 | Competitor hands-on audit plan (9 apps, 9 timed tasks, accessibility/privacy/dark-pattern rubric). Free tiers only; no purchases. | **Proposed** — execution needs approval for research accounts | [research/COMPETITOR_AUDIT_PLAN.md](research/COMPETITOR_AUDIT_PLAN.md) |
| DD-010 | 2026-11-24 | B1 | "How par works" explainer copy draft; activity-only, no food/body references; calculation values left as placeholders owned by C1. | **Proposed** — depends on OQ-008, OQ-002, RK-011 | [brand/PAR_EXPLAINER_COPY.md](brand/PAR_EXPLAINER_COPY.md) |
| DD-011 | 2026-11-24 | B1 | ✅ Adopted as **D-032** (working name, provisional). **Revised name recommendation (R1):** primary **Evenfield**, alternative **OnPar**; keep "par" as the in-product scoring term (localized natively in Arabic). Shortlist R1: Evenfield 76, OnPar 74, Heats 69, Crossline 67, Mixt 64. | **Proposed** — for OQ-009 | D-025 makes Arab markets real: Arabic /p/, /v/ gap (all 20 names, one rule) and "On Bar" / "cross" readings. [brand/NAMING_MATRIX.md](brand/NAMING_MATRIX.md) §7. |
| DD-012 | 2026-11-24 | B1 | Fuel and XP copy rules: nutrition XP/badges personal only, capped, no streak-loss messages, no nags, neutral numbers, Fuel notifications off by default except one opt-in reminder. | **Proposed** | Implements D-017, D-011/R-005, D-008 in voice. [brand/BRAND_STRATEGY.md](brand/BRAND_STRATEGY.md) §8.1. |
| DD-013 | 2026-11-24 | B1 | 16+ tone rules: no alcohol/gambling/sexual/drug references, no body-shaming, good-natured rivalry, no spending pressure. | **Proposed** | D-027. BRAND_STRATEGY §8.2. |
| DD-014 | 2026-11-24 | B1→B2/B4 | **Arabic RTL and multi-language requirements** for B2 identity and the B4 design system (see below). | **Proposed** | D-025. |

### DD-014 — RTL and multi-language requirements (Proposed)

For B2 (visual identity):
1. **Bilingual wordmark:** Latin wordmark plus a natively designed Arabic wordmark/lockup (not a mechanical transliteration), tested at app-icon and splash sizes.
2. **Type families with full Latin + Arabic coverage** (and Turkish diacritics ç ğ ı İ ö ş ü), with matched weights and x-height/vertical metrics. Arabic text needs more line height. Licensing must allow app embedding (licence cost = spend → Founder approval).
3. **Logo and symbol must not depend on reading direction.** No left-to-right "progress" metaphor baked into the mark.
4. **Iconography:** mark which icons mirror in RTL (back, forward, progress, send, lists) and which never mirror (clock, media play, logos, checkmarks, charts with time axes per convention).
5. **Photography and social templates** must work mirrored, with layouts for Arabic captions.
6. **Colour symbolism check** across TR / EU / Americas / Arab markets (e.g. green and red meanings) before palettes are final.

For B4 (Flutter design system):
1. Use directional values everywhere (`EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`, never `left`/`right`); support `TextDirection.rtl` and test every component in RTL.
2. Localization via `flutter_localizations` + ARB files; no hard-coded strings; ICU plurals (Arabic has 6 plural forms).
3. Numerals: support Western (0–9) and Eastern Arabic (٠–٩) by locale and user preference; locale-aware dates, units (km/mi, kg/lb) and percentage formats (TR "%112").
4. Text expansion budget: layouts tolerate ~30–40% longer strings (DE, ES) and taller Arabic glyphs; combine with Dynamic Type testing.
5. Charts and leaderboards: time axes and ranking order follow RTL conventions; decide per chart and document it.
6. Bidirectional text: user names and crew names in mixed scripts must render correctly (Unicode bidi isolation).
7. QA matrix: every screen in EN (LTR), TR (LTR, long words), AR (RTL), at default and largest accessibility text size.
| DD-015 | 2026-11-24 | B1 | PAR_EXPLAINER_COPY rev. 2: primary copy follows the 100 % cap and daily caps (CHALLENGE_RULES §7, P2); 120 % wording kept only as a labelled OD-15 variant; C's Proposed par values inserted as `[C2]`/`[C3]` placeholders; win/hope/hook lines in BRAND_STRATEGY changed to match. | **Proposed** | Governance ruling under D-015: rules win over copy. |
| DD-016 | 2026-11-24 | B1 | 16+ tone extended: Fuel for 16–17-year-olds has no calorie targets or deficit framing, and no nutrition XP/badges. | **Proposed** — legal review via RK-022 | C recommendation R-MIN-4; BRAND_STRATEGY §8.2. |
| DD-017 | 2026-11-24 | B1 | PAR_EXPLAINER_COPY: Selin (80 %) added to the worked example; join-screen copy shows the daily limit next to the planned-days choice; sessions always whole numbers (CD-026). | **Proposed** | C values from PAR_BASELINE_PROPOSAL §5–5.1 (`[C2]`). |
| DD-018 | 2026-11-24 | B2 | ✅ Resolved by **D-036** (LEVEL + KIT for Crews). Three name-independent visual directions: LANES, **LEVEL (recommended)**, KIT. Palettes are WCAG-checked in light and dark; free OFL fonts only; no logo, wordmark or app icon (D-032). | **Proposed** — selection by governance (D-030) | [VISUAL_IDENTITY.md](VISUAL_IDENTITY.md), board [b2/visual-directions.html](b2/visual-directions.html), verified to render (all 6 font families loaded; Arabic RTL; Turkish İ/ı). |
| DD-019 | 2026-11-24 | B2 | ✅ Adopted as **D-037**. D-033 rename: **Par Challenge** (fallback: Personal Goal Challenge). Modes: Par Challenge · Consistency Challenge · Crew Goal. "race" removed from product UI copy; public taglines should avoid "race". | **Proposed** | [brand/MODE_NAMING.md](brand/MODE_NAMING.md); PAR_EXPLAINER_COPY rev. 3. |
| DD-020 | 2026-11-24 | B2 | Fuel colour rule: categorical macro colours only, no "over/remaining" colour; red reserved for system errors; "behind par" is neutral, not red. | **Proposed** | D-017; VISUAL_IDENTITY §4.1. |
| DD-021 | 2026-11-25 | B2→B4 | LEVEL token set in DTCG JSON: primitives → semantic light/dark roles, Latin/Arabic/numeric type scale, space, radius, border, elevation, motion (critically damped par-fill spring), size, layout. Every semantic colour pair is contrast-checked. | **Proposed** | [tokens/level.tokens.json](tokens/level.tokens.json), [DESIGN_TOKENS.md](DESIGN_TOKENS.md). Fixes found while checking: light ink.tertiary, crew "amber" → "clay" (collided with the par line). |
| DD-022 | 2026-11-25 | B2 | Component sketches: par line/challenge header, leaderboard row (on par, starter, on hold, unranked), Fuel entry (private, categorical macros), Crew card (KIT identity only), each in light, dark and RTL. | **Proposed** | [b2/components.html](b2/components.html), checked in a browser: Plex Sans, Mono and Sans Arabic load; no horizontal overflow at 1280 px. |
| DD-023 | 2026-11-25 | B2 | Dark-mode fat macro shares the par amber; accepted because macros and the par line never share a component. | **Rejected** by governance (2026-11-25): it ties nutrition to competition visually (D-017). Superseded by DD-024 | DESIGN_TOKENS §2.1 rule 5. |
| DD-024 | 2026-11-25 | B2 | Macro palette independent of competition colours: protein blue `#3A6EA5`/`#7FB2E8`, carbs teal `#1F7F86`/`#5CC9CF`, fat plum `#7A4E9E`/`#C9A3EA`. Par amber is exclusive to the par line. B went one step further than asked: protein no longer reuses brand green, which is also `state.onPar`. | **Proposed** | Governance instruction; D-017. Contrast ≥ 4.73 light / ≥ 7.56 dark on surface. |
