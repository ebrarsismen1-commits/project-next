"""G-5 (PHASE5_AUDIT): TEST_MATRIX §4 simulation anchors, re-run through the PRODUCTION engine.

The synthetic population comes from the C2 simulator (`docs/challenge/simulations/scoring_sim.py`):
the same personas, history and challenge generators, seed 20261124 and approved config
`R14_approved_D042`. Scoring, par, caps, days-par and ranking use only the production engine
(`modules/arena/engine`, constants `ARENA_SEED`, the arena part of `sv-1.1.0`). The simulator's own
scoring functions are not used.

All data is synthetic. The anchors are regression anchors for the scoring rules, not product
KPIs and not evidence about real users.

Crew counts are set by PN_SIM_CREWS and PN_SIM_SCENARIO_CREWS. The defaults, 20000 / 8000, are the scale of
`results.json`; smaller runs are too noisy for the ±0.02 spread tolerances. A full run takes about 30 s. Run directly to print the values:
    uv run python -m tests.regression.test_sim_anchors
"""

from __future__ import annotations

import importlib.util
import os
import pathlib
import random
import sys
from dataclasses import dataclass
from datetime import date, timedelta

import pytest

from project_next_api.modules.arena.engine import caps, par, scoring
from project_next_api.modules.arena.engine.constants import default_constants

SEED = 20261124
ROOT = pathlib.Path(__file__).resolve().parents[4]
SIM_PATH = ROOT / "docs/challenge/simulations/scoring_sim.py"

# TEST_MATRIX §4: (anchor value, tolerance)
ANCHORS = {
    "par_fairness_spread": (0.040, 0.02),
    "par_tie_rate": (0.812, 0.03),
    "par_sandbag_member0_win": (0.367, 0.02),
    "consistency_fairness_spread": (0.035, 0.02),
}

# Simulator persona → production metric and activity family.
METRIC = {
    "walker": ("STEPS", None),
    "pilates": ("SESSIONS", "OTHER"),
    "strength": ("SESSIONS", "STRENGTH"),
    "runner": ("DISTANCE_WALK_RUN", "WALK_RUN"),
    "cyclist": ("DISTANCE_CYCLE", "CYCLE"),
    "weekend": ("ACTIVE_MINUTES", "OTHER"),
    "returner": ("ACTIVE_MINUTES", "OTHER"),
}
START = date(2026, 1, 5)  # a Monday: simulator day index 0 = Monday


def _load_sim():
    spec = importlib.util.spec_from_file_location("scoring_sim", SIM_PATH)
    assert spec is not None and spec.loader is not None
    mod = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = mod  # dataclasses resolve their module through sys.modules
    spec.loader.exec_module(mod)
    return mod


SIM = _load_sim()
APPROVED = SIM.Params(m=2.0, half_cap=True, cons_thr_share=0.8, days_floor=True, cap120=1.1, half_factor=0.75)
C = default_constants()


@dataclass
class Scored:
    persona: str
    pgr: scoring.Standing
    con: scoring.Standing
    par_kind: str


def _records(persona: str, chal: list[float]) -> list[scoring.Record]:
    metric, fam = METRIC[persona]
    cfg = SIM.PERSONAS[persona]
    out = []
    for i, x in enumerate(chal):
        if x <= 0:
            continue
        d = START + timedelta(days=i)
        rid = f"{persona}-{i}"
        if metric == "STEPS":
            out.append(scoring.Record(rid, d, None, steps=int(round(x))))
        elif metric == "SESSIONS":
            out.append(scoring.Record(rid, d, fam, minutes=cfg["mpu"]))
        elif metric == "ACTIVE_MINUTES":
            out.append(scoring.Record(rid, d, fam, minutes=round(x, 2)))
        else:
            out.append(scoring.Record(rid, d, fam, minutes=x * cfg["mpu"], distance_km=round(x, 3)))
    return out


def _honest_starter_level(metric: str, p) -> str:
    """As the simulator assumes: the highest starter level not above the true 4-week weekly level."""
    true_level = SIM.statistics.median(SIM.weekly_totals(p.hist[-28:]))
    levels = sorted(C.starter_par[metric].items(), key=lambda kv: kv[1])
    below = [name for name, v in levels if v <= true_level]
    return below[-1] if below else levels[0][0]


