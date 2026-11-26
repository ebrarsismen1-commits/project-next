"""Personal steps par for Home: PAR_BASELINE_PROPOSAL §3.3 (CD-043) expected values HP-1..HP-5 + clamp."""

from datetime import date, timedelta

from project_next_api.modules.home.router import par_days_left, steps_par_week

DAY = date(2026, 11, 26)


def _from_blocks(blocks: list[list[int]]) -> dict[date, int]:
    """blocks oldest first, each a list of 7 daily values, ending yesterday."""
    flat = [v for b in blocks for v in b]
    return {DAY - timedelta(days=len(flat) - i): v for i, v in enumerate(flat)}


HP1 = [[5500] * 7, [5900] * 7, [5100] * 7, [5700] * 7]


def test_hp1_median_of_four_blocks():
    d = _from_blocks(HP1)
    assert min(d) == DAY - timedelta(days=28)
    assert steps_par_week(d, min(d), DAY) == 39200


def test_hp2_floor_beats_base():
    d = _from_blocks(HP1)
    d.update({DAY - timedelta(days=i): 8000 for i in range(29, 85)})
    assert steps_par_week(d, min(d), DAY) == 44800


def test_hp3_round_half_up():
    d = _from_blocks([[5500] * 7, [5700] * 6 + [5800], [5100] * 7, [5900] * 7])
    assert steps_par_week(d, min(d), DAY) == 39300


def test_hp4_twenty_days_is_null():
    d = {DAY - timedelta(days=i): 6000 for i in range(1, 21)}
    assert steps_par_week(d, min(d), DAY) is None
    assert par_days_left(d, min(d), DAY) == 8


def test_hp5_devices_never_summed():
    # Caller passes the highest single device key per day (phone 6,000 vs watch 5,000).
    d = {DAY - timedelta(days=i): max(6000, 5000) for i in range(1, 29)}
    assert steps_par_week(d, min(d), DAY) == 42000


def test_clamp_upper_and_minor_bound():
    d = {DAY - timedelta(days=i): 25000 for i in range(1, 29)}
    assert steps_par_week(d, min(d), DAY) == 140000
    assert steps_par_week(d, min(d), DAY, is_minor=True) == 105000


def test_needs_four_recorded_days_in_last_14():
    d = {DAY - timedelta(days=i): (0 if i <= 14 else 6000) for i in range(1, 40)}
    d[DAY - timedelta(days=3)] = 9000
    assert steps_par_week(d, min(k for k, v in d.items() if v), DAY) is None


def test_no_history():
    assert steps_par_week({}, None, DAY) is None
    assert par_days_left({}, None, DAY) == 28
