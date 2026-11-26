"""Activity overlap O-1…O-6 — Challenge fixtures OV-1…OV-12 (PHASE3_TEST_REVIEW §2).

OV-11 (edit inside a transaction) is covered by tests/integration/test_track_api.py.
"""

from datetime import UTC, datetime

from project_next_api.modules.track.overlap import (
    HOLD_SAME_WORKOUT,
    OVERLAP_DIFFERENT_TYPE,
    Rec,
    active_minutes,
    counted_distance_m,
    family_of,
    group,
    sessions,
)


def t(h: int, m: int) -> datetime:
    return datetime(2026, 12, 1, h, m, tzinfo=UTC)


def dev(id_, s, e, *, type_="running", summary=False, seen=t(12, 0), dist=None):
    return Rec(id_, family_of(type_), s, e, device=True, has_summary=summary, first_seen_at=seen, distance_m=dist)


def manual(id_, s, e, *, type_="running"):
    return Rec(id_, family_of(type_), s, e, device=False, has_summary=False, first_seen_at=t(12, 0))


def test_ov1_half_overlap_merges():
    r = group([dev("a", t(10, 0), t(11, 0)), dev("b", t(10, 30), t(11, 0))])
    assert r["a"].merged_into is None and r["b"].merged_into == "a"


def test_ov2_threshold_inclusive():
    r = group([dev("a", t(10, 0), t(11, 0)), dev("b", t(10, 45), t(11, 15))])
    assert r["b"].merged_into == "a"


def test_ov3_below_threshold_both_count():
    r = group([dev("a", t(10, 0), t(11, 0)), dev("b", t(10, 46), t(11, 16))])
    assert r["a"].merged_into is None and r["b"].merged_into is None


def test_ov4_workout_summary_wins():
    r = group([dev("a-phone", t(10, 0), t(10, 40)), dev("b-watch", t(10, 0), t(10, 40), summary=True)])
    assert r["b-watch"].merged_into is None
    assert r["a-phone"].merged_into == "b-watch"


def test_ov5_earliest_first_seen_wins():
    r = group(
        [
            dev("a", t(10, 0), t(10, 40), summary=True, seen=t(9, 5)),
            dev("b", t(10, 0), t(10, 40), summary=True, seen=t(9, 0)),
        ]
    )
    assert r["b"].merged_into is None and r["a"].merged_into == "b"


def test_ov6_lowest_id_tiebreak():
    r = group(
        [
            dev("0002", t(10, 0), t(10, 40), summary=True, seen=t(9, 0)),
            dev("0001", t(10, 0), t(10, 40), summary=True, seen=t(9, 0)),
        ]
    )
    assert r["0001"].merged_into is None and r["0002"].merged_into == "0001"


def test_ov7_canonical_values_no_max_no_sum():
    recs = [
        dev("a", t(10, 0), t(10, 30), summary=True, seen=t(9, 0), dist=5000),
        dev("b", t(10, 0), t(10, 30), seen=t(9, 1), dist=5600),
    ]
    assert counted_distance_m(recs, group(recs)) == 5000


def test_ov8_manual_held_then_answered():
    recs = [manual("m", t(10, 0), t(10, 45)), dev("d", t(10, 5), t(10, 45))]
    r = group(recs)
    assert r["m"].hold == HOLD_SAME_WORKOUT and r["m"].merged_into is None
    assert r["d"].hold is None
    same = group(recs, answers={"m": True})
    assert same["m"].merged_into == "d" and same["m"].hold is None
    diff = group(recs, answers={"m": False})
    assert diff["m"].merged_into is None and diff["m"].hold is None
    assert active_minutes(recs, diff) == 45 + 40


def test_ov9_different_families():
    run = dev("a", t(10, 0), t(10, 40), type_="running")
    strength = dev("b", t(10, 20), t(11, 0), type_="traditional_strength_training")
    recs = [run, strength]
    r = group(recs)
    assert OVERLAP_DIFFERENT_TYPE in r["a"].flags and OVERLAP_DIFFERENT_TYPE in r["b"].flags
    assert r["a"].merged_into is None and r["b"].merged_into is None
    assert active_minutes(recs, r) == 40  # 40/40 tie → only one counts
    assert sessions(recs, r) == 2  # each has 20 min non-overlapping ≥ 10


def test_ov10_star_grouping_cd042():
    # D-060 / CD-042: merge only records overlapping the canonical; a merged record doesn't link groups.
    recs = [dev("a", t(10, 0), t(10, 40)), dev("b", t(10, 20), t(11, 0)), dev("c", t(10, 40), t(11, 20))]
    r = group(recs)
    assert r["a"].merged_into is None and r["b"].merged_into == "a" and r["c"].merged_into is None
    assert active_minutes(recs, r) == 80


def test_ov12_walk_and_run_same_family():
    recs = [
        dev("phone", t(8, 0), t(8, 50), type_="walking"),
        dev("watch", t(8, 0), t(8, 50), type_="running", summary=True),
    ]
    r = group(recs)
    assert family_of("walking") == family_of("running") == "WALK_RUN"
    assert r["phone"].merged_into == "watch"


def test_unknown_type_maps_to_other():
    assert family_of("underwater_basket_weaving") == "OTHER"
