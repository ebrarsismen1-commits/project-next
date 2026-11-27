"""Arena engine: daily credit, Par / Consistency / Crew Goal scoring, ranking, XP eligibility.

Synthetic fixtures. Expected values from CHALLENGE_RULES AC-PGR/AC-CON/AC-CREW, SCORING_SPEC §4–§6/§8,
TEST_MATRIX ADV-08/14/30 and PROP-01/02/03/05/06/09/10.
"""

import random
from datetime import UTC, date, datetime, timedelta
from decimal import Decimal as D

from project_next_api.modules.arena.engine.caps import cap_day, target_total
from project_next_api.modules.arena.engine.constants import default_constants
from project_next_api.modules.arena.engine.scoring import (
    COUNTED,
    HELD,
    MERGED,
    OUT_OF_WINDOW,
    PAUSED_DAY,
    WRONG_FAMILY,
    CrewMember,
    Record,
    Standing,
    Window,
    attribute_date,
    classify,
    competition_ranks,
    consistency_standing,
    consistency_threshold,
    crew_goal,
    daily_credits,
    days_par,
    pgr_standing,
    rank_standings,
    rank_value,
    xp_awards,
)

C = default_constants()
S = date(2026, 12, 7)  # start_date


def day(n: int) -> date:
    return S + timedelta(days=n - 1)


def run(rid, n, minutes, **kw):
    return Record(rid, day(n), family=kw.pop("family", "WALK_RUN"), minutes=minutes, **kw)


def pgr(records, *, metric="ACTIVE_MINUTES", par=D(150), a=3, w=None, pid="p"):
    w = w or Window(S, 7)
    rows = classify(metric, records, w, C)
    credits = daily_credits(rows, w, cap_day(metric, par, a, C))
    return pgr_standing(pid, credits, target_total(par, w.days, len(w.pauses)), C), credits, rows


# ---------------------------------------------------------------- attribution and classification


def test_ac_pgr_06_cross_midnight_goes_to_start_day():
    start = datetime(2026, 12, 9, 20, 50, tzinfo=UTC)  # 23:50 in Istanbul on day 3
    assert attribute_date(start, "Europe/Istanbul") == day(3)


def test_ac_pgr_07_before_window_counts_zero():
    st, _, rows = pgr([run("x", 0, 60)])
    assert rows[0].status == OUT_OF_WINDOW and st.counted_total == 0 and st.outcome == "NO_ACTIVITY"


def test_adv14_late_joiner_join_day_counts_zero():
    w = Window(day(3), 5)  # set up on day 2 → window from day 3 (R-LATE-2)
    st, _, rows = pgr([run("join-day", 2, 60), run("next", 3, 30)], w=w)
    assert [r.status for r in rows] == [OUT_OF_WINDOW, COUNTED] and st.counted_total == 30


def test_statuses_merged_held_wrong_family():
    recs = [
        run("m", 1, 40, merged=True),
        run("h", 1, 40, held=True),
        Record("swim", day(1), family="SWIM", distance_km=1.0),
        Record("walk", day(1), family="WALK_RUN", distance_km=5.0),
    ]
    rows = {r.record_id: r.status for r in classify("DISTANCE_WALK_RUN", recs, Window(S, 7), C)}
    assert rows == {"m": MERGED, "h": HELD, "swim": WRONG_FAMILY, "walk": COUNTED}  # E-PGR-9


def test_sessions_need_ten_minutes_and_o6_non_overlap():
    recs = [run("short", 1, 9), run("ok", 1, 30), run("o6", 1, 40, o6_non_overlap_minutes=8)]
    rows = {r.record_id: r.amount for r in classify("SESSIONS", recs, Window(S, 7), C)}
    assert rows == {"short": 0, "ok": 1, "o6": 0}


# ---------------------------------------------------------------- Par Challenge


def test_adv08_fabricated_300_minutes_counts_100():
    st, credits, _ = pgr([run("fake", 1, 300)])
    assert credits[0].raw_amount == 300 and credits[0].counted_amount == 100


def test_ac_pgr_05_and_adv30_excess_volume_is_capped_at_one():
    big, _, _ = pgr([run(f"r{i}", i, 100) for i in range(1, 8)])  # 700 counted vs T = 150
    exact, _, _ = pgr([run("a", 1, 75), run("b", 2, 75)])
    assert big.score == exact.score == 1 and big.outcome == exact.outcome == "GOAL_MET"


def test_goal_met_day():
    st, _, _ = pgr([run("a", 2, 75), run("b", 5, 75)])
    assert st.detail["goal_met_on_day"] == 5


