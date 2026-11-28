"""D-076 / Challenge GPS_RECORDING.md: server-side computation from raw points (GPS-xx subset)."""

from datetime import UTC, datetime, timedelta

from project_next_api.modules.track import gps

T0 = datetime(2026, 11, 28, 7, tzinfo=UTC)
LAT, LON0 = 40.99, 29.03
M_PER_DEG_LON = gps.haversine_m(LAT, LON0, LAT, LON0 + 1)


def track(n, step_m=10.0, dt_s=3, acc=5.0, start_s=0, lon_off_m=0.0, **kw):
    return [
        {
            "t": int((T0 + timedelta(seconds=start_s + i * dt_s)).timestamp() * 1000),
            "lat": LAT,
            "lon": LON0 + (lon_off_m + i * step_m) / M_PER_DEG_LON,
            "h_acc": acc,
            "speed": step_m / dt_s,
            "alt": 10.0 + (i % 3),
            "simulated": kw.get("simulated", False),
            "accessory": None,
        }
        for i in range(n)
    ]


def test_distance_and_moving_time_from_points():
    r = gps.compute(track(201), "RUN", [])  # 200 × 10 m in 600 s
    assert abs(r.distance_m - 2000) < 2
    assert r.moving_s == 600
    assert r.started_at == T0 and r.ended_at == T0 + timedelta(seconds=600)
    assert r.hold is None


def test_inaccurate_invalid_and_duplicate_points_are_dropped():
    pts = track(101)
    pts[10]["h_acc"] = 80  # low accuracy: no distance from it
    pts[11]["h_acc"] = -1  # invalid
    pts.insert(20, dict(pts[20]))  # duplicate t
    r = gps.compute(pts, "RUN", [])
    assert abs(r.distance_m - 1000) < 2  # straight line, so skipping points keeps the distance
    assert r.accepted == 99


def test_jump_segment_counts_neither_distance_nor_time():
    pts = track(101)
    for p in pts[50:]:
        p["lon"] += 1000 / M_PER_DEG_LON  # a 1 km teleport between point 49 and 50 (333 m/s)
    r = gps.compute(pts, "RUN", [])
    assert abs(r.distance_m - 990) < 2  # 99 normal segments
    assert r.moving_s == 297


def test_long_gap_counts_no_distance():
    a = track(51)
    b = track(51, start_s=150 + 300, lon_off_m=500 + 200)  # 300 s gap, 200 m away
    r = gps.compute(a + b, "RUN", [])
    assert abs(r.distance_m - 1000) < 2


def test_manual_pause_and_auto_pause_stop_moving_time():
    moving = track(41)  # 120 s
    still = [dict(moving[-1], t=moving[-1]["t"] + k * 3000, speed=0.0) for k in range(1, 21)]  # 60 s still
    r = gps.compute(moving + still, "RUN", [])
    assert r.moving_s == 120  # standing is auto-paused (≥ 10 s below 0.5 m/s)
    t_pause = [moving[10]["t"], moving[20]["t"]]
    r2 = gps.compute(moving, "RUN", [t_pause])
    assert r2.moving_s == 90 and abs(r2.distance_m - 300) < 2


def test_too_short_contributes_nothing():
    r = gps.compute(track(10), "RUN", [])  # 27 s, 90 m
    assert r.too_short and r.counted_distance_m == 0 and r.counted_moving_s == 0


def test_simulated_point_is_a_strong_signal():
    r = gps.compute(track(201, simulated=True), "RUN", [])
    assert r.hold == "GPS_SIMULATED"


def test_null_simulated_is_never_a_signal():
    pts = track(201)
    for p in pts:
        p["simulated"] = None
    assert gps.compute(pts, "RUN", []).hold is None


def test_two_weak_signals_hold_as_pattern():
    # Perfect 1 s grid (S-TICK) + identical accuracy and flat altitude (S-ACC) over > 10 min.
    pts = track(700, step_m=3.0, dt_s=1)
    for p in pts:
        p["alt"] = 10.0
    r = gps.compute(pts, "RUN", [])
    assert r.hold == "GPS_PATTERN"


