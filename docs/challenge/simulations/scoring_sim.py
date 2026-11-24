"""PROJECT NEXT — C2 scoring simulation (synthetic data only).

Deterministic (seeded), Python standard library only. Run from the repo root:

    python3 -I docs/challenge/simulations/scoring_sim.py [--quick]

Writes docs/challenge/simulations/results.json (or results_quick.json).

Every behavioural parameter below is an ASSUMPTION made for simulation, not
measured user data. Results show how the scoring rules respond to these
assumptions; they do not show how real users behave.
"""
from __future__ import annotations

import json
import math
import random
import statistics
import sys
from dataclasses import dataclass, field

# --------------------------------------------------------------------------
# Synthetic personas (ASSUMPTIONS). dows = scheduled weekdays (0 = Monday).
# kind: daily = amount every day; session = amount on session days; count = 1 per session.
# mpu = minutes per unit (only used by the naive raw-minutes model M0).
# --------------------------------------------------------------------------
PERSONAS = {
    "walker":   dict(unit="steps",    kind="daily",   dows=tuple(range(7)),  p=1.00, mu=5500, sd=1500, mpu=1 / 100),
    "pilates":  dict(unit="sessions", kind="count",   dows=(0, 2, 4),        p=0.85, mu=1,    sd=0,    mpu=50),
    "runner":   dict(unit="km",       kind="session", dows=(0, 1, 3, 4, 6),  p=0.85, mu=8.0,  sd=2.0,  mpu=5.5),
    "strength": dict(unit="sessions", kind="count",   dows=(0, 1, 3, 4),     p=0.88, mu=1,    sd=0,    mpu=60),
    "weekend":  dict(unit="minutes",  kind="session", dows=(5, 6),           p=0.85, mu=75,   sd=15,   mpu=1),
    "cyclist":  dict(unit="km",       kind="session", dows=(1, 3, 5),        p=0.80, mu=30.0, sd=10.0, mpu=2.4),
    # Accessibility persona: returning after a break, short and irregular sessions.
    "returner": dict(unit="minutes",  kind="session", dows=(0, 2, 4),        p=0.65, mu=25,   sd=8,    mpu=1),
}
UNIT_PREC = {"steps": 100, "sessions": 1, "km": 0.1, "minutes": 1}
# Per-day absolute ceilings [C2] (CHALLENGE_RULES R-PGR-1). km uses the cycling
# ceiling for the cyclist and the walk/run ceiling otherwise.
CEILING = {"steps": 35000, "sessions": 4, "km_runner": 30, "km_cyclist": 120, "minutes": 180}
STARTER = {  # PAR_BASELINE_PROPOSAL §3.1, weekly values
    "steps": (28000, 42000, 56000), "sessions": (1, 2, 3), "minutes": (60, 120, 180),
    "km_runner": (5, 10, 20), "km_cyclist": (15, 30, 60),
}
MODELS = ["M0_raw_minutes", "M1u_pct_uncapped", "M1_pgr_cap100", "M1b_pgr_cap120",
          "M2_consistency", "M3_hybrid", "M4_cap100_tb_consistency",
          "M2p_consistency_par", "M3p_hybrid_par", "M4p_cap100_tb_consistency_par",
          "M1w_cap100_weekly_cap"]


def unit_key(persona: str) -> str:
    u = PERSONAS[persona]["unit"]
    return f"km_{persona}" if u == "km" else u


def rnd(x: float, prec: float) -> float:
    return math.floor(x / prec + 0.5) * prec


@dataclass
class Params:
    D: int = 14                  # challenge days
    cap120: float = 1.2          # bounded cap for M1b
    m: float = 1.5               # daily cap multiplier (R-PGR-1)
    alpha: float = 0.7           # hybrid weight on completion (M3)
    floor_factor: float = 0.8    # par floor vs 90-day median
    use_floor: bool = True
    effort_mu: float = 1.05      # median challenge effort multiplier, same for every persona
    effort_sigma: float = 0.12   # lognormal sigma of challenge effort
    week_sd: float = 0.08        # week-to-week variation
    cons_thr_share: float = 0.5  # qualifying threshold = share of par per planned active day
    half_cap: bool = False       # D-038: daily cap never above half_factor x weekly par
    half_factor: float = 0.5
    days_floor: bool = False     # CD-030: days-par floor 0.8 x 13-week median
    days_floor_ceil: bool = False  # variant: round the floor up instead of down
    m_w: float = 2.0             # M1w: looser per-day multiplier ...
    week_cap: float = 1.25       # ... combined with a per-week counted cap (x par_week)


