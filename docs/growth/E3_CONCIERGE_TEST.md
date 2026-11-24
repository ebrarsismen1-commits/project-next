# E3 — Concierge Crew Challenge (no app)

**Status:** Proposed. Materials prepared under D-015. **Not running.** Recruiting groups, any prize spend and contacting participants need Founder approval (OQ-007).
**Parent:** [VALIDATION_PLAN.md §3 E3](VALIDATION_PLAN.md) · **Recruits from:** [E1_INTERVIEW_KIT.md](E1_INTERVIEW_KIT.md) Q22 · **Results to:** [EXPERIMENT_LOG.md](EXPERIMENT_LOG.md)

> ⚠ **The scoring formula below is PROVISIONAL and for this concierge test only.** It is not a product rule. Challenge rules belong to the Challenge Engine workstream (C, `docs/challenge/`) and are a Founder decision under D-015. When C publishes its draft, E3 switches to it, or runs C's draft alongside this one as variant B.

**Constraints inherited from product docs:**
- **Activity only.** Nutrition data is never scored, ranked or shared in E3. This follows PRD R-005 (no competitive calorie restriction) and the recommendation in OQ-001.
- Participants must be 18+.
- The scoring must not reward extreme volume (daily cap below).

---

## 1. Goal and hypotheses

Can mixed-sport friend groups run a two-week challenge, perceive the scoring as fair, and want to go again, before any engineering?

| Hypothesis | Metric | Pass | Fail |
|---|---|---|---|
| H1 Groups complete the challenge | Group completion rate | ≥ 50% | < 25% |
| H2 Cross-sport scoring feels fair | Mean fairness score (Q1 of exit survey) | ≥ 3.8 / 5 | < 3.0 |
| H3 The loop spreads | Organic invitations per group | ≥ 1 in ≥ 1 group | 0 in all groups |
| H4 Groups want a second cycle | Groups asking for round 2 unprompted | ≥ 1 group | 0 |

## 2. Metric definitions

| Metric | Numerator | Denominator | Window | Cohort |
|---|---|---|---|---|
| Group completion rate | Groups where ≥ 60% of starting members logged ≥ 1 valid activity in **both** week 1 and week 2 | Groups that started (Day 1 kickoff sent) | Day 1–14 | All E3 groups |
| Member activation | Members with ≥ 1 valid activity | Starting members | Day 1–3 | All E3 members |
| Member weekly retention (W2) | Members with ≥ 1 valid activity in week 2 | Members with ≥ 1 valid activity in week 1 | Day 8–14 | Activated members |
| Fairness score | Sum of Q1 answers (1–5) | Respondents | Exit survey, Day 15–17 | Members who logged ≥ 1 activity |
| Fairness by sport | Mean Q1 per primary sport | Respondents in that sport | same | same |
| Organic invitations | Members added to the group by a participant *without* the organiser asking | Groups | Day 1–14 | All groups |
| Second-cycle request | Groups that ask for another round before the organiser offers one | Groups completed | Day 14–21 | Completed groups |
| Leaderboard dispersion [diagnostic] | Points of top member ÷ median member | — | Day 14 | Per group |

## 3. Setup

**Groups:** 4–6 existing friend groups, 3–8 people each. Each group must have **≥ 2 different primary sports** (that is the point). They are recruited from interviewees (E1 Q22) who agree and invite their own group. We never contact the friends directly.

**Channel:** The group's *own* WhatsApp group, with the Founder added as moderator. Alternatively a new group created by the participant organiser. The Founder doesn't create groups with people who haven't opted in.

**Duration:** Day 0 kickoff → Day 1–14 challenge → Day 15–17 exit survey → Day 18–21 debrief call with the organiser (15 min).

**Roles**
- *Organiser:* the participant who brought the group. Single point of contact.
- *Scorer (Founder):* logs submissions in the scoring sheet and posts the leaderboard once a day at 21:00.

**Prize (needs budget approval):** symbolic, e.g. coffee vouchers for the winning group's members, ≤ ₺500 total. Variant: no prize, to test social stakes alone.

## 4. Provisional scoring formula (concierge only)

```
Activity points = counted_minutes × intensity_multiplier

counted_minutes       = min(activity duration in minutes, 90)   # per activity
intensity_multiplier  = 1.0  Easy      (RPE 1–4: can hold a full conversation)
                        1.5  Moderate  (RPE 5–6: can talk in short sentences)
                        2.0  Hard      (RPE 7–10: can say only a few words)

Daily cap             = 150 points per person per day
Consistency bonus     = +20 points for each day with ≥ 1 valid activity (max 1 per day)
```

**Why this shape [H]:**
- Duration × perceived intensity is sport-neutral and needs no device. Heart-rate zones can replace RPE where available (Z1–2 = 1.0, Z3 = 1.5, Z4–5 = 2.0).
- The 90-minute and 150-point caps stop long, easy sessions (walks, long rides) from dominating, and avoid rewarding overtraining.
- The consistency bonus rewards showing up, not extremes, which matters for P3 Social Joiners.

**Valid activity:** an intentional session of ≥ 10 minutes, submitted within 24 hours, with either a screenshot from any app/watch (duration visible) or a short self-report ("45 dk futbol, orta"). Self-reports are accepted on trust. We record which kind it was so we can compare.

**Excluded:** daily step totals without a session, commuting, anything nutrition-related, and duplicate submissions of the same session.

