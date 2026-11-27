"""Arena engine: par at join and daily caps.

Synthetic fixtures. Expected values come from PAR_BASELINE_PROPOSAL §3/§5, SCORING_SPEC §4/§8,
ANTI_CHEAT S-1/S-2 and TEST_MATRIX (ADV-01, 03, 08, 17, 18, 19; PROP-04).
"""

import random
from datetime import date, timedelta
from decimal import Decimal as D

import pytest

from project_next_api.modules.arena.engine import EngineError
from project_next_api.modules.arena.engine.caps import cap_day, display_cap, target_total
from project_next_api.modules.arena.engine.constants import ARENA_SEED, EngineConstants, default_constants
from project_next_api.modules.arena.engine.par import History, ParRequest, compute_par, weekly_blocks

C = default_constants()
JOIN = date(2026, 12, 14)


def hist(weekly: list[float], *, days_per_week: int = 7) -> History:
    """Weekly totals oldest first, spread evenly over `days_per_week` days of each block before JOIN."""
    daily = {}
    n = len(weekly)
    for k, total in enumerate(weekly):
        block_end = JOIN - timedelta(days=1 + 7 * (n - 1 - k))
        for i in range(days_per_week):
            daily[block_end - timedelta(days=i)] = total / days_per_week
    return History(daily, JOIN - timedelta(days=7 * n))


def req(metric, h, **kw):
    return ParRequest(metric=metric, join_date=JOIN, history=h, is_minor=kw.pop("is_minor", False), **kw)


# ---------------------------------------------------------------- par (PAR §5 worked examples)


@pytest.mark.parametrize(
    "metric,weeks,par",
    [
        ("STEPS", [38500, 41200, 35900, 40100], D(39300)),  # Ana
        ("SESSIONS", [3, 2, 3, 3], D(3)),  # Deniz
        ("DISTANCE_WALK_RUN", [22.0, 25.5, 18.0, 24.0], D("23.0")),  # Mert
        ("ACTIVE_MINUTES", [150, 160, 140, 150], D(150)),  # Selin
    ],
)
def test_par_worked_examples(metric, weeks, par):
    r = compute_par(req(metric, hist(weeks)), C)
    assert r.par == par and r.par_kind == "HISTORY" and not r.d1_flagged


def test_floor_from_long_history_without_d1():
    # 9 weeks at 30 km then 4 at 22.5 km: base 22.5 ≥ 0.7 × 30, so D1 does not flag; floor 0.8 × 30 = 24.
    r = compute_par(req("DISTANCE_WALK_RUN", hist([30] * 9 + [22.5] * 4)), C)
    assert not r.d1_flagged and r.par == D("24.0") and r.par_kind == "HISTORY"


def test_adv01_d1_restores_par_and_prompts():
    # Ece: 9 weeks at 30 km, last 4 at 12 km (13 weeks). 12 < 0.7 × 30 → D1; S-1 restores 1.0 × median = 30.
    r = compute_par(req("DISTANCE_WALK_RUN", hist([30] * 9 + [12] * 4)), C)
    assert r.d1_flagged and r.comeback_prompt and r.par_kind == "RESTORED_D1" and r.par == D("30.0")


def test_comeback_skips_floor_and_d1():
    r = compute_par(req("DISTANCE_WALK_RUN", hist([30] * 9 + [12] * 4), comeback=True), C)
    assert r.par_kind == "COMEBACK" and r.par == D("12.0") and not r.comeback_prompt


def test_adv03_second_comeback_within_90_days():
    with pytest.raises(EngineError) as e:
        compute_par(req("STEPS", hist([40000] * 4), comeback=True, last_comeback_on=JOIN - timedelta(days=89)), C)
    assert e.value.code == "comeback_not_available"
    ok = compute_par(req("STEPS", hist([40000] * 4), comeback=True, last_comeback_on=JOIN - timedelta(days=90)), C)
    assert ok.par_kind == "COMEBACK"


def test_band_count_units_can_example():
    # PAR §5: previous par 4, last weeks 2·2·2·3 (median 2), no comeback → at most 1 session down → 3.
    r = compute_par(req("SESSIONS", hist([2, 2, 2, 3]), previous_par=D(4)), C)
    assert r.par == D(3) and r.band_applied


def test_band_continuous_up_and_down():
    up = compute_par(req("STEPS", hist([60000] * 4), previous_par=D(40000)), C)
    down = compute_par(req("STEPS", hist([20000] * 4), previous_par=D(40000)), C)
    assert up.par == D(50000) and down.par == D(34000) and up.band_applied and down.band_applied


def test_bounds_and_minor_upper_factor():
    adult = compute_par(req("STEPS", hist([200000] * 4)), C)
    minor = compute_par(req("STEPS", hist([200000] * 4), is_minor=True), C)
    assert (adult.par, minor.par) == (D(140000), D(105000)) and adult.bound_clamped
    low = compute_par(req("SESSIONS", hist([0, 0, 1, 1], days_per_week=7)), C)
    assert low.par >= D(1)