@dataclass
class Person:
    persona: str
    effort: float
    hist: list = field(default_factory=list)      # 91 days before join (unit)
    chal: list = field(default_factory=list)      # D challenge days (unit)
    chal_min: list = field(default_factory=list)  # D challenge days (minutes, for M0)
    paused: set = field(default_factory=set)
    par: float = 0.0
    a: int = 7
    D: int = 14                                   # participant window length (late join < P.D)


def day_amount(rng: random.Random, cfg: dict, dow: int, e: float) -> float:
    kind = cfg["kind"]
    if kind == "daily":
        return max(0.0, rng.gauss(cfg["mu"] * e, cfg["sd"]))
    if dow in cfg["dows"]:
        if rng.random() < min(0.97, cfg["p"] * e):
            if kind == "count":
                return 1.0
            return max(cfg["mu"] * 0.25, rng.gauss(cfg["mu"] * e, cfg["sd"]))
        return 0.0
    # Unscheduled day: an extra session only when effort > 1 (ASSUMPTION).
    if e > 1.0 and rng.random() < (e - 1.0) * 0.3:
        return 1.0 if kind == "count" else max(cfg["mu"] * 0.25, rng.gauss(cfg["mu"] * 0.8, cfg["sd"]))
    return 0.0


def gen_series(rng, cfg, days, e, week_sd):
    out, wk = [], 1.0
    for d in range(days):
        if d % 7 == 0:
            wk = max(0.5, rng.gauss(1.0, week_sd))
        out.append(day_amount(rng, cfg, d % 7, e * wk))
    return out


def weekly_totals(series):
    n = len(series) // 7
    return [sum(series[len(series) - 7 * (i + 1): len(series) - 7 * i]) for i in range(n)][::-1]


def compute_par(p: Person, P: Params) -> float:
    unit = PERSONAS[p.persona]["unit"]
    par = statistics.median(weekly_totals(p.hist[-28:]))
    if P.use_floor:
        par = max(par, P.floor_factor * statistics.median(weekly_totals(p.hist[-91:])))
    return max(rnd(par, UNIT_PREC[unit]), UNIT_PREC[unit])


def starter_par(p: Person) -> float:
    """Honest self-report: highest starter band not above the true weekly level."""
    bands = STARTER[unit_key(p.persona)]
    true_level = statistics.median(weekly_totals(p.hist[-28:]))
    below = [b for b in bands if b <= true_level]
    return below[-1] if below else bands[0]


def daily_cap(p: Person, P: Params) -> float:
    c = P.m * p.par / p.a
    if PERSONAS[p.persona]["kind"] == "count":
        c = math.ceil(c)  # CD-026: whole sessions
        if P.half_cap:
            # D-038/D-042 for count units: ceil(h x par), but never the whole par when par >= 2
            # (counterexample: h = 0.75, par 2 -> ceil(1.5) = 2 = whole week on one day). par 1 -> 1 is unavoidable.
            lim = math.ceil(p.par * P.half_factor)
            if p.par >= 2:
                lim = min(lim, int(p.par) - 1)
            c = min(c, lim)
        c = max(1, c)
    elif P.half_cap:
        c = min(c, P.half_factor * p.par)  # D-038
    return min(c, CEILING[unit_key(p.persona)])


def completion(p: Person, P: Params, cap: float) -> float:
    dc = daily_cap(p, P)
    target = p.par * (p.D - len(p.paused)) / 7
    counted = sum(min(x, dc) for d, x in enumerate(p.chal) if d not in p.paused)
    raw = counted / target if target > 0 else 0.0
    return min(cap, raw)


def cons_threshold(p: Person, P: Params) -> float:
    share = P.cons_thr_share if getattr(p, "thr_share", None) is None else p.thr_share
    return 1.0 if PERSONAS[p.persona]["kind"] == "count" else share * p.par / p.a


def days_par(p: Person, P: Params) -> int:
    """Weekly qualifying-day target derived from the participant's own history (median of 4 weeks, floored)."""
    if getattr(p, "w_override", None) is not None:  # C3 S-4: recompute from 13-week history on a D1 flag
        return p.w_override
    thr = cons_threshold(p, P)
    h = p.hist[-28:]
    weeks = [sum(1 for x in h[7 * k: 7 * k + 7] if x >= thr) for k in range(4)]
    w = math.floor(statistics.median(weeks))
    if P.days_floor:  # CD-030
        h13 = p.hist[-91:]
        w13 = [sum(1 for x in h13[7 * k: 7 * k + 7] if x >= thr) for k in range(13)]
        f = 0.8 * statistics.median(w13)
        w = max(w, math.ceil(f) if P.days_floor_ceil else math.floor(f))
    return max(1, min(6, w))


