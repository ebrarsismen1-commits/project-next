"""Arena engine: state machines (STATE_MACHINE AC-SM-01…10) and trust layer (ANTI_CHEAT Parts 4/5, R-DISP).

Synthetic fixtures. TEST_MATRIX ADV-05/09/15/16/20/21/28, CON-03.
"""

from dataclasses import replace
from datetime import UTC, date, datetime, timedelta
from zoneinfo import ZoneInfo

import pytest

from project_next_api.modules.arena.engine import EngineError
from project_next_api.modules.arena.engine.constants import default_constants
from project_next_api.modules.arena.engine.state_machine import (
    Challenge,
    Participant,
    accept,
    add_pauses,
    cancel_by_creator,
    cancel_pause,
    cancels_for_no_participants,
    complete_setup,
    derived_state,
    dispute_removal,
    edit_setup,
    late_join_cutoff,
    leave,
    platform_correction,
    remove_by_creator,
    scheduler_tick,
    timers_after,
)
from project_next_api.modules.arena.engine.trust import (
    ActivityFacts,
    DisputeRequest,
    attachment_required,
    day_overlap_holds,
    hold_rules,
    late_sync,
    open_dispute,
    resolve_at_window_end,
    steps_hold,
)

C = default_constants()
S = date(2026, 12, 7)
IST, NY = "Europe/Istanbul", "America/New_York"


def ch(**kw):
    base = dict(
        id="c1",
        state="SCHEDULED",
        mode="PERSONAL_GOAL_RACE",
        start_date=S,
        duration_days=14,
        reference_tz=IST,
        late_join_allowed=True,
    )
    return Challenge(**{**base, **kw})


def p(pid, state="READY", tz=IST, **kw):
    return Participant(pid, state, tz, **kw)


def local(d, h, tz):
    return datetime(d.year, d.month, d.day, h, tzinfo=ZoneInfo(tz))


# ---------------------------------------------------------------- scheduler


def test_ac_sm_01_one_ready_cancels():
    out = scheduler_tick(ch(), [p("a"), p("b", "JOINED")], local(S, 0, IST), C)
    codes = [t.code for t in out]
    assert "C-T5" in codes and "C-T4" not in codes
    assert next(t for t in out if t.code == "C-T5").reason == "INSUFFICIENT_PARTICIPANTS"
    assert {t.subject_id: (t.to_state, t.reason) for t in out if t.code == "X-2"} == {
        "a": ("LEFT", "CHALLENGE_CANCELLED"),
        "b": ("LEFT", "CHALLENGE_CANCELLED"),
    }


def test_ac_sm_02_windows_across_zones():
    c0, parts = ch(), [p("ist"), p("ny", tz=NY)]
    assert scheduler_tick(c0, parts, local(S, 0, IST) - timedelta(seconds=1), C) == []
    out = scheduler_tick(c0, parts, local(S, 0, IST), C)
    assert [t.code for t in out] == ["P-T8", "C-T4"] and out[0].subject_id == "ist"
    c1 = timers_after(out[-1], c0, C)
    active = [replace(x, state="ACTIVE") for x in parts]
    end_ny = local(c1.end_date + timedelta(days=1), 0, NY)
    assert not any(t.code == "C-T7" for t in scheduler_tick(c1, active, end_ny - timedelta(seconds=1), C))
    t7 = [t for t in scheduler_tick(c1, active, end_ny, C) if t.code == "C-T7"][0]
    assert t7.occurred_at == end_ny
    assert timers_after(t7, c1, C).grace_ends_at == end_ny + timedelta(hours=48)


def test_ac_sm_03_and_con_03_repeated_tick_same_keys():
    c0, parts = ch(), [p("a"), p("b")]
    now = local(S, 6, IST)
    first, second = scheduler_tick(c0, parts, now, C), scheduler_tick(c0, parts, now, C)
    assert [t.transition_key for t in first] == [t.transition_key for t in second]  # UNIQUE key → one event
    assert len({t.transition_key for t in first}) == len(first)