def test_too_few_points_hold_low_quality():
    r = gps.compute(track(40, step_m=40, dt_s=9), "RUN", [])  # 351 s, 1.56 km but 40 points
    assert r.hold == "GPS_LOW_QUALITY"


def test_trim_cuts_200_m_each_end_after_distance():
    pts = track(201)
    r = gps.compute(pts, "RUN", [])
    kept = gps.trim(r.accepted_points, 200)
    first, last = kept[0], kept[-1]
    assert abs(gps.haversine_m(LAT, LON0, first["lat"], first["lon"]) - 200) < 1
    end = r.accepted_points[-1]
    assert abs(gps.haversine_m(last["lat"], last["lon"], end["lat"], end["lon"]) - 200) < 1
    assert abs(r.distance_m - 2000) < 2
    assert len(gps.trim(track(30), 200)) == 0


def _jitter(n, dt_s=3, step_m=5.0, radius_m=20.0, seed=1, start_s=0):
    """A phone lying still: a random walk of ~step_m per fix (1–3 m/s apparent speed) that never leaves radius_m."""
    import math
    import random

    rnd = random.Random(seed)
    x = y = 0.0
    out = []
    for i in range(n):
        a = rnd.uniform(0, 2 * math.pi)
        nx, ny = x + step_m * math.cos(a), y + step_m * math.sin(a)
        if math.hypot(nx, ny) > radius_m:
            nx, ny = x - step_m * math.cos(a), y - step_m * math.sin(a)
        x, y = nx, ny
        out.append(
            {
                "t": int((T0 + timedelta(seconds=start_s + i * dt_s)).timestamp() * 1000),
                "lat": LAT + y / 111_320,
                "lon": LON0 + x / M_PER_DEG_LON,
                "h_acc": 8.0,
                "speed": None,
                "alt": 10.0 + (i % 3),
                "simulated": False,
                "accessory": None,
            }
        )
    return out


def test_gb1_stationary_drift_counts_as_paused():
    """GPS-15: drift < 50 m in a 5-minute window is paused even though the speed rule sees 1–3 m/s."""
    pts = _jitter(300)  # 15 min on a table
    r = gps.compute(pts, "RUN", [])
    assert r.moving_s == 0 and r.distance_m == 0
    assert r.counted_moving_s == 0


def test_gb1_run_then_stationary_keeps_only_the_run():
    run = track(201)  # 2 km in 600 s
    end = run[-1]
    still = _jitter(200, start_s=603, seed=2)  # 10 min of drift at the same place
    for p in still:
        p["lat"] += end["lat"] - LAT
        p["lon"] += end["lon"] - LON0
    r = gps.compute(run + still, "RUN", [])
    assert abs(r.distance_m - 2000) < 30
    assert 595 <= r.moving_s <= 610


def test_gb1_small_track_laps_are_not_stationary():
    """A runner circling a 30 m radius loop returns near the start each lap but is never within 50 m of
    the window start for the whole window, so it still counts."""
    import math

    pts = []
    for i in range(240):  # 12 min at 3 s per fix, 3 m/s
        ang = (i * 9.0) / 30.0  # 9 m per fix along the circle
        pts.append(
            {
                "t": int((T0 + timedelta(seconds=i * 3)).timestamp() * 1000),
                "lat": LAT + 30 * math.sin(ang) / 111_320,
                "lon": LON0 + (30 + 30 * math.cos(ang) - 60) / M_PER_DEG_LON,
                "h_acc": 5.0,
                "speed": 3.0,
                "alt": 10.0 + (i % 3),
                "simulated": False,
                "accessory": None,
            }
        )
    r = gps.compute(pts, "RUN", [])
    assert r.moving_s > 600


def test_gb2_six_hours_at_1hz_is_accepted_and_fast():
    import time

    from project_next_api.modules.track import router

    assert router.GPS_MAX_POINTS >= 6 * 3600
    pts = track(6 * 3600, step_m=3.0, dt_s=1)
    t0 = time.perf_counter()
    r = gps.compute(pts, "RUN", [])
    assert time.perf_counter() - t0 < 10
    assert r.moving_s > 6 * 3600 - 10
