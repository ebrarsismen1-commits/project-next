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