def test_starter_par_and_adv19_starter_cycling():
    empty = History({}, None)
    r = compute_par(req("STEPS", empty, starter_level="GETTING_STARTED"), C)
    assert r.par == D(28000) and r.par_kind == "STARTER"
    with pytest.raises(EngineError) as e:  # third race after two starter races
        compute_par(req("STEPS", empty, starter_level="GETTING_STARTED", starter_races_used=2), C)
    assert e.value.code == "starter_level_not_allowed"
    with pytest.raises(EngineError):  # 28 days after first starter use
        compute_par(
            req("STEPS", empty, starter_level="GETTING_STARTED", starter_first_used_on=JOIN - timedelta(days=28)), C
        )
    ok = compute_par(req("STEPS", empty, starter_level="SOMETIMES_ACTIVE", starter_races_used=2), C)
    assert ok.par == D(42000)


def test_calibration_needs_14_days_and_4_active_days():
    three_days = History({JOIN - timedelta(days=i): 8000 for i in (1, 2, 3)}, JOIN - timedelta(days=20))
    r = compute_par(req("STEPS", three_days, starter_level="SOMETIMES_ACTIVE"), C)
    assert r.par_kind == "STARTER"
    four = History({JOIN - timedelta(days=i): 8000 for i in (1, 2, 3, 4)}, JOIN - timedelta(days=14))
    assert compute_par(req("STEPS", four), C).par_kind == "HISTORY"


def test_paused_days_are_prorated():
    h = hist([42000, 42000, 42000, 42000])
    excluded = frozenset(JOIN - timedelta(days=i) for i in (1, 2, 3))  # 3 days of the last block
    h2 = History({d: (0 if d in excluded else v) for d, v in h.daily.items()}, h.first_data_date, excluded)
    assert weekly_blocks(h2, JOIN, 4)[-1] == D(42000)


def test_qualifying_days_is_not_a_par_metric():
    with pytest.raises(EngineError) as e:
        compute_par(req("QUALIFYING_DAYS", hist([3] * 4)), C)
    assert e.value.code == "metric_not_allowed"


def test_constants_missing_keys_fail_loudly():
    broken = {"arena": {k: v for k, v in ARENA_SEED["arena"].items() if k != "daily_cap_h"}}
    with pytest.raises(KeyError):
        EngineConstants.from_registry(broken)


# ---------------------------------------------------------------- caps (SCORING_SPEC §8, D-038/D-042/CD-033)


@pytest.mark.parametrize(
    "metric,par,a,shown",
    [
        ("STEPS", D(39300), 5, D(15700)),  # Ana
        ("STEPS", D(39300), 7, D(11200)),
        ("STEPS", D(39300), 2, D(29400)),  # h = 0.75 binds
        ("SESSIONS", D(3), 3, D(2)),  # Deniz
        ("SESSIONS", D(3), 5, D(2)),
        ("DISTANCE_WALK_RUN", D("23.0"), 4, D("11.5")),  # Mert
        ("ACTIVE_MINUTES", D(150), 3, D(100)),  # Selin
    ],
)
def test_cap_worked_examples(metric, par, a, shown):
    assert display_cap(metric, cap_day(metric, par, a, C), C) == shown


def test_adv08_fabricated_day_bounded():
    assert cap_day("ACTIVE_MINUTES", D(150), 3, C) == D(100)  # 300 min logged → ≤ 100 count


def test_ac_pgr_03_weekend_warrior_cap():
    assert cap_day("ACTIVE_MINUTES", D(150), 2, C) == D("112.5")


def test_adv18_two_session_par_one_per_day():
    assert cap_day("SESSIONS", D(2), 2, C) == D(1)
    assert cap_day("SESSIONS", D(1), 2, C) == D(1)


def test_adv17_planned_days_range():
    for a in (1, 8):
        with pytest.raises(EngineError) as e:
            cap_day("STEPS", D(40000), a, C)
        assert e.value.code == "planned_days_out_of_range"


def test_ceiling_binds():
    assert cap_day("STEPS", D(140000), 2, C) == D(35000)


def test_prop04_cap_bounds_random():
    rng = random.Random(20261127)
    for _ in range(2000):
        metric = rng.choice(["STEPS", "ACTIVE_MINUTES", "SESSIONS", "DISTANCE_WALK_RUN"])
        a = rng.randint(2, 7)
        par = D(rng.randint(1, 6)) if metric == "SESSIONS" else D(rng.randint(35, 140000))
        cap = cap_day(metric, par, a, C)
        assert cap <= C.ceiling(metric)
        if metric == "SESSIONS":
            assert cap >= 1 and (par < 2 or cap < par) and cap == cap.to_integral_value()
        else:
            assert cap <= D(2) * par / a and cap <= D("0.75") * par


def test_target_total_with_pauses():
    assert target_total(D(150), 14, 0) == D(300)
    assert target_total(D(150), 14, 4) == D(150) * 10 / 7