def score_person(p) -> Scored:
    """Production engine end to end for one synthetic participant (no pauses, full window)."""
    metric, _ = METRIC[p.persona]
    first = START - timedelta(days=len(p.hist))
    daily = {first + timedelta(days=i): float(x) for i, x in enumerate(p.hist)}
    hist = par.History(daily, first)
    level = _honest_starter_level(metric, p)  # used only if the history is not calibrated (PAR §3.1)
    pr = par.compute_par(par.ParRequest(metric, START, hist, is_minor=False, starter_level=level), C)
    window = scoring.Window(START, p.D)
    cap = caps.cap_day(metric, pr.par, p.a, C)
    target = caps.target_total(pr.par, p.D, 0)
    rows = scoring.classify(metric, _records(p.persona, p.chal), window, C)
    pgr = scoring.pgr_standing(p.persona, scoring.daily_credits(rows, window, cap), target, C)
    thr = scoring.consistency_threshold(metric, pr.par, p.a, C)
    dp = scoring.days_par(
        threshold=thr,
        daily=daily,
        first_data_date=first,
        join_date=START,
        calibrated=par.is_calibrated(hist, START, C),
        d1_flagged=pr.d1_flagged,
        comeback=False,
        previous_w=None,
        is_minor=False,
        c=C,
    )
    con = scoring.consistency_standing(p.persona, scoring.daily_credits(rows, window, None, thr), window, dp.w, C)
    return Scored(p.persona, pgr, con, pr.par_kind)


def _win_shares(standings: list[scoring.Standing]) -> tuple[list[float], int]:
    """Production ranking (R-PGR-5/7): k co-winners at rank 1 get 1/k each; NO_RESULT → no winner."""
    keyed = [
        scoring.Standing(str(i), s.score, s.score_rank_value, s.rankable, None, s.outcome)
        for i, s in enumerate(standings)
    ]
    ranked, no_result = scoring.rank_standings(keyed, C)
    if no_result:
        return [0.0] * len(standings), 0
    k = sum(1 for s in ranked if s.rank == 1)
    return [1.0 / k if s.rank == 1 else 0.0 for s in ranked], k


def run(n_crews: int, seed: int, special: dict | None = None, crew_size: int = 4) -> dict:
    rng = random.Random(seed)
    names = list(SIM.PERSONAS)
    agg = {
        m: {"win": dict.fromkeys(names, 0.0), "cnt": dict.fromkeys(names, 0), "ties": 0, "m0": 0.0, "nores": 0}
        for m in ("pgr", "con")
    }
    for _ in range(n_crews):
        members = rng.sample(names, crew_size)
        people = [
            SIM.make_person(rng, nm, APPROVED, **(special if (special is not None and i == 0) else {}))
            for i, nm in enumerate(members)
        ]
        sc = [score_person(p) for p in people]
        for m in ("pgr", "con"):
            ws, k = _win_shares([getattr(s, m) for s in sc])
            agg_m = agg[m]
            for i, s in enumerate(sc):
                agg_m["win"][s.persona] += ws[i]
                agg_m["cnt"][s.persona] += 1
            agg_m["ties"] += 1 if k > 1 else 0
            agg_m["nores"] += 1 if k == 0 else 0
            agg_m["m0"] += ws[0]
    out = {}
    for m, agg_m in agg.items():
        share = {n: agg_m["win"][n] / agg_m["cnt"][n] for n in names if agg_m["cnt"][n]}
        out[m] = {
            "win_rate_by_persona": {n: round(v, 3) for n, v in share.items()},
            "fairness_spread": round(max(share.values()) - min(share.values()), 3),
            "tie_rate": round(agg_m["ties"] / n_crews, 3),
            "no_result_rate": round(agg_m["nores"] / n_crews, 3),
            "member0_win": round(agg_m["m0"] / n_crews, 3),
        }
    return out


def anchor_values() -> dict:
    n = int(os.environ.get("PN_SIM_CREWS", "20000"))
    ns = int(os.environ.get("PN_SIM_SCENARIO_CREWS", "8000"))
    base = run(n, SEED)
    sandbag = run(ns, SEED + 1, special={"hist_scale_last28": 0.5})
    return {
        "par_fairness_spread": base["pgr"]["fairness_spread"],
        "par_tie_rate": base["pgr"]["tie_rate"],
        "par_sandbag_member0_win": sandbag["pgr"]["member0_win"],
        "consistency_fairness_spread": base["con"]["fairness_spread"],
        "_detail": {"baseline": base, "sandbag": sandbag, "crews": [n, ns]},
    }


@pytest.mark.xfail(
    strict=True,
    reason="G-5 / CD-045 (proposed): 3 of 4 anchors are outside tolerance on the production engine. "
    "Pending the governance decision in PHASE5_AUDIT §7. Remove this mark once the decision lands",
)
def test_sim_anchors_on_production_engine():
    vals = anchor_values()
    off = {k: (vals[k], v, tol) for k, (v, tol) in ANCHORS.items() if abs(vals[k] - v) > tol}
    assert not off, f"anchors outside tolerance (actual, anchor, tol): {off}"


if __name__ == "__main__":
    import json
    import time

    t = time.time()
    v = anchor_values()
    for k, (a, tol) in ANCHORS.items():
        print(f"{k}: actual {v[k]:.3f}  anchor {a:.3f} ± {tol}  {'OK' if abs(v[k] - a) <= tol else 'OUTSIDE'}")
    print(json.dumps(v["_detail"], indent=1))
    print(f"{time.time() - t:.1f}s")