def completion_weekly(p: Person, P: Params) -> float:
    """M1w: per-day cap m_w, plus counted per challenge week <= week_cap x par (pro-rated for pauses)."""
    c = P.m_w * p.par / p.a
    if PERSONAS[p.persona]["kind"] == "count":
        c = max(1, math.ceil(c))
    dc = min(c, CEILING[unit_key(p.persona)])
    counted = 0.0
    for k in range(math.ceil(p.D / 7)):
        days = [d for d in range(7 * k, min(p.D, 7 * k + 7)) if d not in p.paused]
        wk = sum(min(p.chal[d], dc) for d in days)
        counted += min(wk, P.week_cap * p.par * len(days) / 7)
    target = p.par * (p.D - len(p.paused)) / 7
    return min(1.0, counted / target) if target > 0 else 0.0


def consistency(p: Person, P: Params, w: int | None = None) -> float:
    thr = cons_threshold(p, P)
    w = min(6, p.a) if w is None else w  # CD-015
    cred = req = 0
    for k in range(math.ceil(p.D / 7)):
        days = [d for d in range(7 * k, min(p.D, 7 * k + 7)) if d not in p.paused]
        r = math.floor(w * len(days) / 7 + 0.5)
        q = sum(1 for d in days if p.chal[d] >= thr)
        cred += min(q, r)
        req += r
    return cred / req if req else 0.0


def scores(p: Person, P: Params) -> dict:
    c100 = completion(p, P, 1.0)
    K = consistency(p, P)
    Kp = consistency(p, P, w=days_par(p, P))
    return {
        "M0_raw_minutes": sum(p.chal_min),
        "M1u_pct_uncapped": completion(p, P, math.inf),
        "M1_pgr_cap100": c100,
        "M1b_pgr_cap120": completion(p, P, P.cap120),
        "M2_consistency": K,
        "M3_hybrid": P.alpha * c100 + (1 - P.alpha) * K,
        # Lexicographic: completion (0.01 % steps) first, consistency only breaks ties.
        "M4_cap100_tb_consistency": round(c100 * 1e4) + 0.5 * K,
        # "Days par": weekly required days derived from own history, like par (D-035 analogue).
        "M2p_consistency_par": Kp,
        "M3p_hybrid_par": P.alpha * c100 + (1 - P.alpha) * Kp,
        "M4p_cap100_tb_consistency_par": round(c100 * 1e4) + 0.5 * Kp,
        "M1w_cap100_weekly_cap": completion_weekly(p, P),
    }


def make_person(rng, persona, P: Params, effort=None, hist_scale_last28=1.0,
                sick=None, pause=False, starter=False, late_days=0, thr_share=None):
    cfg = PERSONAS[persona]
    e = effort if effort is not None else math.exp(rng.gauss(math.log(P.effort_mu), P.effort_sigma))
    p = Person(persona, e)
    p.hist = gen_series(rng, cfg, 91, 1.0, P.week_sd)
    if hist_scale_last28 != 1.0:  # deliberate pre-join dip (sandbagging)
        if cfg["kind"] == "count":
            p.hist[-28:] = [x if rng.random() < hist_scale_last28 else 0.0 for x in p.hist[-28:]]
        else:
            p.hist[-28:] = [x * hist_scale_last28 for x in p.hist[-28:]]
    p.D = P.D - late_days
    p.chal = gen_series(rng, cfg, p.D, e, P.week_sd)
    if sick:
        s0, s1 = sick
        for d in range(s0, min(p.D, s1)):
            p.chal[d] = 0.0
        if pause:
            p.paused = set(range(s0, min(p.D, s1)))
    p.chal_min = [x * cfg["mpu"] for x in p.chal]
    p.a = max(2, min(7, len(cfg["dows"])))  # CD-027
    p.par = starter_par(p) if starter else compute_par(p, P)
    p.thr_share = thr_share
    return p


def ranks(vals):
    vals = [round(v, 4) for v in vals]
    return [1 + sum(1 for x in vals if x > v) for v in vals]


def win_shares(vals):
    """Fractional win credit: k co-winners get 1/k each."""
    r = ranks(vals)
    k = r.count(1)
    return [1.0 / k if x == 1 else 0.0 for x in r], k