def test_held_amount_shown_not_counted():
    st, credits, _ = pgr([run("h", 1, 60, held=True)])
    assert credits[0].held_amount == 60 and credits[0].counted_amount == 0 and st.counted_total == 0


def test_pause_shrinks_target_and_paused_day_counts_zero():
    w = Window(S, 14, frozenset({day(3), day(4)}))
    st, credits, rows = pgr([run("p", 3, 60), run("a", 1, 100)], w=w)
    assert {r.record_id: r.status for r in rows}["p"] == PAUSED_DAY
    paused = [c for c in credits if c.is_paused]
    assert all(c.counted_amount == 0 and not c.qualifies for c in paused)  # INV-04
    assert st.score == D(100) / (D(150) * 12 / 7)


def test_ac_pgr_04_competition_ranking_and_ac_pgr_10():
    sts = [
        pgr([run("a", 1, 75), run("b", 2, 75)], pid="ana")[0],
        pgr([run("a", 4, 75), run("b", 5, 75)], pid="mert")[0],
        pgr([run("a", 1, 60)], pid="selin")[0],
        pgr([], pid="zero")[0],
    ]
    ranked, result = rank_standings(sts, C)
    assert result is None and {s.participant_id: s.rank for s in ranked} == {
        "ana": 1,
        "mert": 1,
        "selin": 3,
        "zero": None,
    }
    only_one, result = rank_standings([sts[0], sts[3]], C)
    assert result == "NO_RESULT" and all(s.rank is None for s in only_one)


def test_rank_value_half_up_four_decimals():
    assert rank_value(D("0.12345"), C) == D("0.1235") and rank_value(D(2) / 3, C) == D("0.6667")


def test_prop10_competition_ranking_random():
    rng = random.Random(7)
    for _ in range(500):
        vals = {f"p{i}": D(rng.choice([1, 0.9, 0.8, 0.5])) for i in range(rng.randint(2, 10))}
        ranks = competition_ranks(vals)
        for pid, r in ranks.items():
            assert r == 1 + sum(1 for v in vals.values() if v > vals[pid])


def test_prop01_02_03_05_06_par_properties_random():
    rng = random.Random(20261127)
    for _ in range(300):
        par, a = D(rng.choice([60, 150, 300])), rng.randint(2, 7)
        recs = [run(f"r{i}", rng.randint(0, 8), rng.choice([5, 20, 45, 90, 200])) for i in range(rng.randint(0, 12))]
        st, _, _ = pgr(recs, par=par, a=a)
        assert 0 <= st.score <= 1  # PROP-01
        extra, _, _ = pgr([*recs, run("extra", rng.randint(1, 7), 30)], par=par, a=a)
        assert extra.score >= st.score  # PROP-02
        shuffled = recs[:]
        rng.shuffle(shuffled)
        assert pgr(shuffled, par=par, a=a)[0] == st  # PROP-05/06: identical result
        if st.score == 1:
            assert extra.score == 1  # PROP-03


def test_prop09_pause_neutral_on_non_paused_days():
    rng = random.Random(9)
    for _ in range(300):
        recs = [run(f"r{i}", rng.randint(1, 14), rng.choice([20, 45, 90])) for i in range(rng.randint(1, 10))]
        paused = frozenset({day(rng.randint(1, 14))})
        kept = [r for r in recs if r.local_date not in paused]
        with_pause, _, _ = pgr(kept, w=Window(S, 14, paused))
        without, _, _ = pgr(kept, w=Window(S, 14))
        assert with_pause.score >= without.score


# ---------------------------------------------------------------- Consistency (days-par)


def test_threshold_selin_and_sessions():
    assert consistency_threshold("ACTIVE_MINUTES", D(150), 3, C) == D(40)
    assert consistency_threshold("SESSIONS", D(3), 3, C) == D(1)


def _qual_history(per_week: list[int], join: date, thr: float = 40):
    daily = {}
    n = len(per_week)
    for k, q in enumerate(per_week):
        end = join - timedelta(days=1 + 7 * (n - 1 - k))
        for i in range(q):
            daily[end - timedelta(days=i)] = thr
    return daily, join - timedelta(days=7 * n)


def test_days_par_selin_example():
    daily, first = _qual_history([2, 3, 2, 3], S)
    dp = days_par(
        threshold=D(40),
        daily=daily,
        first_data_date=first,
        join_date=S,
        calibrated=True,
        d1_flagged=False,
        comeback=False,
        previous_w=None,
        is_minor=False,
        c=C,
    )
    assert (dp.w_raw, dp.w) == (2, 2)