def test_grace_never_skipped_and_finalisation():
    c0 = ch(state="ACTIVE", active_started_at=local(S, 0, IST))
    parts = [p("a", "ACTIVE"), p("b", "PAUSED")]
    much_later = local(S + timedelta(days=40), 0, IST)
    out = scheduler_tick(c0, parts, much_later, C)
    assert [t.code for t in out if t.machine == "CHALLENGE"] == ["C-T7"]  # one step per tick
    g = timers_after(out[-1], c0, C)
    out2 = scheduler_tick(g, parts, much_later, C)
    assert [t.code for t in out2] == ["P-T16", "P-T16", "C-T11"]  # X-3 in the same tick
    prov = timers_after(out2[-1], g, C)
    assert prov.dispute_window_ends_at == prov.provisional_at + timedelta(hours=72)
    assert scheduler_tick(prov, parts, prov.dispute_window_ends_at - timedelta(seconds=1), C) == []
    fin = scheduler_tick(prov, parts, prov.dispute_window_ends_at, C)
    assert [t.code for t in fin] == ["C-T13"] and timers_after(fin[0], prov, C).result_version == 1


def test_ac_sm_06_open_dispute_after_seven_days():
    prov_at = local(S + timedelta(days=20), 0, IST)
    c0 = ch(
        state="PROVISIONAL",
        provisional_at=prov_at,
        dispute_window_ends_at=prov_at + timedelta(hours=72),
        open_disputes=1,
    )
    assert scheduler_tick(c0, [], prov_at + timedelta(days=6), C) == []
    out = scheduler_tick(c0, [], prov_at + timedelta(days=7), C)
    assert [t.code for t in out] == ["C-T13"]
    assert resolve_at_window_end("OPEN") == "RESOLVED_EXPIRED"
    assert resolve_at_window_end("OWNER_RESPONDED") == "RESOLVED_KEPT_BY_OWNER"


def test_late_join_cutoff_and_expiry():
    assert late_join_cutoff(ch(duration_days=7), C) == local(S + timedelta(days=2), 0, IST)
    assert late_join_cutoff(ch(duration_days=14), C) == local(S + timedelta(days=4), 0, IST)
    assert late_join_cutoff(ch(duration_days=28), C) == local(S + timedelta(days=7), 0, IST)
    c0 = ch(state="ACTIVE", active_started_at=local(S, 0, IST))
    out = scheduler_tick(c0, [p("j", "JOINED"), p("a", "ACTIVE")], local(S + timedelta(days=4), 0, IST), C)
    assert [(t.code, t.subject_id) for t in out] == [("P-T9", "j")]


# ---------------------------------------------------------------- repeatable transitions (DATA_MODEL R-06)


def test_c_t12_and_c_t14_keys_carry_the_new_revision():
    prov_at = local(S + timedelta(days=20), 0, IST)
    prov = ch(state="PROVISIONAL", provisional_at=prov_at, dispute_window_ends_at=prov_at + timedelta(hours=72))
    t1 = dispute_removal(prov, prov_at + timedelta(hours=1))
    p1 = timers_after(t1, prov, C)
    t2 = dispute_removal(p1, prov_at + timedelta(hours=2))
    assert (t1.transition_key, t2.transition_key) == ("C-T12#1", "C-T12#2") and p1.state == "PROVISIONAL"
    with pytest.raises(EngineError) as e:
        dispute_removal(prov, prov_at + timedelta(hours=72))
    assert e.value.code == "dispute_window_closed"
    fin = ch(state="FINAL", result_version=1)
    c14 = platform_correction(fin, prov_at, "CONFIRMED_FRAUD")
    assert c14.transition_key == "C-T14#2" and timers_after(c14, fin, C).result_version == 2
    with pytest.raises(EngineError):
        platform_correction(prov, prov_at, "CONFIRMED_FRAUD")


# ---------------------------------------------------------------- commands


