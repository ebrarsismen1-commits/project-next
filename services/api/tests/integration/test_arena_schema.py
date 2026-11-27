"""Migration 0004: database-level invariants (DATA_MODEL §2) checked against real Postgres.

Setup rows are written as the migration owner; grant checks run as the app role (pn_app).
"""

import uuid
from datetime import UTC, date, datetime, timedelta

import pytest
from sqlalchemy import create_engine, text
from sqlalchemy.exc import DBAPIError

from project_next_api.core.db import session_scope
from tests.conftest import _sync_url


def _admin():
    return create_engine(_sync_url())


def _user(c, minor=False) -> uuid.UUID:
    uid = uuid.uuid4()
    birth = date.today().replace(day=1) - timedelta(days=365 * (17 if minor else 30))
    c.execute(
        text("insert into identity.users (id, birth_year_month, data_region) values (:i, :b, 'TR')"),
        {"i": uid, "b": birth.replace(day=1)},
    )
    return uid


def _challenge(c, creator, state="DRAFT", start=None) -> uuid.UUID:
    cid = uuid.uuid4()
    start = start or date.today() + timedelta(days=1)
    c.execute(
        text(
            "insert into arena.challenges (id, crew_id, name, template_id, template_version, rule_version,"
            " scoring_version, mode, state, start_date, duration_days, end_date, reference_tz, max_participants,"
            " created_by) values (:i, :crew, 'Test race', 'pgr.move_your_way', '1.0.0', 'rules-1.1.0', 'sv-1.0.0',"
            " 'PERSONAL_GOAL_RACE', :s, :d, 14, :e, 'Europe/Istanbul', 10, :u)"
        ),
        {"i": cid, "crew": uuid.uuid4(), "s": state, "d": start, "e": start + timedelta(days=13), "u": creator},
    )
    return cid


def _participant(c, cid, uid, minor=False, **cols) -> uuid.UUID:
    pid = uuid.uuid4()
    base = {"id": pid, "challenge_id": cid, "user_id": uid, "state": "JOINED", "is_minor_at_join": minor, **cols}
    names = ", ".join(base)
    vals = ", ".join(f":{k}" for k in base)
    c.execute(text(f"insert into arena.participants ({names}) values ({vals})"), base)
    return pid


def _raises(c, stmt, params=None, match=None):
    with pytest.raises(DBAPIError, match=match):
        with c.begin_nested():
            c.execute(text(stmt), params or {})


def test_templates_seeded_per_rules_catalogue():
    with _admin().begin() as c:
        rows = dict(c.execute(text("select template_id, durations from arena.templates")).all())
    assert rows == {
        "pgr.move_your_way": [7, 14, 21, 28],
        "pgr.minutes_only": [7, 14, 21, 28],
        "cons.active_days": [14, 21, 28, 42],
        "crew.active_days_together": [14, 21, 28],
        "crew.minutes_together": [7, 14, 21, 28],
    }


def test_duration_and_end_date_check_r05():
    with _admin().begin() as c:
        u = _user(c)
        _raises(
            c,
            "insert into arena.challenges (id, crew_id, name, template_id, template_version, rule_version,"
            " scoring_version, mode, state, start_date, duration_days, end_date, reference_tz, max_participants,"
            " created_by) values (gen_random_uuid(), gen_random_uuid(), 'Short', 'pgr.move_your_way', '1.0.0',"
            " 'r', 'sv-1.0.0', 'PERSONAL_GOAL_RACE', 'DRAFT', current_date, 6, current_date + 5, 'UTC', 10, :u)",
            {"u": u},
            match="check",
        )


def test_inv01_pinned_versions_immutable_after_scheduled():
    with _admin().begin() as c:
        u = _user(c)
        draft = _challenge(c, u)
        c.execute(
            text("update arena.challenges set duration_days = 21, end_date = start_date + 20 where id = :i"),
            {"i": draft},
        )  # DRAFT: editable
        sched = _challenge(c, u, state="SCHEDULED")
        _raises(c, "update arena.challenges set rule_version = 'x' where id = :i", {"i": sched}, match="INV-01")


def test_inv02_inputs_immutable_after_lock():
    with _admin().begin() as c:
        u = _user(c)
        cid = _challenge(c, u, state="ACTIVE")
        pid = _participant(
            c, cid, u, metric="ACTIVE_MINUTES", planned_active_days=4, par_value=150, target_locked_at=date.today()
        )
        _raises(c, "update arena.participants set par_value = 90 where id = :i", {"i": pid}, match="INV-02")
        c.execute(text("update arena.participants set state = 'PAUSED' where id = :i"), {"i": pid})  # state may move


def test_inv03_one_row_per_challenge_and_user():
    with _admin().begin() as c:
        u = _user(c)
        cid = _challenge(c, u)
        _participant(c, cid, u)
        with pytest.raises(DBAPIError, match="unique"):
            with c.begin_nested():
                _participant(c, cid, u)