def test_days_par_floor_drop_limit_s4_and_minor():
    daily, first = _qual_history([5] * 9 + [1] * 4, S)
    kw = dict(threshold=D(40), daily=daily, first_data_date=first, join_date=S, calibrated=True, c=C)
    floor = days_par(**kw, d1_flagged=False, comeback=False, previous_w=None, is_minor=False)
    assert (floor.w_raw, floor.w_floor, floor.w) == (1, 4, 4)  # ⌊0.8 × 5⌋ = 4
    s4 = days_par(**kw, d1_flagged=True, comeback=False, previous_w=None, is_minor=False)
    assert s4.w == 5 and s4.kind == "RESTORED_D1"  # ADV-02
    cb = days_par(**kw, d1_flagged=True, comeback=True, previous_w=None, is_minor=False)
    assert cb.w == 1 and cb.kind == "COMEBACK"
    daily7, first7 = _qual_history([7] * 4, S)
    minor = days_par(
        **{**kw, "daily": daily7, "first_data_date": first7},
        d1_flagged=False,
        comeback=False,
        previous_w=None,
        is_minor=True,
    )
    adult = days_par(
        **{**kw, "daily": daily7, "first_data_date": first7},
        d1_flagged=False,
        comeback=False,
        previous_w=None,
        is_minor=False,
    )
    assert (minor.w, adult.w) == (5, 6)
    daily2, first2 = _qual_history([2] * 4, S)
    limited = days_par(
        **{**kw, "daily": daily2, "first_data_date": first2},
        d1_flagged=False,
        comeback=False,
        previous_w=5,
        is_minor=False,
    )
    assert limited.w == 4  # at most 1 day down


def test_days_par_starter():
    dp = days_par(
        threshold=D(1),
        daily={},
        first_data_date=None,
        join_date=S,
        calibrated=False,
        d1_flagged=False,
        comeback=False,
        previous_w=None,
        is_minor=False,
        c=C,
    )
    assert dp.w == 2 and dp.kind == "STARTER"


def con(records, w, w_i, thr=D(20), metric="ACTIVE_MINUTES"):
    rows = classify(metric, records, w, C)
    return consistency_standing("p", daily_credits(rows, w, None, thr), w, w_i, C)


def test_ac_con_02_extra_days_and_selin_weeks():
    w = Window(S, 14)
    recs = [run(f"a{d}", d, 45) for d in (1, 2, 3, 4, 5)] + [run(f"b{d}", d, 45) for d in (8, 9)]
    st = con(recs, w, 3, thr=D(40))
    assert st.detail["weeks"][0] == {"week": 1, "required": 3, "qualifying": 5, "credited": 3}
    assert st.detail["extra_days"] == 2 and st.score == D(5) / 6


def test_ac_con_03_and_04_required_with_pauses():
    w = Window(S, 14, frozenset({day(i) for i in (1, 2, 3, 4)} | {day(i) for i in range(8, 15)}))
    st = con([], w, 4)
    assert [x["required"] for x in st.detail["weeks"]] == [2, 0]  # ⌊4·3/7 + 0.5⌋ = 2; fully paused week = 0


def test_ac_con_05_sessions_combine_and_ac_con_08_paused_day():
    w = Window(S, 7, frozenset({day(2)}))
    st = con([run("a", 1, 12), run("b", 1, 9), run("p", 2, 60)], w, 2)
    assert st.detail["weeks"][0]["qualifying"] == 1


def test_ac_con_07_four_weeks():
    assert len(con([], Window(S, 28), 3).detail["weeks"]) == 4


def test_not_rankable_when_nothing_required():
    st = con([], Window(S, 7, frozenset({day(1)})), 1)  # 6 available, w=1 → ⌊6/7+0.5⌋ = 1
    assert st.outcome == "NO_ACTIVITY"
    zero = con([], Window(S, 1), 3)  # 1 day, w=3 → ⌊0.93⌋ = 0 (E-CON-7)
    assert zero.outcome == "NOT_RANKABLE" and not zero.rankable


# ---------------------------------------------------------------- Crew Goal


def qd_member(pid, qualifying_days, w=None, minor=False, finished=True):
    w = w or Window(S, 14)
    recs = [run(f"{pid}{d}", d, 30) for d in qualifying_days]
    rows = classify("ACTIVE_MINUTES", recs, w, C)
    return CrewMember(pid, w, daily_credits(rows, w, None, D(20)), minor, finished)


def test_ac_crew_01_goal():
    r = crew_goal("QUALIFYING_DAYS", D(3), [qd_member(f"m{i}", []) for i in range(4)], C)
    assert r.goal == 24 and r.outcome == "NOT_REACHED"


