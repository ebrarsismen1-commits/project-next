# E3 Concierge Test — Challenge-Side Scoring Input

| Field | Value |
|---|---|
| Document | `docs/challenge/E3_SCORING_INPUT.md` |
| Status | **Proposed** (joint G+C design under D-018; Growth owns E3) |
| Date | 2026-11-24 |
| Replaces | The provisional "minutes × intensity" formula in `docs/growth/E3_CONCIERGE_TEST.md` §4 (closes RK-019 once Growth adopts it) |
| Rules | `CHALLENGE_RULES.md` (`rules-1.1.0-draft`), `PAR_BASELINE_PROPOSAL.md` |

## 1. Why the provisional formula is replaced

`minutes × RPE multiplier` ranks **effort volume across sports**. The product rules (P1, P2) rank **goal achievement against one's own baseline**. A fairness result measured on the old formula would not tell us anything about the product (RK-019). RPE is also self-inflated (a risk E3 already lists).

## 2. Recommended E3 design

| Item | Recommendation |
|---|---|
| Mode | **Par Challenge** on a weekly **par** (the riskiest hypothesis, H1). Optionally show the Crew a parallel Crew Goal number (§9 rules) as a secondary view, without changing anything else. |
| Duration | 14 days (unchanged) = 2 race weeks. |
| Variants (OD-15) | **A: cap 100 %** (current rules), co-winners. **B: bounded cap 110 %** (D-041; 120 % dropped). Assign whole groups, not people, to a variant (half the groups each). |
| Participants | **Keep E3 at 18+**, even though the product is 16+ (D-027). A research test with minors would need guardian consent and an ethics review that isn't in place (RK-017, RK-022). |
| Nutrition | Nothing nutrition-related is collected or scored (D-017). Unchanged. |

With 4–6 groups, A/B gives 2–3 groups per variant. That is enough for **qualitative signals and disputes**, not for statistical conclusions. The results must be reported that way.

## 3. Setting each member's par (no app)

At kickoff, each member chooses **one unit** from `PAR_BASELINE_PROPOSAL.md` §2 (steps/week, km/week, sessions/week or active minutes/week).

1. **History available** (screenshot from Health/Strava/watch showing the last 4 weeks): par = median of the 4 weekly totals (mean of the middle two), rounded per §3 of the proposal. The 90-day floor is optional in E3; apply it if a 3-month screenshot is offered.
2. **No history:** starter par from the kickoff answer to "usual sessions per week" mapped to the §3.1 table ("Getting started / Sometimes / Regularly").
3. The scorer posts **every member's unit and par** in the group before day 1 (transparency, CD-008). Pars are then **locked** for 14 days (R-LOCK-2).
4. Comeback: a member may say "I'm coming back from a break" and use the last-4-weeks median without a floor. Log it.

## 4. Daily scoring procedure (scorer)

For each member and day:

1. Sum valid activities in the member's unit. A valid activity follows the E3 rules: ≥ 10 min, submitted within 24 h. Steps are a daily total.
2. **Daily cap** (R-PGR-1): `counted_day = min(day_total, 2.0 × weekly_par / planned_active_days, 0.75 × weekly_par)` (D-038 / D-042; sessions: max(1, min(ceil(2.0 × par / a), ceil(0.75 × par), par − 1)) for par ≥ 2; par 1 → 1 — CD-033). Ask "planned active days per week" (2–7, CD-027) at kickoff.
3. `progress = Σ counted_day / (weekly_par × 2)`, capped at **1.0 (variant A)** or **1.1 (variant B)**.
4. Rank by progress, with ties shared (1, 1, 3). Members at the cap share the spot.
5. Pauses: a member may say "pause today" before logging anything that day. Paused days reduce the target pro-rata (R-PAUSE-3), up to 4 days in 14.

Scoring sheet columns to add or replace in Growth's §5: `unit`, `weekly_par`, `par_source` (history / starter / comeback), `planned_active_days`, `day_total`, `daily_cap`, `counted_day`, `paused` (Y/N), `progress`, `variant` (A/B). Drop `intensity` and `activity_points`.

## 5. Rule text for the kickoff message (TR draft, from §7.7)

Growth owns the final copy. This is a faithful Turkish translation of the user-facing rules:

> **Nasıl işliyor:** Herkes kendi birimini seçer (adım, km, antrenman sayısı ya da dakika). Son 4 haftana göre bir haftalık **par** belirliyoruz. Bu senin kendi standardın. Par 14 gün boyunca değişmez.
> **Sıralama:** Kendi parının yüzde kaçını tamamladığına bakıyoruz. %100'e ulaşan herkes zirveyi paylaşır *(B grubu: en fazla %110 sayılır)*.
> **Günlük sınır:** Bir günde sayılan miktarın bir üst sınırı var, yani aktiviteyi haftaya yaymak tek dev günden daha iyi.
> **Mola:** Kendini iyi hissetmiyorsan o gün bir şey kaydetmeden "mola" yaz; hedefin buna göre küçülür.
> Beslenme, kilo vb. hiçbir şey paylaşmıyoruz. İstediğin an çıkabilirsin. Kendi temponda kal.

## 6. Mapping to E3 hypotheses and C hypotheses

| E3 (Growth) | C hypothesis (`COMPETITIVE_ANALYSIS.md` §4) | What to look at |
|---|---|---|
| H2 fairness score ≥ 3.8 | **H1** "% of own goal" feels fair | Q1 by primary sport **and by variant**; Q2 "who had the advantage" themes |
| — (new exit question) | **H2** co-winners acceptable | Add Q6: "Sıralamada birden fazla birincinin olması sana nasıl geldi?" 1–5 (variant A groups) |
| — (new exit question) | **H3** cap acceptable | Add Q7: "Günlük sınır yüzünden bazı aktivitelerinin sayılmaması seni rahatsız etti mi?" 1–5 |
| Disputes log | **H4** visible pars deter sandbagging | Count comments on others' pars and starter-par use |
| H1 completion, H4 second cycle | **H6** no-money motivation | Unchanged |

Diagnostic: report the fraction of members at the cap per group. If it is very high in variant A, ties dominate (relevant to OD-04/OD-15).

## 7. Open questions for Growth (please answer to C directly)

1. Can kickoff collect a 4-week history screenshot, or should we assume starter pars for most people? (This changes how much H1 tells us.)
2. Is the 21:00 leaderboard post compatible with R-COPY-3? It is fine for adults; no change needed.
3. Will variant assignment be random by group? Recommended: alternate groups in recruitment order and record it.