def test_inv04_paused_day_counts_nothing():
    with _admin().begin() as c:
        u = _user(c)
        pid = _participant(c, _challenge(c, u), u)
        _raises(
            c,
            "insert into arena.daily_credits (participant_id, challenge_day, local_date, counted_amount, is_paused,"
            " scoring_version, input_hash) values (:p, 1, current_date, 30, true, 'sv-1.0.0', 'h')",
            {"p": pid},
            match="check",
        )


def test_inv05_completion_never_above_one():
    with _admin().begin() as c:
        u = _user(c)
        cid = _challenge(c, u)
        pid = _participant(c, cid, u)
        _raises(
            c,
            "insert into arena.results (challenge_id, result_kind, revision, participant_id, completion, rankable,"
            " outcome) values (:c, 'PROVISIONAL', 1, :p, 1.1, true, 'FINISHED')",
            {"c": cid, "p": pid},
            match="check",
        )


def test_inv06_transition_key_unique():
    with _admin().begin() as c:
        u = _user(c)
        cid = _challenge(c, u)
        ins = (
            "insert into arena.challenge_events (id, challenge_id, transition, transition_key, from_state,"
            " to_state, actor_type) values (gen_random_uuid(), :c, 'C-T4', 'C-T4', 'SCHEDULED', 'ACTIVE',"
            " 'SCHEDULER')"
        )
        c.execute(text(ins), {"c": cid})
        _raises(c, ins, {"c": cid}, match="unique")


def test_inv09_minor_sharing_flags_locked_off():
    with _admin().begin() as c:
        u = _user(c, minor=True)
        cid = _challenge(c, u)
        with pytest.raises(DBAPIError, match="check"):
            with c.begin_nested():
                _participant(c, cid, u, minor=True, share_activity_list=True)


def test_inv15_steps_needs_declared_source():
    with _admin().begin() as c:
        u = _user(c)
        with pytest.raises(DBAPIError, match="check"):
            with c.begin_nested():
                _participant(c, _challenge(c, u), u, metric="STEPS")


def test_rmin3_minor_weekly_target_at_most_five():
    with _admin().begin() as c:
        u = _user(c, minor=True)
        pid = _participant(c, _challenge(c, u), u, minor=True)
        _raises(
            c,
            "insert into arena.qualifying_rules (participant_id, metric, threshold, weekly_target_days)"
            " values (:p, 'ACTIVE_MINUTES', 20, 6)",
            {"p": pid},
            match="R-MIN-3",
        )


def test_participant_metric_never_nutrition_or_body():
    with _admin().begin() as c:
        u = _user(c)
        with pytest.raises(DBAPIError, match="check"):
            with c.begin_nested():
                _participant(c, _challenge(c, u), u, metric="CALORIES_CONSUMED")


async def test_inv08_insert_only_tables_for_app_role():
    with _admin().begin() as c:
        u = _user(c)
        cid = _challenge(c, u)
        c.execute(
            text(
                "insert into arena.challenge_events (id, challenge_id, transition, transition_key, to_state,"
                " actor_type) values (gen_random_uuid(), :c, 'C-T1', 'C-T1', 'DRAFT', 'USER')"
            ),
            {"c": cid},
        )
    async with session_scope() as s:
        for table, col in (
            ("arena.challenge_events", "reason"),
            ("arena.engine_audit", "decision"),
            ("arena.results", "reason_code"),
            ("arena.challenge_results", "reason_code"),
        ):
            for stmt in (f"update {table} set {col} = 'x'", f"delete from {table}"):
                with pytest.raises(Exception, match="permission denied"):
                    async with s.begin_nested():
                        await s.execute(text(stmt))


def test_no_chat_or_message_tables_r022():
    with _admin().begin() as c:
        names = [
            r[0]
            for r in c.execute(
                text(
                    "select table_schema || '.' || table_name from information_schema.tables"
                    " where table_schema in ('social','arena','moderation')"
                )
            )
        ]
    assert not [n for n in names if any(w in n for w in ("message", "chat", "comment", "post"))]


async def test_app_role_cannot_write_templates():
    async with session_scope() as s:
        with pytest.raises(Exception, match="permission denied"):
            async with s.begin_nested():
                await s.execute(text("update arena.templates set active = false"))


# ---- 0005: C's re-check M-1…M-6 (PHASE4_ENGINE §5) ----------------------------------------


def test_m1_out_of_window_rows_may_have_no_challenge_day():
    with _admin().begin() as c:
        u = _user(c)
        cid = _challenge(c, u)
        pid = _participant(c, cid, u)
        ins = (
            "insert into arena.contributions (id, challenge_id, participant_id, record_type, activity_id,"
            " challenge_day, amount, status, rule_version, input_hash) values (gen_random_uuid(), :c, :p, 'ACTIVITY',"
            " gen_random_uuid(), null, 30, :s, 'rules-1.1.0', :h)"
        )
        c.execute(text(ins), {"c": cid, "p": pid, "s": "OUT_OF_WINDOW", "h": "a"})
        _raises(c, ins, {"c": cid, "p": pid, "s": "COUNTED", "h": "b"}, match="check")