def test_ac_crew_02_member_cap():
    m = qd_member("a", [1, 2, 3, 4, 5, 6, 8, 9, 10, 11])
    r = crew_goal("QUALIFYING_DAYS", D(3), [m, qd_member("b", [])], C)
    assert r.members[0].counted == 9


def test_crew_six_days_per_week_cap():
    m = qd_member("a", [1, 2, 3, 4, 5, 6, 7])
    r = crew_goal("QUALIFYING_DAYS", D(6), [m], C)
    assert r.members[0].counted == 6


def test_ac_crew_03_leaver_keeps_contributions():
    leaver = qd_member("l", [1, 2, 3, 4, 9], w=Window(S, 14, end_before=day(8)), finished=False)
    stay = qd_member("s", [1, 2, 3])
    r = crew_goal("QUALIFYING_DAYS", D(3), [leaver, stay], C)
    assert r.goal == 3 + 6 and r.members[0].counted == 4


def test_e_crew_7_two_members_one_inactive():
    r = crew_goal("QUALIFYING_DAYS", D(3), [qd_member("a", range(1, 15)), qd_member("b", [])], C)
    assert r.progress == D("0.75") and r.outcome == "NOT_REACHED"


def test_crew_reached_on_day_and_minor_cap():
    ms = [qd_member(f"m{i}", [1, 2, 3, 8, 9, 10]) for i in range(3)]
    r = crew_goal("QUALIFYING_DAYS", D(3), ms, C)
    assert r.outcome == "REACHED" and r.reached_on == day(10)
    minor = qd_member("k", list(range(1, 15)), minor=True)
    rm = crew_goal("QUALIFYING_DAYS", D(6), [minor], C)
    assert rm.members[0].share == D(10) and rm.members[0].member_cap == D("12.5")  # p 6 → 5, c 1.25


def test_crew_minutes_ceiling_and_no_result():
    w = Window(S, 7)
    rows = classify("ACTIVE_MINUTES", [run("x", 1, 400)], w, C)
    m = CrewMember("a", w, daily_credits(rows, w, None), False, True)
    r = crew_goal("ACTIVE_MINUTES", D(420), [m], C)
    assert r.members[0].counted == 180  # per-day ceiling
    gone = CrewMember("a", w, daily_credits(rows, w, None), False, False)
    assert crew_goal("ACTIVE_MINUTES", D(420), [gone], C).outcome == "NO_RESULT"  # E-CREW-3


# ---------------------------------------------------------------- XP eligibility


def test_xp_co_winners_and_no_placement():
    sts = [
        Standing("a", D(1), D(1), True, 1, "GOAL_MET"),
        Standing("b", D(1), D(1), True, 1, "GOAL_MET"),
        Standing("c", D("0.5"), D("0.5"), True, 3, "GOAL_PARTIAL"),
    ]
    got = [(x.participant_id, x.source) for x in xp_awards("PERSONAL_GOAL_RACE", sts)]
    assert got == [
        ("a", "CHALLENGE_FINISHED"),
        ("a", "PAR_MET"),
        ("b", "CHALLENGE_FINISHED"),
        ("b", "PAR_MET"),
        ("c", "CHALLENGE_FINISHED"),
    ]


def test_xp_crew_goal_needs_counted_day_and_finished():
    ms = [qd_member(f"m{i}", [1, 2, 3, 8, 9, 10]) for i in range(3)] + [qd_member("idle", [])]
    r = crew_goal("QUALIFYING_DAYS", D(2), ms, C)
    got = {(x.participant_id, x.source) for x in xp_awards("CREW_GOAL", crew=r, finished={"m0", "m1", "idle"})}
    assert ("m0", "CREW_GOAL_REACHED") in got and ("idle", "CREW_GOAL_REACHED") not in got
    assert ("idle", "CHALLENGE_FINISHED") in got and not any(p == "m2" for p, _ in got)


def test_no_nutrition_field_in_engine_inputs_or_outputs():
    # D-017 / R-XP-6 / ADV-23 at the engine level: no nutrition attribute exists on any engine type.
    import dataclasses

    from project_next_api.modules.arena.engine import scoring

    for cls in (scoring.Record, scoring.DailyCredit, scoring.Standing, scoring.CrewResult, scoring.XpAward):
        names = {f.name.lower() for f in dataclasses.fields(cls)}
        assert not any(k in n for n in names for k in ("kcal", "nutrition", "calorie", "protein", "fuel", "weight"))