def run_crews(rng, P: Params, n_crews: int, crew_size=4, special=None):
    """special: keyword args for make_person, applied to member 0 only."""
    names = list(PERSONAS)
    agg = {m: dict(win={n: 0.0 for n in names}, cnt={n: 0 for n in names}, ties=0,
                   top_effort_win=0.0, m0_win=0.0, m0_score=[]) for m in MODELS}
    for _ in range(n_crews):
        members = rng.sample(names, crew_size)
        people = [make_person(rng, nm, P, **(special if (special is not None and i == 0) else {}))
                  for i, nm in enumerate(members)]
        sc = [scores(p, P) for p in people]
        top = max(range(crew_size), key=lambda i: people[i].effort)
        for m in MODELS:
            ws, k = win_shares([s[m] for s in sc])
            A = agg[m]
            for i, p in enumerate(people):
                A["win"][p.persona] += ws[i]
                A["cnt"][p.persona] += 1
            A["ties"] += 1 if k > 1 else 0
            A["top_effort_win"] += ws[top]
            A["m0_win"] += ws[0]
            A["m0_score"].append(sc[0][m])
    out = {}
    for m, A in agg.items():
        share = {n: A["win"][n] / A["cnt"][n] for n in names if A["cnt"][n]}
        out[m] = dict(
            win_rate_by_persona={n: round(v, 3) for n, v in share.items()},
            fairness_spread=round(max(share.values()) - min(share.values()), 3),
            tie_rate=round(A["ties"] / n_crews, 3),
            top_effort_win=round(A["top_effort_win"] / n_crews, 3),
            member0_win=round(A["m0_win"] / n_crews, 3),
            member0_mean_score=round(statistics.fmean(A["m0_score"]), 3),
        )
    return out


