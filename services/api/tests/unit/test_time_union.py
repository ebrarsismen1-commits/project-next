"""Same-source step time-union — Challenge fixtures TU-1…TU-9 (PHASE3_TEST_REVIEW §1).

Expected values are copied from docs/challenge/PHASE3_TEST_REVIEW.md. CD-039:
overlap_share uses the unrounded union; only the stored total is floored.
"""

from datetime import UTC, date, datetime
from zoneinfo import ZoneInfo

from project_next_api.modules.track.union import Sample, latest_by_source_id, step_union, steps_by_day

UTC_TZ = ZoneInfo("UTC")


def t(h: int, m: int, s: int = 0, day: int = 1) -> datetime:
    return datetime(2026, 12, day, h, m, s, tzinfo=UTC)


D1, D2 = date(2026, 12, 1), date(2026, 12, 2)


def test_tu1_partial_overlap_max_rate():
    r = step_union([Sample("a", t(10, 0), t(10, 10), 600), Sample("b", t(10, 5), t(10, 15), 300)], UTC_TZ, D1)
    assert r.steps == 750
    assert r.raw == 900
    assert round(r.overlap_share, 4) == 0.1667
    assert r.overlap_corrected is True


def test_tu2_midnight_split_pro_rata():
    s = [Sample("a", t(23, 50), t(0, 10, day=2), 1200)]
    d1, d2 = step_union(s, UTC_TZ, D1), step_union(s, UTC_TZ, D2)
    assert (d1.steps, d2.steps) == (600, 600)
    assert (d1.raw, d2.raw) == (600, 600)
    assert (d1.overlap_share, d2.overlap_share) == (0, 0)
    assert not d1.overlap_corrected and not d2.overlap_corrected


def test_tu3_zero_duration_point_count():
    r = step_union([Sample("a", t(0, 0), t(0, 10), 600), Sample("p", t(12, 0), t(12, 0), 50)], UTC_TZ, D1)
    assert r.steps == 650
    assert r.raw == 650
    assert r.overlap_share == 0


def test_tu4_identical_times_different_source_id():
    r = step_union([Sample("a", t(9, 0), t(9, 10), 600), Sample("b", t(9, 0), t(9, 10), 600)], UTC_TZ, D1)
    assert r.steps == 600
    assert r.raw == 1200
    assert r.overlap_share == 0.5
    assert r.overlap_corrected is True


def test_tu5_device_keys_never_merged():
    # Grouping is by source_device_key before the union is computed (CD-037).
    by_key = {
        "healthkit:phone": [Sample("p1", t(9, 0), t(9, 10), 600)],
        "healthkit:watch": [Sample("w1", t(9, 0), t(9, 10), 600)],
    }
    results = {k: step_union(v, UTC_TZ, D1) for k, v in by_key.items()}
    assert results["healthkit:phone"].steps == 600
    assert results["healthkit:watch"].steps == 600
    assert all(r.overlap_share == 0 for r in results.values())


def test_tu6_counts_on_participant_timezone_day():
    ist = ZoneInfo("Europe/Istanbul")
    s = [Sample("a", t(22, 30), t(22, 40), 1000)]
    days = steps_by_day(s, ist, [D1, D2])
    assert days[D1].steps == 0
    assert days[D2].steps == 1000


def test_tu7_unrounded_share_cd039():
    s = [Sample("a", t(23, 59, 50), t(0, 0, 10, day=2), 3)]
    d1, d2 = step_union(s, UTC_TZ, D1), step_union(s, UTC_TZ, D2)
    assert (d1.steps, d2.steps) == (1, 1)
    assert (d1.raw, d2.raw) == (1.5, 1.5)
    assert (d1.overlap_share, d2.overlap_share) == (0, 0)
    assert not d1.overlap_corrected and not d2.overlap_corrected


def test_tu8_order_independent():
    fwd = [Sample("a", t(10, 0), t(10, 10), 600), Sample("b", t(10, 5), t(10, 15), 300)]
    assert step_union(fwd, UTC_TZ, D1) == step_union(list(reversed(fwd)), UTC_TZ, D1)


def test_tu9_upsert_uses_new_value_only():
    # The store keeps one row per source_id; the latest upload replaces the old one.
    rows = latest_by_source_id([Sample("a", t(10, 0), t(10, 10), 600), Sample("a", t(10, 0), t(10, 10), 400)])
    assert step_union(rows, UTC_TZ, D1).steps == 400
