# E3 — Concierge Crew Challenge (no app) · joint G + C validation

**Status:** Proposed (Phase 1 deliverable 4). Materials prepared under D-015, aligned with C's scoring input per D-018. Adopting it closes RK-019 on the Growth side. **Not running.** Recruiting groups, contacting participants and using the consent text need Founder approval (D-022) and legal review (RK-017). No prize or other spend is planned.
**Parent:** [VALIDATION_PLAN.md §3 E3](VALIDATION_PLAN.md) · **Scoring source (C):** [E3_SCORING_INPUT.md](../challenge/E3_SCORING_INPUT.md) · [PAR_BASELINE_PROPOSAL.md](../challenge/PAR_BASELINE_PROPOSAL.md) · [CHALLENGE_RULES.md](../challenge/CHALLENGE_RULES.md) (`rules-1.1.0-draft`) §6, §7, §9, §10, §13 · **Hypotheses:** [COMPETITIVE_ANALYSIS.md](../challenge/COMPETITIVE_ANALYSIS.md) §4 · **Recruits from:** [E1_INTERVIEW_KIT.md](E1_INTERVIEW_KIT.md) Q22 · **Results to:** [EXPERIMENT_LOG.md](EXPERIMENT_LOG.md)

> **Rule ownership.** C owns the scoring rules. This kit applies E3_SCORING_INPUT by hand and defines no new rules. Concierge-only simplifications are listed in §4.4 and are not product rules. If C revises a rule or placeholder, E3 follows C's latest version and records the version per group.
>
> **Comparison variant only.** The earlier minutes × RPE formula contradicts C principles P1/P2 (RK-019). It survives only as the background variant **V-RPE** (§6): computed privately, never posted, and used only to ask which board participants find fairer.

---

## 1. Goal and hypotheses