**Known fairness risks to watch (log every dispute):**
- RPE inflation (everyone says "hard"). Compare self-reports with screenshots.
- Team sports have rest periods (football 90 min ≠ 90 min of running).
- Strength sessions contain long rests between sets.
- Very fit members reach the cap daily.

## 5. Scoring sheet (Google Sheets columns)

| Column | Example | Notes |
|---|---|---|
| group_id | G2 | |
| member_id | G2-M04 | pseudonymous; names stay in WhatsApp only |
| primary_sport | football | from kickoff form |
| date | 2026-12-03 | |
| activity_type | running | |
| duration_min | 45 | as submitted |
| counted_min | 45 | min(duration, 90) |
| intensity | moderate | easy / moderate / hard |
| evidence | screenshot / self-report | |
| activity_points | 67.5 | |
| consistency_bonus | 20 | once per day |
| day_total_capped | 87.5 | min(sum, 150) |
| dispute_flag | N | Y if anyone challenged it |
| notes | | |

Leaderboard tab: cumulative points per member, rank, active days, plus a group total (for a collaborative view).

## 6. Message templates (TR) — sent only after approval, inside opted-in groups

**Day 0 kickoff (organiser forwards or Founder posts after being added)**
> Herkese merhaba! 👋 Önümüzdeki 2 hafta küçük bir deney yapıyoruz: farklı sporlar yapan arkadaşlar adil şekilde yarışabilir mi?
> **Nasıl işliyor:** Her antrenmandan sonra buraya süresini ve ne kadar zorlandığını yaz (kolay / orta / zor) ya da uygulamandan ekran görüntüsü at. Her akşam 21:00'de sıralamayı paylaşacağım.
> **Puan:** dakika × zorluk (kolay 1, orta 1,5, zor 2). Tek antrenmanda en fazla 90 dk sayılır, günde en fazla 150 puan. Her aktif gün +20 bonus.
> Beslenme, kilo vb. hiçbir şey paylaşmıyoruz, sadece aktivite. İstediğin an çıkabilirsin. Kendini zorlama, kendi temponda kal.
> Başlamadan önce 1 dakikalık form: [link]

**Kickoff form:** member nickname · primary sport · usual sessions per week · how they'll submit (screenshot / text) · consent tick (E1 §3 text, legal-reviewed).

**Daily leaderboard (21:00)**
> 📊 Gün 5 sıralaması
> 1. Ayşe (koşu) 412
> 2. Mert (futbol) 388
> 3. Can (fitness) 351
> …
> Bugün en çok aktif gün: Zeynep 🔥 5/5
> Puanla ilgili itiraz ya da soru varsa yaz, kayda alıyorum.

**Day 7 midpoint**
> Yarıyı geçtik! Şu ana kadar puanlama sana adil geldi mi? Tek kelime yeter: evet / kısmen / hayır. (İstersen nedenini de yaz.)

**Day 14 close**
> Bitti! 🎉 Kazanan: … Herkese teşekkürler. Son bir şey: 2 dakikalık değerlendirme formu: [link]

**No message offers round 2.** If a group asks, log it as a second-cycle request (H4), then reply that the Founder will get back to them.

## 7. Exit survey (TR, 2 minutes)

1. "Puanlama, farklı spor yapan kişilere karşı adildi." 1 (Hiç katılmıyorum) – 5 (Tamamen katılıyorum)
2. Sence en çok kim avantajlıydı? Neden? (açık uçlu)
3. Sıralama seni bu iki haftada normalden daha fazla spor yapmaya itti mi? Daha az / Aynı / Biraz daha fazla / Çok daha fazla
4. Aktivite paylaşmak ne kadar zahmetliydi? 1 (Çok zahmetli) – 5 (Hiç zahmetli değil)
5. Neyi değiştirirdin? (açık uçlu)

Analysis: Q1 mean overall and **by primary sport** (a fair formula shows no sport whose mean is ≥ 1 point below the others). Code Q2 and Q5 into themes.

## 8. Organiser debrief (15 min call, Day 18–21)
1. Grupta bu iki hafta nasıl geçti? Seni şaşırtan ne oldu?
2. Puanlama hakkında grupta konuşuldu mu? Ne dendi?
3. Grubu sen mi toparlamak zorunda kaldın? Ne kadar uğraştırdı?
4. Bitince grupta ne oldu?
5. *(If they asked for round 2)* Neden tekrar yapmak istediniz?

## 9. Safety, privacy and ethics
- 18+ only, checked on the kickoff form.
- Every kickoff includes "kendi temponda kal". No penalties for missing days. Caps prevent overtraining incentives.
- No nutrition, weight, body or health data is collected or scored. Volunteered health information is deleted from the sheet.
- The sheet uses pseudonymous IDs. WhatsApp names never enter the sheet, and the sheet is deleted 6 months after the test.
- The Founder leaves each WhatsApp group on Day 17 unless the group asks otherwise.
- Every dispute is logged verbatim (dispute_flag + notes). Disputes are data, not noise.

## 10. Open items
| # | Item | Owner |
|---|---|---|
| 1 | Replace or A/B the provisional formula with C's draft when available | C → governance |
| 2 | Budget for prizes (≤ ₺500) and go-ahead to recruit groups | Founder (OQ-007) |
| 3 | Legal review of the consent text (shared with E1) | Founder / legal |
| 4 | Decide whether nutrition will ever touch Arena (OQ-001). E3 assumes "no" | Founder |