def test_m2_window_and_par_trace_locked_after_lock():
    with _admin().begin() as c:
        u = _user(c)
        pid = _participant(
            c,
            _challenge(c, u, state="ACTIVE"),
            u,
            metric="ACTIVE_MINUTES",
            planned_active_days=4,
            par_value=150,
            window_start_date=date.today(),
            target_locked_at=date.today(),
        )
        for col, val in (
            ("window_start_date", date.today() + timedelta(days=1)),
            ("window_days", 3),
            ("starter_level", "X"),
            ("d1_flagged", True),
            ("band_applied", True),
            ("bound_clamped", True),
            ("par_inputs", '{"base": "1"}'),
            ("par_input_hash", "h"),
            ("par_scoring_version", "sv-x"),
            ("comeback_declared_at", date.today()),
        ):
            _raises(
                c,
                f"update arena.participants set {col} = cast(:v as {'jsonb' if col == 'par_inputs' else 'text'})"
                + (
                    "::"
                    + {
                        "window_start_date": "date",
                        "window_days": "smallint",
                        "d1_flagged": "boolean",
                        "band_applied": "boolean",
                        "bound_clamped": "boolean",
                        "comeback_declared_at": "timestamptz",
                    }.get(col, "text")
                    if col != "par_inputs"
                    else ""
                )
                + " where id = :i",
                {"v": str(val), "i": pid},
                match="INV-02",
            )


def test_m3_qualifying_rule_delete_and_insert_blocked_after_lock():
    with _admin().begin() as c:
        u = _user(c)
        pid = _participant(c, _challenge(c, u), u)
        c.execute(
            text(
                "insert into arena.qualifying_rules (participant_id, metric, threshold, weekly_target_days)"
                " values (:p, 'ACTIVE_MINUTES', 20, 3)"
            ),
            {"p": pid},
        )
        c.execute(text("update arena.participants set target_locked_at = now() where id = :p"), {"p": pid})
        _raises(c, "delete from arena.qualifying_rules where participant_id = :p", {"p": pid}, match="INV-02")


async def test_m4_pauses_cannot_be_deleted_or_cancelled_retroactively():
    today = datetime.now(UTC).date()  # the participant is in UTC; machine-local date breaks 00:00–03:00 +03
    with _admin().begin() as c:
        u = _user(c)
        pid = _participant(c, _challenge(c, u, state="ACTIVE"), u, timezone="UTC")
        for d in (today, today + timedelta(days=2)):
            c.execute(
                text("insert into arena.participant_pauses (participant_id, local_date) values (:p, :d)"),
                {"p": pid, "d": d},
            )
        # yesterday's row exists from before (owner bypass of the trigger), as if paused back then
        c.execute(text("alter table arena.participant_pauses disable trigger participant_pauses_guard"))
        c.execute(
            text("insert into arena.participant_pauses (participant_id, local_date) values (:p, :d)"),
            {"p": pid, "d": today - timedelta(days=1)},
        )
        c.execute(text("alter table arena.participant_pauses enable trigger participant_pauses_guard"))
        # C's 0005 re-check: no retroactive insert, no moving a future pause into the past
        _raises(
            c,
            "insert into arena.participant_pauses (participant_id, local_date) values (:p, :d)",
            {"p": pid, "d": today - timedelta(days=2)},
            match="R-PAUSE-1",
        )
        _raises(
            c,
            "update arena.participant_pauses set local_date = :n where participant_id = :p and local_date = :d",
            {"p": pid, "d": today + timedelta(days=2), "n": today - timedelta(days=1)},
            match="R-PAUSE-1",
        )
        upd = "update arena.participant_pauses set cancelled_at = now() where participant_id = :p and local_date = :d"
        _raises(c, upd, {"p": pid, "d": today - timedelta(days=1)}, match="R-PAUSE-1")
        _raises(c, upd, {"p": pid, "d": today}, match="R-PAUSE-1")
        c.execute(text(upd), {"p": pid, "d": today + timedelta(days=2)})  # future: allowed
    async with session_scope() as s:
        with pytest.raises(Exception, match="permission denied"):
            async with s.begin_nested():
                await s.execute(text("delete from arena.participant_pauses"))


def test_m6_outcome_values_and_pledge_bounds():
    with _admin().begin() as c:
        u = _user(c)
        cid = _challenge(c, u)
        pid = _participant(c, cid, u)
        _raises(
            c,
            "insert into arena.results (challenge_id, result_kind, revision, participant_id, completion, rankable,"
            " outcome) values (:c, 'PROVISIONAL', 0, :p, 0.5, true, 'LOSER')",
            {"c": cid, "p": pid},
            match="check",
        )
        _raises(
            c,
            "update arena.challenges set mode='CREW_GOAL', crew_metric='QUALIFYING_DAYS', pledge_per_week=7"
            " where id = :c",
            {"c": cid},
            match="check",
        )