Can mixed-sport friend groups run a 14-day **Par Challenge on a weekly par** (formerly "Personal Goal Race", renamed by D-037) (C's riskiest hypothesis), perceive it as fair, and want to go again, before any engineering? It also tests open decision **OD-15** (cap 100 % vs bounded 110 %; the 120 % arm was dropped by D-041 after C2 simulations showed a bias against session-count sports).

| ID | Hypothesis | Source | Metric (§2) | Pass | Fail |
|---|---|---|---|---|---|
| G-H1 | Groups complete the challenge | VALIDATION_PLAN E3 | Group completion rate | ≥ 50% | < 25% |
| G-H2 / **C-H1** | "% of my own par" feels fair across sports | E3 + COMPETITIVE_ANALYSIS H1 | Fairness score (Q1) overall, by primary sport and by variant | ≥ 3.8 / 5, no sport ≥ 1 point below others | < 3.0, or a sport group clearly disadvantaged |
| **C-H2** | Co-winners are acceptable | COMPETITIVE_ANALYSIS H2 | Q6 (all groups) | majority 4–5 | majority 1–2 / ask for tiebreak |
| **C-H3** | The daily cap is acceptable | COMPETITIVE_ANALYSIS H3 | Q7 + capped drop-off | majority not bothered (Q7 1–2 = "not bothered", see §8) and no extra drop-off | majority bothered, or capped members stop logging |
| **C-H4** | Visible pars deter sandbagging | COMPETITIVE_ANALYSIS H4 | Comments on others' pars; starter-par share; target choices | qualitative | — |
| **C-H6** / G-H4 | No-money motivation is enough to go again | COMPETITIVE_ANALYSIS H6 + E3 | Second-cycle requests | ≥ 1 group | 0 |
| G-H3 | The loop spreads | E3 | Organic invitations | ≥ 1 in ≥ 1 group | 0 everywhere |
| OD-15 | 100 % vs 110 % cap (D-041) | E3_SCORING_INPUT §2 | Q1, Q6, Q7, cap share by variant, split by unit_type (sessions vs continuous) | qualitative comparison | — |

**Sample caveat (from C):** with 4–6 groups, A/B gives 2–3 groups per variant. That is enough for **qualitative signals and disputes**, not statistical conclusions, and it is reported that way.

## 2. Metric definitions

| Metric | Numerator | Denominator | Window | Cohort |
|---|---|---|---|---|
| Group completion rate | Groups where ≥ 60% of members with a locked par have ≥ 1 counted activity in **both** week 1 (days 1–7) and week 2 (days 8–14) | Groups that started (day 1 with ≥ 2 locked pars) | Days 1–14 + 48 h grace | All groups |
| Setup completion | Members with a locked par (unit, par, planned active days) | Members who accepted the kickoff | Day −2 → day 1 | All invited members |
| History-based par share | Members with `par_source = history` | Members with a locked par | Kickoff | All |
| Member activation | Members with ≥ 1 counted activity | Members with a locked par | Days 1–3 | All |
| Week-2 retention | Members with ≥ 1 counted activity in week 2 | Members with ≥ 1 in week 1 | Days 8–14 | Activated members |
| Fairness score | Sum of Q1 (1–5) | Respondents | Exit, days 15–17 | Members with ≥ 1 counted activity |
| Co-winner acceptance (C-H2) | Q6 answers 4–5 | Q6 respondents | Exit | All groups |
| Cap acceptance (C-H3) | Q7 answers 1–2 ("not bothered") | Q7 respondents who were capped at least once | Exit | All |
| Cap share [diagnostic] | Members who reached the progress cap (100 % A / 110 % B) | Members with a locked par | Day 14 | Per group |
| Capped drop-off [diagnostic] | Members capped on a day with 0 counted activity in the next 4 days | Members capped at least once | Rolling | All |
| Organic invitations | People added by a participant without the organiser being asked | Groups | Days −2…4 | All |
| Second-cycle request | Groups asking for another round before the Founder offers one | Completed groups | Days 14–21 | Completed groups |
| V-RPE preference [comparison] | Respondents preferring the official board to V-RPE | Respondents shown both | Debrief | Opt-in respondents |

## 3. Setup

**Groups:** 4–6 existing friend groups, 3–8 people each, with **≥ 2 different primary activities** per group. Groups are recruited via interviewees (E1 Q22) who invite their own friends. We never contact friends directly.

**Mode (cycle 1):** Par Challenge on weekly par, 14 days = 2 challenge weeks (E3_SCORING_INPUT §2). No Crew Goal view in cycle 1: shown in only some groups it would be confounded with the A/B variant and with the fairness answers (C, 2026-11-24).

**Variants (OD-15):** whole groups, not individuals.
- **A:** progress capped at 100 %, co-winners.
- **B:** bounded cap at 110 % (D-041). The 120 % arm is dropped: C2 synthetic simulations (docs/challenge/SCORING_SIMULATIONS.md F3) showed it disadvantages session-count sports and roughly doubles sandbagging gain.

Assignment **alternates in recruitment order** (1st group → A, 2nd → B, …), as C recommends. The order and assignment are recorded in the Groups tab before day −2.

**Cycle 2 (only if a group asks):** offer the same Par Challenge with re-computed pars, or one of C's other modes (Consistency §8.7, Crew Goal §9.7). Record the choice as data.

**Eligibility:** **18+ only.** The product minimum is 16+ (D-027), but research with minors needs guardian consent and an ethics setup that doesn't exist (RK-017, RK-022). Participants opt in via the kickoff form with consent.

**Channel:** the group's own WhatsApp group with the Founder as moderator, or a new group the participant organiser creates. Per-member notices (setup confirmation, "counted X of Y") are sent privately, and only to members who agreed to that.

**Timeline:** day −2…0 kickoff and par setup → par posting and lock before day 1 → days 1–14 challenge → 48 h grace → days 15–17 exit survey → days 18–21 organiser debrief.

**Daily post:** 21:00 in the group's time zone. C confirmed this is fine for adults (R-COPY-3).

**No prize** (C P9 "no money"; D-022). Social stakes only.

## 4. Scoring procedure (from E3_SCORING_INPUT §3–§4)

### 4.1 Setting each member's par
1. The member chooses **one weekly unit** per PAR_BASELINE_PROPOSAL §2: steps/week (walking), km/week (running, cycling, swimming), **sessions/week** (strength, Pilates, yoga, classes), or active minutes/week (team sports, mixed).
2. **History available:** the member sends a screenshot with the last 4 weekly totals (Health / Strava / watch). Par = median of the 4 totals (mean of the middle two), rounded to unit precision (steps 100, km 0.1, minutes 1, sessions 1), then clamped to the CHALLENGE_RULES §7.2 bounds. The 90-day floor applies only if a 3-month screenshot is offered voluntarily.
   **Privacy:** the scorer records only the 4 weekly numbers, and the screenshot is deleted from the scorer's phone right after.
3. **No history:** starter par from the kickoff question "usual sessions per week", mapped to the PAR_BASELINE_PROPOSAL §3.1 levels:

   | Kickoff answer | Level |
   |---|---|
   | 0–1 per week | Getting started |
   | 2–3 per week | Sometimes active |
   | 4+ per week | Regularly active |

   Placeholder values from §3.1, e.g. steps 28,000 / 42,000 / 56,000 per week; sessions 1 / 2 / 3; active minutes 60 / 120 / 180; km walk–run 5 / 10 / 20. These are calibration placeholders, not activity recommendations.
4. **Comeback:** a member may say "aradan sonra geri dönüyorum" and use the last-4-weeks median without a floor. Log it. No reason is asked.
5. The scorer posts **every member's unit and par** in the group before day 1 (transparency, CD-008). Pars are then **locked** for 14 days (R-LOCK-2). Starter and comeback pars carry a neutral marker.
6. Each member also gives **planned active days per week** (2–7; CD-027: a value of 1 would let a whole week's par count on one day).

### 4.2 Daily scoring
For each member and day:
1. `day_total` = sum of valid activities in the member's unit. Valid = ≥ 10 min, submitted within 24 h, attributed to the day it **started** in the member's time zone (CHALLENGE_RULES §6). Steps are a daily total from one declared source.
2. **Continuous units** (steps, km, minutes): `daily_cap = min(2.0 × weekly_par / planned_active_days, 0.75 × weekly_par)` (R-PGR-1 as amended by D-038 and D-042: m = 2.0, and the daily cap never exceeds 75 % of weekly par).
   **Sessions** (whole sessions, CD-026 / CD-033): if par ≥ 2, `daily_cap = max(1, min(ceil(2.0 × par / a), ceil(0.75 × par), par − 1))`; if par = 1, `daily_cap = 1`. The `par − 1` term makes sure one day can never complete the whole week. Example: par 3, a = 4 → min(ceil(1.5) = 2, ceil(2.25) = 3, 2) = **2**. Source: docs/challenge/E3_SCORING_INPUT.md §4.
3. `counted_day = min(day_total, daily_cap)`. If capped, send the private notice (§7) to members who agreed to receive one.
4. `progress = Σ counted_day / (weekly_par × 2)`, capped at **1.0 (A)** or **1.1 (B)**.
5. Rank by progress, with ties shared ("1, 1, 3"). Members at the cap share the spot. No time-to-finish tiebreak. Members with 0 counted are shown as "henüz aktivite yok" and not ranked.
6. **Pauses:** a member may write "mola" before logging anything that day. Paused days reduce the target pro-rata (R-PAUSE-3), up to 4 days in 14. Only the count is shown, never a reason.
7. **Grace:** submissions for days inside the window are accepted for 48 h after day 14.

### 4.3 Never collected or scored
Calories (burned or eaten), macros, weight, BMI, body fat, pace, speed, heart-rate zones, elevation (CHALLENGE_RULES §4.2; D-017). Volunteered health details, including pause reasons, are not recorded.

### 4.4 Concierge simplifications (not product rules)
| # | Simplification | Why | Validity risk |
|---|---|---|---|
| S1 | Evidence = screenshot **or** short self-report | No integration; trust-based (P8) | Self-report inflation. Evidence type is logged so the two can be compared |
| S2 | Par from a user-sent screenshot, not a device sync | No app | Many members may be on starter par, which weakens C-H1. Report the history-based par share |
| S3 | Board posted once a day | Manual scoring | Less immediate feedback than the app |
| S4 | Daily steps need a screenshot of the declared source | No sync | Friction (Q5) |

## 5. Scoring sheet (Google Sheets)

**Groups tab:** `group_id, recruitment_order, variant (A/B), rules_version, kickoff_date, day1_date, ptz`

**Members tab:** `group_id, member_id (pseudonymous), primary_activity, unit, unit_type (sessions / continuous), weekly_par, par_source (history / starter / comeback), usual_sessions_per_week (stated number at kickoff), starter_level, planned_active_days, consent_private_notices (Y/N), v_rpe_opt_in (Y/N)`

**Daily tab:** `group_id, member_id, date, challenge_day, day_total, daily_cap (D-038 formula, §4.2), counted_day, paused (Y/N), evidence (screenshot / self-report), cap_notice_sent (Y/N), progress, rank, dispute_flag, notes`

**Disputes tab:** verbatim comment, about whom (member_id), type (par / counting / other).

**V-RPE tab (hidden; never shared in the group):** see §6.

Columns dropped from the earlier draft: `intensity` and `activity_points`, which now live only in the V-RPE tab. Names stay in WhatsApp. The sheet uses pseudonymous IDs and is deleted after 6 months.

## 6. Comparison variant V-RPE (labelled, background only)

> ⚠ **V-RPE is NOT a product rule and contradicts CHALLENGE_RULES P1/P2.** It rewards volume × intensity. It exists only to learn whether participants prefer C's par board to a volume-style board (RK-019).

- Computed only for members who opt in to report intensity (kolay / orta / zor) with each session.
- Formula: `points = min(duration, 90) × {1.0, 1.5, 2.0}`, daily cap 150, +20 per active day.
- Never posted during the challenge. In the debrief, the organiser and opt-in respondents see their group's final par board next to the V-RPE board for the same data, and answer Q9.
- Reported separately. Never used to calibrate C's parameters without C's agreement.

## 7. Message templates (TR) — sent only after approval, inside opted-in groups

**Kickoff (day −2).** Rule text taken from E3_SCORING_INPUT §5 (C's faithful translation of §7.7). Growth owns the final copy.
> Herkese merhaba! 👋 Önümüzdeki 2 hafta küçük bir deney yapıyoruz: farklı sporlar yapan arkadaşlar aynı challenge'da adil şekilde karşılaşabilir mi?
> **Nasıl işliyor:** Herkes kendi birimini seçer (adım, km, antrenman sayısı ya da dakika). Son 4 haftana göre bir haftalık **par** belirliyoruz. Bu senin kendi standardın. Par 14 gün boyunca değişmez.
> **Sıralama:** Kendi parının yüzde kaçını tamamladığına bakıyoruz. %100'e ulaşan herkes zirveyi paylaşır. *[Only in B groups: "Bu grupta en fazla %110 sayılır."]*
> **Günlük sınır:** Bir günde sayılan miktarın bir üst sınırı var, yani aktiviteyi haftaya yaymak tek dev günden daha iyi.
> **Mola:** Kendini iyi hissetmiyorsan o gün bir şey kaydetmeden "mola" yaz; hedefin buna göre küçülür.
> Beslenme, kilo vb. hiçbir şey paylaşmıyoruz. İstediğin an çıkabilirsin. Kendi temponda kal.
> Başlamak için 2 dakikalık form: [link]

**Kickoff form:** nickname · 18+ confirmation · primary activity · unit (pre-suggested from activity) · "Son 4 haftanın haftalık toplamlarını gösteren bir ekran görüntüsü gönderebilir misin? (isteğe bağlı)" · usual sessions per week (exact number, 0–14; mapped to a starter level only if no history) · comeback (Y/N, no reason) · planned active days per week (2–7, CD-027) · evidence method · private-notice consent · V-RPE intensity opt-in · consent tick (E1 §3 text, after legal review).

**Par post (day 0)**
> 🎯 Parlar kilitlendi (14 gün değişmez):
> Ayşe: 42.000 adım/hafta · Mert: 150 dk/hafta · Can: 3 antrenman/hafta *(başlangıç parı)* · Zeynep: 12 km/hafta
> Yarın başlıyoruz!

**Daily board (21:00)**
> 📊 Gün 5
> 1. Ayşe — %48
> 1. Mert — %48
> 3. Can — %41
> – Zeynep — henüz aktivite yok
> Kurallar ya da puan hakkında soru/itiraz varsa yaz, kayda alıyorum.

**Private cap notice (only when it occurs)**
> Bugün 92 dakika kaydettin, 75'i sayıldı. Günlük sınır parına ve planına göre belirleniyor; aktiviteyi haftaya yaymak daha çok sayılır. Fazlası da sana iyi geldi 👍

**Day 7:** `Yarıyı geçtik! Kurallar sana adil geldi mi? Tek kelime yeter: evet / kısmen / hayır.`
**Day 14:** `Bitti! 🎉 [Sonuç]. Herkese teşekkürler. 3 dakikalık değerlendirme: [link]`

**No message offers round 2.** If a group asks, log it (C-H6 / G-H4) and reply that the Founder will get back to them.

## 8. Exit survey (TR, ~3 minutes)

Questions 1–5 come from the earlier draft. Q6 and Q7 are C's new items (E3_SCORING_INPUT §6).

1. "Bu challenge'ın kuralları, farklı spor yapan kişilere karşı adildi." 1 (Hiç katılmıyorum) – 5 (Tamamen katılıyorum) → **C-H1 / G-H2**
2. "Sence bu challenge'da en çok kim avantajlıydı? Neden?" (open) → C-H1 themes; code "didn't earn it" and par complaints (C-H4)
3. "Sıralama seni bu iki haftada normalden daha fazla hareket etmeye itti mi?" Daha az / Aynı / Biraz daha fazla / Çok daha fazla
4. "Kendi parın sana nasıl geldi?" Çok kolay / Biraz kolay / Tam yerinde / Biraz zor / Çok zor → par calibration (history vs starter)
5. "Aktivite paylaşmak ne kadar zahmetliydi?" 1 (Çok zahmetli) – 5 (Hiç zahmetli değil)
6. *(All groups)* "Sıralamada birden fazla birincinin olması sana nasıl geldi?" 1 (Hiç hoşuma gitmedi) – 5 (Çok iyiydi) → **C-H2**
7. *(Members capped at least once)* "Günlük sınır yüzünden bazı aktivitelerinin sayılmaması seni rahatsız etti mi?" 1 (Hiç rahatsız etmedi) – 5 (Çok rahatsız etti) → **C-H3**. Acceptance = answers 1–2.
8. "Neyi değiştirirdin?" (open)
9. *(V-RPE opt-in)* "Bu iki sıralamadan hangisi grubunuz için daha adil?" A (par) / B (V-RPE) / Fark etmez + why

**Analysis:**
- Q1 overall, **by primary sport, by variant and by par source** (history vs starter).
- Starter-par check (C): for starter-par members, compare `usual_sessions_per_week` with the starter par. Members at the top of a band get an easier par, so test whether "stated > starter par" goes with higher progress or more fairness complaints. This is early evidence for the starter-par sandbagging limit (PAR_BASELINE_PROPOSAL §3.1).
- Q6/Q7 against the C-H2/C-H3 thresholds, plus cap share per group. Context, not a threshold: C2 synthetic modelling expects co-winners in ~78 % of groups at the 100 % cap, so many ties in variant A are expected. That feeds OD-04/OD-15.
- **Unit-type split (D-041):** report Q1, progress and cap share separately for `unit_type = sessions` vs `continuous`, in both variants. This checks the session-sport disadvantage C2 found for above-par caps. With so few groups it is a qualitative check only.
- All results are reported as qualitative signals (sample caveat, §1).

## 9. Organiser debrief (15 min, days 18–21)
1. Grupta bu iki hafta nasıl geçti? Seni şaşırtan ne oldu?
2. Parlar hakkında grupta konuşuldu mu? Birinin parı çok kolay ya da çok zor bulundu mu? *(C-H4)*
3. Günlük sınır ya da ortak birincilik konuşuldu mu? Ne dendi?
4. Grubu toparlamak için ne kadar uğraştın?
5. *(V-RPE opt-in)* Show both boards: Hangisi grubunuz için daha anlamlı? Neden?
6. *(If they asked for round 2)* Neden tekrar yapmak istediniz? Aynı challenge mı, başka bir mod mu?

## 10. Safety, privacy and ethics
- 18+ only (kickoff form).
- "Kendi temponda kal" in every kickoff. No penalties, no streak-loss or guilt copy (§13), and "mola" is always available.
- No nutrition, weight, body or health data. History screenshots are reduced to 4 weekly numbers and then deleted.
- Pseudonymous sheet, deleted after 6 months. The Founder leaves each WhatsApp group on day 17 unless the group asks otherwise.
- Disputes are logged verbatim. They are data, not noise.

## 11. Hand-back to C (via governance)
Results for C-H1..H4 and H6 by variant. History vs starter par share and Q4 calibration answers. Cap share and cap-notice frequency per unit (input for the `2.0×` multiplier, the 75 % condition (D-042) and OD-15). The dispute log. V-RPE preference. **G makes no rule changes.**

## 12. Open items
| # | Item | Owner |
|---|---|---|
| 1 | Approval to recruit groups and contact participants (D-022) | Founder |
| 2 | Legal review of consent text, shared with E1 (RK-017) | Founder / legal |
| 3 | C to confirm the kickoff copy and starter-level mapping (§4.1 step 3) | C via governance |
| 4 | Whether H1–H4 also need non-Turkish groups (D-025). Not planned in cycle 1 | Founder / governance |
