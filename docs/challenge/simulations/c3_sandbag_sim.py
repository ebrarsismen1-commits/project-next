"""PROJECT NEXT — C3 first target: residual sandbagging (synthetic data only).

    python3 -I docs/challenge/simulations/c3_sandbag_sim.py

Reuses the personas and scoring of scoring_sim.py (approved config: m = 2.0, h = 0.75,
days-par 0.8 with floor). Member 0 of each crew gets one of the behaviours below; all
behaviour is ASSUMED. Writes c3_results.json.
"""
import json
import math
import os
import random
import statistics
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import scoring_sim as S  # noqa: E402

AP = S.Params(m=2.0, half_cap=True, half_factor=0.75, cons_thr_share=0.8, days_floor=True)
DIP_RATIO = 0.7  # D1: flag when median(4 weekly totals) < 0.7 x median(13 weekly totals) [C3 placeholder]

BEHAVIOURS = {
    "honest": dict(),
    "sandbag_no_claim": dict(dip=0.5, claim=False),
    "sandbag_false_comeback": dict(dip=0.5, claim=True),
    "legit_break_claims_comeback": dict(sick_hist=True, claim=True),
    "legit_break_no_claim": dict(sick_hist=True, claim=False),
}


def ratio(p):
    return statistics.median(S.weekly_totals(p.hist[-28:])) / max(1e-9, statistics.median(S.weekly_totals(p.hist[-91:])))


def apply_policy(p, policy, claim):
    """Recompute par for member 0 under a policy. Returns flagged (bool)."""
    unit = S.PERSONAS[p.persona]["unit"]
    base = statistics.median(S.weekly_totals(p.hist[-28:]))
    m90 = statistics.median(S.weekly_totals(p.hist[-91:]))
    flagged = ratio(p) < DIP_RATIO
    if claim and policy == "D1_restore_comeback_floor_0.6":
        par = max(base, 0.6 * m90)  # comeback relaxes the floor instead of removing it
    elif claim:  # comeback: no floor (PAR_BASELINE_PROPOSAL §3.2)
        par = base
    elif policy == "current_floor_0.8":
        par = max(base, 0.8 * m90)
    elif policy in ("D1_restore_on_flag", "D1_restore_comeback_floor_0.6", "D1_restore_plus_consistency_13w"):
        par = max(base, (1.0 if flagged else 0.8) * m90)
    else:
        raise ValueError(policy)
    p.par = max(S.rnd(par, S.UNIT_PREC[unit]), S.UNIT_PREC[unit])
    if policy == "D1_restore_plus_consistency_13w" and flagged and not claim:
        thr = S.cons_threshold(p, AP)
        q13 = [sum(1 for x in p.hist[-91:][7 * k: 7 * k + 7] if x >= thr) for k in range(13)]
        p.w_override = max(1, min(6, math.floor(statistics.median(q13))))
    return flagged


def run(policy, behaviour, n, rng):
    b = BEHAVIOURS[behaviour]
    names = list(S.PERSONAS)
    win = {"M1_pgr_cap100": 0.0, "M2p_consistency_par": 0.0}
    flags = 0
    for _ in range(n):
        members = rng.sample(names, 4)
        people = []
        for i, nm in enumerate(members):
            if i == 0:
                p = S.make_person(rng, nm, AP, hist_scale_last28=b.get("dip", 1.0))
                if b.get("sick_hist"):
                    for d in range(len(p.hist) - 28, len(p.hist) - 14):  # 2-week genuine break
                        p.hist[d] = 0.0
                flags += apply_policy(p, policy, b.get("claim", False))
            else:
                p = S.make_person(rng, nm, AP)
            people.append(p)
        sc = [S.scores(p, AP) for p in people]
        for m in win:
            ws, _ = S.win_shares([s[m] for s in sc])
            win[m] += ws[0]
    return {"flag_rate": round(flags / n, 3), **{m: round(v / n, 3) for m, v in win.items()}}


def main():
    rng = random.Random(20261125)
    n = 8000
    out = {"meta": dict(seed=20261125, n=n, dip_ratio=DIP_RATIO, note="synthetic; behaviours assumed")}
    for policy in ("current_floor_0.8", "D1_restore_on_flag", "D1_restore_comeback_floor_0.6", "D1_restore_plus_consistency_13w"):
        out[policy] = {beh: run(policy, beh, n, rng) for beh in BEHAVIOURS}
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c3_results.json")
    json.dump(out, open(path, "w"), indent=1)
    for policy in ("current_floor_0.8", "D1_restore_on_flag", "D1_restore_comeback_floor_0.6", "D1_restore_plus_consistency_13w"):
        print(f"\n{policy}")
        print("| member-0 behaviour | flagged (D1) | Par win | Consistency win |")
        print("|---|---|---|---|")
        for beh, v in out[policy].items():
            print(f"| {beh} | {v['flag_rate']:.3f} | {v['M1_pgr_cap100']:.3f} | {v['M2p_consistency_par']:.3f} |")


if __name__ == "__main__":
    main()