def test_ac_sm_04_cancel_window():
    started = local(S, 0, IST)
    c0 = ch(state="ACTIVE", active_started_at=started)
    assert cancel_by_creator(c0, [], started + timedelta(hours=23), C)[0].code == "C-T8"
    with pytest.raises(EngineError) as e:
        cancel_by_creator(c0, [], started + timedelta(hours=25), C)
    assert e.value.code == "cancel_window_closed"
    with pytest.raises(EngineError):
        cancel_by_creator(ch(state="GRACE"), [], started, C)


def test_ac_sm_05_rejoin_blocked_and_ac_sm_10_cancelled_is_not():
    now = local(S, 6, IST)
    with pytest.raises(EngineError) as e:
        accept(ch(), p("a", "LEFT", state_reason="USER_LEFT"), now, C)
    assert e.value.code == "rejoin_not_allowed"
    accept(ch(), p("a", "LEFT", state_reason="CHALLENGE_CANCELLED"), now, C)  # no error


def test_not_joinable_after_cutoff():
    c0 = ch(state="ACTIVE", active_started_at=local(S, 0, IST))
    with pytest.raises(EngineError) as e:
        accept(c0, None, local(S + timedelta(days=4), 0, IST), C)
    assert e.value.code == "not_joinable"
    with pytest.raises(EngineError):
        accept(replace(c0, late_join_allowed=False), None, local(S, 1, IST), C)


def test_ac_sm_07_target_locked_and_setup_windows():
    with pytest.raises(EngineError) as e:
        edit_setup(p("a", "ACTIVE"))
    assert e.value.code == "target_locked"
    assert edit_setup(p("a", "READY")).state == "JOINED"
    on_time = complete_setup(p("a", "JOINED"), ch(), S - timedelta(days=2))
    late = complete_setup(p("b", "JOINED"), ch(state="ACTIVE"), S + timedelta(days=1))  # AC-PGR-08
    assert (on_time.window_start_date, late.window_start_date) == (S, S + timedelta(days=2))


def test_ac_sm_08_09_pauses_and_limit():
    a = p("a", "ACTIVE", window_start_date=S)
    c0 = ch(state="ACTIVE")
    today = S + timedelta(days=3)
    for dates, counted, code in [
        ({today - timedelta(days=1)}, False, "retroactive_pause_not_allowed"),  # ADV-15
        ({today}, True, "pause_after_activity"),  # ADV-16
        ({S + timedelta(days=20)}, False, "pause_outside_window"),
        ({today + timedelta(days=i) for i in range(5)}, False, "pause_limit_exceeded"),  # ⌊0.3·14⌋ = 4
    ]:
        with pytest.raises(EngineError) as e:
            add_pauses(a, c0, dates, today, counted, C)
        assert e.value.code == code
    new = add_pauses(a, c0, {today, today + timedelta(days=1)}, today, False, C)
    a2 = replace(a, pauses=new)
    assert derived_state(a2, today) == "PAUSED" and derived_state(a2, today + timedelta(days=2)) == "ACTIVE"
    assert cancel_pause(a2, today + timedelta(days=1), today) == frozenset({today})
    with pytest.raises(EngineError):
        cancel_pause(a2, today, today)


def test_adv21_creator_cannot_remove_after_start():
    with pytest.raises(EngineError) as e:
        remove_by_creator(p("leader", "ACTIVE"), ch(state="ACTIVE"))
    assert e.value.code == "invalid_state"
    assert remove_by_creator(p("x", "READY"), ch()).to_state == "REMOVED"


def test_leave_step_back_and_c_t9():
    c0 = ch(state="ACTIVE")
    assert leave(p("a", "ACTIVE"), c0, health=True).to_state == "WITHDRAWN_HEALTH"
    with pytest.raises(EngineError):
        leave(p("a", "READY"), c0, health=True)
    with pytest.raises(EngineError) as e:
        leave(p("a", "FINISHED"), ch(state="PROVISIONAL"), health=False)
    assert e.value.code == "challenge_closed"
    gone = [p("a", "LEFT"), p("b", "WITHDRAWN_HEALTH")]
    assert cancels_for_no_participants(c0, gone, 0).code == "C-T9"
    assert cancels_for_no_participants(c0, gone, 30) is None  # R-CANC-4: run to the end