def main(quick=False):
    N = 3000 if quick else 20000
    NS = 2000 if quick else 8000
    res = {"meta": dict(N_main=N, N_scenario=NS, seed=20261124, crew_size=4,
                        note="synthetic data; all behavioural parameters are assumptions in scoring_sim.py")}
    rng = random.Random(20261124)
    base = Params()

    res["R1_baseline_D14"] = run_crews(rng, base, N)
    for D in (7, 28):
        res[f"R2_duration_D{D}"] = run_crews(rng, Params(D=D), NS)

    res["R3_control"] = run_crews(rng, base, NS, special={})
    res["R3_sandbag_floor"] = run_crews(rng, base, NS, special=dict(hist_scale_last28=0.5))
    res["R3_sandbag_nofloor"] = run_crews(rng, Params(use_floor=False), NS, special=dict(hist_scale_last28=0.5))

    res["R4_effort_1.1"] = run_crews(rng, base, NS, special=dict(effort=1.1))
    res["R4_effort_1.5"] = run_crews(rng, base, NS, special=dict(effort=1.5))

    res["R5_sick_nopause"] = run_crews(rng, base, NS, special=dict(sick=(4, 9), pause=False))
    res["R5_sick_pause"] = run_crews(rng, base, NS, special=dict(sick=(4, 9), pause=True))

    res["R6_starter_par"] = run_crews(rng, base, NS, special=dict(starter=True))
    res["R8_late_join_3days"] = run_crews(rng, base, NS, special=dict(late_days=3))
    res["R9_easy_threshold_0.2"] = run_crews(rng, base, NS, special=dict(thr_share=0.2))

    # Candidate calibration m = 2.0 under the adversarial scenarios.
    p2 = Params(m=2.0)
    res["R10_m2"] = {
        "baseline": run_crews(rng, p2, NS),
        "sandbag_floor": run_crews(rng, p2, NS, special=dict(hist_scale_last28=0.5)),
        "effort_1.1": run_crews(rng, p2, NS, special=dict(effort=1.1)),
        "effort_1.5": run_crews(rng, p2, NS, special=dict(effort=1.5)),
        "sick_pause": run_crews(rng, p2, NS, special=dict(sick=(4, 9), pause=True)),
        "starter_par": run_crews(rng, p2, NS, special=dict(starter=True)),
        "late_join_3days": run_crews(rng, p2, NS, special=dict(late_days=3)),
    }

    sens = {}
    for m in (1.25, 1.5, 2.0):
        sens[f"m={m}"] = run_crews(rng, Params(m=m), NS // 2)
    for a in (0.5, 0.7, 0.9):
        sens[f"alpha={a}"] = run_crews(rng, Params(alpha=a), NS // 2)
    for s in (0.06, 0.12, 0.20):
        sens[f"effort_sigma={s}"] = run_crews(rng, Params(effort_sigma=s), NS // 2)
    for t in (0.3, 0.5, 0.8):
        sens[f"cons_thr_share={t}"] = run_crews(rng, Params(cons_thr_share=t), NS // 2)
    for c in (1.1, 1.2, 1.3):
        sens[f"cap120={c}"] = run_crews(rng, Params(cap120=c), NS // 2)
    for t in (0.8,):
        sens[f"days_par_thr={t}"] = run_crews(rng, Params(cons_thr_share=t), NS // 2,
                                              special=dict(hist_scale_last28=0.5))
    for f in (0.7, 0.8, 0.9):
        sens[f"floor_factor={f}"] = run_crews(rng, Params(floor_factor=f), NS // 2,
                                              special=dict(hist_scale_last28=0.5))
    res["R7_sensitivity"] = sens

    # R11: approved configuration (D-038 m=2.0 + half-par cap; D-039 days-par thr 0.8 + floor; D-041 110 % arm).
    ap = Params(m=2.0, half_cap=True, cons_thr_share=0.8, days_floor=True, cap120=1.1)
    ap_nofloor = Params(m=2.0, half_cap=True, cons_thr_share=0.8, days_floor=False, cap120=1.1)
    ap_nohalf = Params(m=2.0, half_cap=False, cons_thr_share=0.8, days_floor=True, cap120=1.1)
    res["R11_approved"] = {
        "baseline": run_crews(rng, ap, N),
        "baseline_without_half_cap": run_crews(rng, ap_nohalf, NS),
        "D7": run_crews(rng, Params(**{**ap.__dict__, "D": 7}), NS),
        "D28": run_crews(rng, Params(**{**ap.__dict__, "D": 28}), NS),
        "control": run_crews(rng, ap, NS, special={}),
        "sandbag": run_crews(rng, ap, NS, special=dict(hist_scale_last28=0.5)),
        "sandbag_without_days_floor": run_crews(rng, ap_nofloor, NS, special=dict(hist_scale_last28=0.5)),
        "effort_1.1": run_crews(rng, ap, NS, special=dict(effort=1.1)),
        "effort_1.5": run_crews(rng, ap, NS, special=dict(effort=1.5)),
        "sick_pause": run_crews(rng, ap, NS, special=dict(sick=(4, 9), pause=True)),
        "starter_par": run_crews(rng, ap, NS, special=dict(starter=True)),
        "late_join_3days": run_crews(rng, ap, NS, special=dict(late_days=3)),
    }
    # Sensitivity of the D-038 condition: any factor < 1.0 already forces >= 2 active days per weekly par.
    res["R12_half_factor"] = {
        f"factor={f}": run_crews(rng, Params(**{**ap.__dict__, "half_factor": f}), NS)
        for f in (0.5, 0.6, 0.75, 0.9)
    }
    apc = Params(**{**ap.__dict__, "days_floor_ceil": True})
    res["R13_days_floor_ceil"] = {
        "baseline": run_crews(rng, apc, NS),
        "control": run_crews(rng, apc, NS, special={}),
        "sandbag": run_crews(rng, apc, NS, special=dict(hist_scale_last28=0.5)),
        "sick_pause": run_crews(rng, apc, NS, special=dict(sick=(4, 9), pause=True)),
    }
    # R14: approved configuration after D-042 (h = 0.75) with the corrected count-unit limit.
    ap42 = Params(**{**ap.__dict__, "half_factor": 0.75})
    res["R14_approved_D042"] = {
        "baseline": run_crews(rng, ap42, N),
        "control": run_crews(rng, ap42, NS, special={}),
        "sandbag": run_crews(rng, ap42, NS, special=dict(hist_scale_last28=0.5)),
        "effort_1.5": run_crews(rng, ap42, NS, special=dict(effort=1.5)),
        "sick_pause": run_crews(rng, ap42, NS, special=dict(sick=(4, 9), pause=True)),
        "starter_par": run_crews(rng, ap42, NS, special=dict(starter=True)),
    }
    return res


if __name__ == "__main__":
    quick = "--quick" in sys.argv
    out = main(quick)
    path = __file__.replace("scoring_sim.py", "results_quick.json" if quick else "results.json")
    with open(path, "w") as f:
        json.dump(out, f, indent=1, sort_keys=True)
    print("wrote", path)