# ---------------------------------------------------------------- trust


def act(family, minutes, km, source="MANUAL", **kw):
    st = datetime(2026, 12, 8, 7, tzinfo=UTC)
    return ActivityFacts("x", family, source, st, st + timedelta(minutes=minutes), km, **kw)


def test_adv05_fake_run_held_and_adv09_device_same_rule():
    assert hold_rules(act("WALK_RUN", 20, 10), C) == ["P-1"]
    assert hold_rules(act("WALK_RUN", 20, 10, source="DEVICE:healthkit"), C) == ["P-1"]
    assert hold_rules(act("WALK_RUN", 50, 10), C) == []


def test_other_plausibility_rules():
    assert hold_rules(act("CYCLE", 60, 60), C) == ["P-2"]
    assert hold_rules(act("SWIM", 3, 0.5), C) == ["P-3"]
    assert hold_rules(act("STRENGTH_MOBILITY", 7 * 60, 0), C) == ["P-4"]
    assert steps_hold(60001, None, C) and not steps_hold(60000, 7000, C) and steps_hold(1000, 7501, C)


def test_p6_day_overlap_holds_manual_only():
    st = datetime(2026, 12, 8, 0, tzinfo=UTC)
    s = [
        ActivityFacts("m", "OTHER", "MANUAL", st, st + timedelta(hours=11)),
        ActivityFacts("d", "OTHER", "DEVICE:healthkit", st, st + timedelta(hours=10)),
    ]
    assert day_overlap_holds(s, C) == {"m"}


def test_adv28_late_sync_marker():
    st = datetime(2026, 12, 8, 7, tzinfo=UTC)
    late = ActivityFacts(
        "x", "WALK_RUN", "DEVICE:healthkit", st, st + timedelta(minutes=30), 5, first_seen_at=st + timedelta(days=5)
    )
    assert late_sync(late, C) and not late_sync(replace(late, first_seen_at=st + timedelta(hours=72)), C)
    assert not late_sync(replace(late, source="MANUAL"), C)


def test_attachment_after_two_confirmations():
    today = date(2026, 12, 20)
    assert attachment_required([today - timedelta(days=5)], today) is None
    assert attachment_required([today - timedelta(days=20), today - timedelta(days=2)], today) == today + timedelta(
        days=28
    )


def _dr(**kw):
    base = dict(
        flagger_participant_id="f",
        flagger_state="ACTIVE",
        owner_participant_id="o",
        owner_is_minor=False,
        challenge_state="ACTIVE",
        now=datetime(2026, 12, 10, tzinfo=UTC),
        dispute_window_ends_at=None,
        flags_by_flagger=0,
        flags_received_by_owner=0,
    )
    return DisputeRequest(**{**base, **kw})


def test_adv20_flag_limits_and_minor_protection():
    assert open_dispute(_dr(), C).route == "OPEN"
    with pytest.raises(EngineError) as e:
        open_dispute(_dr(flags_by_flagger=5), C)
    assert e.value.code == "flag_limit_reached"
    minor = open_dispute(_dr(owner_is_minor=True, flags_received_by_owner=3), C)
    assert minor.route == "MODERATION" and minor.hide_flagger_identity and not minor.notify_creator
    with pytest.raises(EngineError) as e:
        open_dispute(_dr(flagger_participant_id="o"), C)
    assert e.value.code == "cannot_flag_self"
    end = datetime(2026, 12, 10, tzinfo=UTC)
    with pytest.raises(EngineError) as e:
        open_dispute(_dr(challenge_state="PROVISIONAL", dispute_window_ends_at=end), C)
    assert e.value.code == "dispute_window_closed"
