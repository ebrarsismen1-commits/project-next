"""Arena service (E): persistence, recompute, scheduler and results around C's pure engine.

Rules are never decided here: every decision calls `engine.*` with the challenge's pinned
constants (R-VER-1). This module only loads rows, persists what the engine returns, and keeps
the lock order challenge row → participant rows → per-user locks (DATA_MODEL §2, X-5).

Nutrition never enters this module: no fuel table is read (D-017, INV-10).
"""

from __future__ import annotations

import hashlib
import json
import uuid
from dataclasses import replace
from datetime import UTC, date, datetime, timedelta
from decimal import Decimal
from zoneinfo import ZoneInfo

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.errors import ApiError
from project_next_api.modules.arena.engine import caps, par, scoring, trust
from project_next_api.modules.arena.engine import state_machine as sm
from project_next_api.modules.arena.engine.constants import EngineConstants
from project_next_api.modules.arena.engine.errors import EngineError

ARENA_SCORING_VERSION = "sv-1.1.0"
RULES_VERSION = "rules-1.1.0"
NON_TERMINAL = ("JOINED", "READY", "ACTIVE", "PAUSED")
IN_RESULTS = ("ACTIVE", "PAUSED", "FINISHED", "WITHDRAWN_HEALTH")
HISTORY_DAYS = 180  # DATA_MODEL §1.3 (3): best 4-week median in 180 days
METRIC_UNIT = {
    "ACTIVE_MINUTES": "min",
    "SESSIONS": "sessions",
    "STEPS": "steps",
    "DISTANCE_WALK_RUN": "km",
    "DISTANCE_CYCLE": "km",
    "DISTANCE_SWIM": "km",
    "QUALIFYING_DAYS": "days",
}
CODE_TO_HTTP = {
    "not_found": 404,
    "not_creator": 403,
    "not_owner": 403,
    "not_flagger": 403,
    "minor_create_not_allowed": 403,
    "not_eligible": 403,
    "sharing_not_allowed_for_minor": 403,
    "not_joinable": 410,
    "flag_limit_reached": 429,
    "invalid_state": 409,
    "challenge_closed": 409,
    "crew_challenge_limit": 409,
    "concurrent_challenge_limit": 409,
    "cancel_window_closed": 409,
    "challenge_full": 409,
    "rejoin_not_allowed": 409,
    "comeback_not_available": 409,
    "target_locked": 409,
    "pause_after_activity": 409,
    "dispute_window_closed": 409,
    "appeal_exists": 409,
}


def engine_error(e: EngineError) -> ApiError:
    """Engine codes are already API codes (API_CONTRACT §3)."""
    return ApiError(CODE_TO_HTTP.get(e.code, 422), e.code, e.code.replace("_", " ").capitalize(), e.detail or None)


def now_utc() -> datetime:
    return datetime.now(UTC)


def local_today(tz: str, now: datetime | None = None) -> date:
    return (now or now_utc()).astimezone(ZoneInfo(tz)).date()


def _hash(*parts) -> str:
    return hashlib.sha256(json.dumps(parts, default=str, sort_keys=True).encode()).hexdigest()[:32]


def _dec(v) -> Decimal | None:
    return None if v is None else Decimal(str(v))


# ------------------------------------------------------------------ constants

_CONSTS: dict[str, EngineConstants] = {}


async def consts(s: AsyncSession, version: str) -> EngineConstants:
    if version not in _CONSTS:  # released rows are immutable (R-16), so caching is safe
        row = (
            await s.execute(
                text("select constants from arena.scoring_versions where scoring_version=:v"), {"v": version}
            )
        ).one()
        _CONSTS[version] = EngineConstants.from_registry(dict(row.constants))
    return _CONSTS[version]


# ------------------------------------------------------------------ loading


async def challenge_row(s: AsyncSession, cid, *, lock: bool = False):
    row = (
        await s.execute(
            text("select * from arena.challenges where id=:i" + (" for update" if lock else "")), {"i": str(cid)}
        )
    ).one_or_none()
    if row is None:
        raise ApiError(404, "not_found", "Not found")
    return row


async def participant_rows(s: AsyncSession, cid, *, lock: bool = False):
    q = "select * from arena.participants where challenge_id=:c order by id" + (" for update" if lock else "")
    return list((await s.execute(text(q), {"c": str(cid)})).all())


async def pauses_of(s: AsyncSession, pid) -> frozenset[date]:
    rows = await s.execute(
        text("select local_date from arena.participant_pauses where participant_id=:p and cancelled_at is null"),
        {"p": pid},
    )
    return frozenset(r[0] for r in rows)


async def open_dispute_count(s: AsyncSession, cid) -> int:
    return (
        await s.execute(
            text("select count(*) from arena.disputes where challenge_id=:c and state in ('OPEN','OWNER_RESPONDED')"),
            {"c": str(cid)},
        )
    ).scalar()


async def engine_challenge(s: AsyncSession, row) -> sm.Challenge:
    return sm.Challenge(
        id=str(row.id),
        state=row.state,
        mode=row.mode,
        start_date=row.start_date,
        duration_days=row.duration_days,
        reference_tz=row.reference_tz,
        late_join_allowed=row.late_join_allowed,
        active_started_at=row.active_started_at,
        grace_ends_at=row.grace_ends_at,
        provisional_at=row.provisional_at,
        dispute_window_ends_at=row.dispute_window_ends_at,
        open_disputes=await open_dispute_count(s, row.id),
        provisional_revision=row.provisional_revision,
        result_version=row.result_version,
    )


async def engine_participant(s: AsyncSession, row) -> sm.Participant:
    return sm.Participant(
        id=str(row.id),
        state=row.state,
        ptz=row.timezone or "UTC",
        window_start_date=row.window_start_date,
        state_reason=row.state_reason,
        pauses=await pauses_of(s, row.id),
    )


# ------------------------------------------------------------------ transitions


async def audit(
    s: AsyncSession,
    cid,
    event: str,
    actor_type: str,
    *,
    object_type=None,
    object_id=None,
    rule_id=None,
    decision=None,
    actor=None,
) -> None:
    """Hashes and decisions only, never values or notes (ANTI_CHEAT Part 7, ADV-26)."""
    await s.execute(
        text(
            "insert into arena.engine_audit (id, challenge_id, event, actor_type, actor_ref, object_type, object_id,"
            " rule_id, rule_version, decision) values (:i,:c,:e,:a,:r,:ot,:oi,:ri,:rv,:d)"
        ),
        {
            "i": uuid.uuid7(),
            "c": str(cid) if cid else None,
            "e": event,
            "a": actor_type,
            "r": hashlib.sha256(f"actor:{actor}".encode()).hexdigest()[:24] if actor else None,
            "ot": object_type,
            "oi": str(object_id) if object_id else None,
            "ri": rule_id,
            "rv": RULES_VERSION,
            "d": decision,
        },
    )


async def apply(s: AsyncSession, cid, transitions: list[sm.Transition], actor_type: str, now: datetime) -> list[str]:
    """Persist engine transitions. The unique (challenge_id, transition_key) makes a replay a no-op (INV-06)."""
    applied: list[str] = []
    for t in transitions:
        ins = await s.execute(
            text(
                "insert into arena.challenge_events (id, challenge_id, transition, transition_key, from_state,"
                " to_state, reason, actor_type, occurred_at) values (:i,:c,:t,:k,:f,:to,:r,:a,:at)"
                " on conflict (challenge_id, transition_key) do nothing"
            ),
            {
                "i": uuid.uuid7(),
                "c": str(cid),
                "t": t.code,
                "k": t.transition_key,
                "f": t.from_state,
                "to": t.to_state,
                "r": t.reason,
                "a": actor_type,
                "at": t.occurred_at or now,
            },
        )
        if ins.rowcount == 0:
            continue
        applied.append(t.code)
        if t.machine == "PARTICIPANT":
            sets = "state=:st, state_reason=coalesce(:r, state_reason), updated_at=now()"
            if t.code == "P-T8":
                sets += ", target_locked_at=:at"  # R-LOCK-1
            await s.execute(
                text(f"update arena.participants set {sets} where id=:p"),
                {"st": t.to_state, "r": t.reason, "p": t.subject_id, "at": t.occurred_at or now},
            )
            if t.to_state in ("LEFT", "WITHDRAWN_HEALTH", "REMOVED"):
                # CON-04: a pause that raced a leave never stays in effect for someone who left
                await s.execute(
                    text(
                        "update arena.participant_pauses pp set cancelled_at = now() from arena.participants p"
                        " where pp.participant_id = p.id and p.id = :p and pp.cancelled_at is null"
                        " and pp.local_date > (now() at time zone coalesce(p.timezone, 'UTC'))::date"
                    ),
                    {"p": t.subject_id},
                )
            continue
        row = await challenge_row(s, cid)
        ch = sm.timers_after(t, await engine_challenge(s, row), await consts(s, row.scoring_version))
        await s.execute(
            text(
                "update arena.challenges set state=:st, cancel_reason=coalesce(:cr, cancel_reason),"
                " active_started_at=:a, grace_ends_at=:g, provisional_at=:p, dispute_window_ends_at=:d,"
                " provisional_revision=:pr, result_version=:rv, version=version+1, updated_at=now() where id=:i"
            ),
            {
                "st": ch.state,
                "cr": t.reason if t.to_state == "CANCELLED" else None,
                "a": ch.active_started_at,
                "g": ch.grace_ends_at,
                "p": ch.provisional_at,
                "d": ch.dispute_window_ends_at,
                "pr": ch.provisional_revision,
                "rv": ch.result_version,
                "i": str(cid),
            },
        )
        if t.code in ("C-T11", "C-T12"):
            await compute_results(s, cid, "PROVISIONAL", now)
        if t.code == "C-T13":
            await finalise(s, cid)
        if t.to_state == "CANCELLED":
            await s.execute(
                text(
                    "update social.invitations set status='REVOKED', responded_at=now()"
                    " where kind='CHALLENGE' and challenge_id=:c and status='PENDING'"
                ),
                {"c": str(cid)},
            )
    return applied


# ------------------------------------------------------------------ history & records


async def first_data_date(s: AsyncSession, user_id, tz: str) -> date | None:
    r = (
        await s.execute(
            text(
                "select least((select min(started_at) from track.activities where user_id=:u and deleted_at is null),"
                " (select min(started_at) from track.step_samples where user_id=:u))"
            ),
            {"u": user_id},
        )
    ).scalar()
    return r.astimezone(ZoneInfo(tz)).date() if r else None


async def daily_totals(
    s: AsyncSession, user_id, metric: str, tz: str, start: date, end: date, step_source: str | None = None
) -> dict[date, float]:
    """Per-PTZ-day totals in the metric's unit, from non-merged, non-deleted track records."""
    out: dict[date, float] = {}
    if metric == "STEPS":
        rows = await s.execute(
            text(
                "select local_date, max(steps_union) n from track.daily_steps where user_id=:u"
                " and local_date between :a and :b and (cast(:k as text) is null or source_device_key=:k)"
                " group by local_date"
            ),
            {"u": user_id, "a": start, "b": end, "k": step_source},
        )
        return {r.local_date: float(r.n) for r in rows}
    t0 = datetime.combine(start, datetime.min.time(), ZoneInfo(tz))
    t1 = datetime.combine(end + timedelta(days=1), datetime.min.time(), ZoneInfo(tz))
    rows = await s.execute(
        text(
            "select started_at, duration_s, distance_m, activity_family from track.activities where user_id=:u"
            " and deleted_at is null and merged_into_id is null and started_at >= :a and started_at < :b"
        ),
        {"u": user_id, "a": t0, "b": t1},
    )
    fam = scoring.METRIC_FAMILY.get(metric)
    for r in rows:
        d = scoring.attribute_date(r.started_at, tz)
        if metric == "ACTIVE_MINUTES":
            v = r.duration_s / 60
        elif metric == "SESSIONS":
            v = 1.0 if r.duration_s >= 600 else 0.0
        elif fam:
            v = float(r.distance_m or 0) / 1000 if r.activity_family == fam else 0.0
        else:
            v = 0.0
        out[d] = out.get(d, 0.0) + v
    return out


async def history(s: AsyncSession, user_id, metric: str, tz: str, join_date: date, step_source=None) -> par.History:
    start = join_date - timedelta(days=HISTORY_DAYS)
    daily = await daily_totals(s, user_id, metric, tz, start, join_date - timedelta(days=1), step_source)
    return par.History(daily=daily, first_data_date=await first_data_date(s, user_id, tz))


def _facts(r) -> trust.ActivityFacts:
    return trust.ActivityFacts(
        id=str(r.id),
        family=r.activity_family,
        source=r.source,
        started_at=r.started_at,
        ended_at=r.ended_at,
        distance_km=float(r.distance_m or 0) / 1000,
        first_seen_at=r.first_seen_at,
    )


async def _records(s: AsyncSession, p, metric: str, w: scoring.Window, c: EngineConstants) -> list[scoring.Record]:
    """Track records attributed to PTZ days of the window (one day of margin either side)."""
    tz = p.timezone or "UTC"
    a = w.start_date - timedelta(days=1)
    b = w.start_date + timedelta(days=w.days)
    if metric == "STEPS":
        totals = await daily_totals(s, p.user_id, "STEPS", tz, a, b, p.declared_step_source)
        ids = {d: f"{p.declared_step_source}:{d}" for d in totals}
        held = await _held_ids(s, p.user_id, list(ids.values()))
        return [scoring.Record(id=ids[d], local_date=d, steps=int(n), held=ids[d] in held) for d, n in totals.items()]
    t0 = datetime.combine(a, datetime.min.time(), ZoneInfo(tz))
    t1 = datetime.combine(b + timedelta(days=1), datetime.min.time(), ZoneInfo(tz))
    rows = list(
        (
            await s.execute(
                text(
                    "select id, activity_family, source, started_at, ended_at, duration_s, distance_m, merged_into_id,"
                    " overlap_flags, first_seen_at from track.activities where user_id=:u and deleted_at is null"
                    " and started_at >= :a and started_at < :b"
                ),
                {"u": p.user_id, "a": t0, "b": t1},
            )
        ).all()
    )
    await _open_holds(s, p, rows, c)
    ids = [str(r.id) for r in rows]
    held = await _held_ids(s, p.user_id, ids)
    confirmed = await _confirmed_ids(s, p.user_id, ids)
    # O-6: the shorter of two overlapping different-family sessions adds no ACTIVE_MINUTES
    flagged = [r for r in rows if "OVERLAP_DIFFERENT_TYPE" in (r.overlap_flags or []) and r.merged_into_id is None]
    out = []
    for r in rows:
        shorter = r in flagged and any(
            o.id != r.id
            and o.started_at < r.ended_at
            and r.started_at < o.ended_at
            and (o.duration_s, str(o.id)) > (r.duration_s, str(r.id))
            for o in flagged
        )
        markers = []
        if str(r.id) in confirmed:
            markers.append(trust.SELF_CONFIRMED)
        if trust.late_sync(_facts(r), c):
            markers.append(trust.LATE_SYNC)
        out.append(
            scoring.Record(
                id=str(r.id),
                local_date=scoring.attribute_date(r.started_at, tz),
                family=r.activity_family,
                minutes=r.duration_s / 60,
                distance_km=float(r.distance_m or 0) / 1000,
                merged=r.merged_into_id is not None,
                held=str(r.id) in held,
                o6_shorter=shorter,
                markers=tuple(markers),
            )
        )
    return out


async def _open_holds(s: AsyncSession, p, rows, c: EngineConstants) -> None:
    """P-1…P-4 per session and P-6 per day (ANTI_CHEAT Part 4). One hold per record and rule."""
    by_day: dict[date, list] = {}
    for r in rows:
        if r.merged_into_id is not None:
            continue
        by_day.setdefault(scoring.attribute_date(r.started_at, p.timezone or "UTC"), []).append(_facts(r))
        for rule in trust.hold_rules(_facts(r), c):
            await _insert_hold(s, p.user_id, str(r.id), rule)
    for day in by_day.values():
        for rid in trust.day_overlap_holds(day, c):
            await _insert_hold(s, p.user_id, rid, "P-6")


async def active_ptz(s: AsyncSession, user_id) -> str | None:
    """The participant timezone of the user's earliest-joined running participation, if any (D-073: the
    manual-entry limit day follows the PTZ inside a challenge)."""
    return (
        await s.execute(
            text(
                "select p.timezone from arena.participants p where p.user_id=:u and p.timezone is not null"
                " and p.state in ('ACTIVE','PAUSED') order by p.joined_at limit 1"
            ),
            {"u": user_id},
        )
    ).scalar()


async def on_activity_deleted(s: AsyncSession, activity_id) -> None:
    """ANTI_CHEAT Part 4: deleting is one of the owner's ways to resolve a hold. Open holds end as DELETED; a
    confirmed hold stays confirmed (it counts toward the attachment rule)."""
    await s.execute(
        text(
            "update arena.activity_holds set state='DELETED', resolved_at=now()"
            " where record_type='ACTIVITY' and record_id=:r and state='OPEN'"
        ),
        {"r": str(activity_id)},
    )


async def on_activity_edited(s: AsyncSession, activity_id) -> None:
    """ANTI_CHEAT Part 4/5: an edited activity is re-evaluated. Its open holds end as EDITED and the next pass
    applies P-1…P-6 to the new version. A hold the owner already confirmed stays confirmed (it counts toward
    the attachment rule)."""
    await s.execute(
        text(
            "update arena.activity_holds set state='EDITED', resolved_at=now()"
            " where record_type='ACTIVITY' and record_id=:r and state='OPEN'"
        ),
        {"r": str(activity_id)},
    )


async def _insert_hold(s: AsyncSession, user_id, record_id: str, rule: str) -> None:
    exists = (
        await s.execute(
            text(
                "select 1 from arena.activity_holds where record_type='ACTIVITY' and record_id=:r and rule=:ru"
                " and state <> 'EDITED'"
            ),
            {"r": record_id, "ru": rule},
        )
    ).first()
    if exists:
        return  # a resolved hold is not re-opened for the same record, unless the record was edited since
    await s.execute(
        text(
            "insert into arena.activity_holds (id, record_type, record_id, user_id, rule, rule_version)"
            " values (:i, 'ACTIVITY', :r, :u, :ru, :rv)"
        ),
        {"i": uuid.uuid7(), "r": record_id, "u": user_id, "ru": rule, "rv": RULES_VERSION},
    )


async def _held_ids(s: AsyncSession, user_id, ids: list[str]) -> set[str]:
    if not ids:
        return set()
    rows = await s.execute(
        text("select record_id from arena.activity_holds where user_id=:u and state='OPEN' and record_id = any(:ids)"),
        {"u": user_id, "ids": ids},
    )
    return {r[0] for r in rows}


async def _confirmed_ids(s: AsyncSession, user_id, ids: list[str]) -> set[str]:
    if not ids:
        return set()
    rows = await s.execute(
        text(
            "select record_id from arena.activity_holds where user_id=:u and state='CONFIRMED_BY_OWNER'"
            " and record_id = any(:ids)"
        ),
        {"u": user_id, "ids": ids},
    )
    return {r[0] for r in rows}


# ------------------------------------------------------------------ windows & recompute


def window_of(p, ch_row, pauses: frozenset[date], end_before: date | None = None) -> scoring.Window:
    start = p.window_start_date or ch_row.start_date
    return scoring.Window(
        start_date=start, days=(ch_row.end_date - start).days + 1, pauses=pauses, end_before=end_before
    )


async def qualifying_rule(s: AsyncSession, pid):
    return (
        await s.execute(text("select * from arena.qualifying_rules where participant_id=:p"), {"p": pid})
    ).one_or_none()


async def _end_before(s: AsyncSession, p) -> date | None:
    """Crew Goal: a member who left / stepped back / was removed stops counting from that PTZ day (R-CREW-2)."""
    if p.state not in ("LEFT", "WITHDRAWN_HEALTH", "REMOVED"):
        return None
    at = (
        await s.execute(
            text(
                "select occurred_at from arena.challenge_events where challenge_id=:c and transition_key like :k"
                " order by occurred_at desc limit 1"
            ),
            {"c": p.challenge_id, "k": f"%:{p.id}"},
        )
    ).scalar()
    return scoring.attribute_date(at or p.updated_at, p.timezone or "UTC")


async def _removed_in_dispute(s: AsyncSession, pid) -> set[str]:
    rows = await s.execute(
        text(
            "select target_ref from arena.disputes where owner_participant_id=:p and target_type='CONTRIBUTION'"
            " and state='RESOLVED_WITHDRAWN_BY_OWNER'"
        ),
        {"p": pid},
    )
    return {r[0] for r in rows}


async def recompute(s: AsyncSession, ch_row, p, c: EngineConstants) -> list[scoring.DailyCredit]:
    """Replace a participant's non-frozen contribution and credit rows (R-11, INV-16, INV-17)."""
    if p.metric is None or p.window_start_date is None:
        return []
    # CON-01: concurrent recomputes of one participant serialise here (lock order: challenge → participant).
    await s.execute(text("select 1 from arena.participants where id=:p for update"), {"p": p.id})
    pauses = await pauses_of(s, p.id)
    end_before = await _end_before(s, p) if ch_row.mode == "CREW_GOAL" else None
    w = window_of(p, ch_row, pauses, end_before)
    rule = await qualifying_rule(s, p.id)
    unit = rule.metric if (p.metric == "QUALIFYING_DAYS" and rule) else p.metric
    records = await _records(s, p, unit, w, c)
    rows = scoring.classify(unit, records, w, c)
    removed = await _removed_in_dispute(s, p.id)
    if removed:  # R-DISP-5: a removal in the dispute window takes the record out before credits
        rows = [replace(r, status="REMOVED_IN_DISPUTE") if r.record_id in removed else r for r in rows]
    cap = _dec(p.cap_day) if ch_row.mode == "PERSONAL_GOAL_RACE" else None
    threshold = _dec(rule.threshold) if rule is not None else None
    credits = scoring.daily_credits(rows, w, cap, threshold)
    frozen = [
        r[0]
        for r in await s.execute(
            text("select challenge_day from arena.daily_credits where participant_id=:p and frozen_at is not null"),
            {"p": p.id},
        )
    ]
    await s.execute(
        text(
            "delete from arena.contributions where participant_id=:p"
            " and (challenge_day is null or not (challenge_day = any(:f)))"
        ),
        {"p": p.id, "f": frozen},
    )
    await s.execute(text("delete from arena.daily_credits where participant_id=:p and frozen_at is null"), {"p": p.id})
    is_steps = unit == "STEPS"
    for r in rows:
        if r.challenge_day is not None and r.challenge_day in frozen:
            continue
        await s.execute(
            text(
                "insert into arena.contributions (id, challenge_id, participant_id, record_type, activity_id,"
                " steps_day, challenge_day, amount, status, markers, rule_version, input_hash)"
                " values (:i,:c,:p,:rt,:a,:sd,:d,:am,:st,:m,:rv,:h) on conflict do nothing"
            ),
            {
                "i": uuid.uuid7(),
                "c": ch_row.id,
                "p": p.id,
                "rt": "STEPS_DAY" if is_steps else "ACTIVITY",
                "a": None if is_steps else r.record_id,
                "sd": r.local_date if is_steps else None,
                "d": r.challenge_day,  # None only for OUT_OF_WINDOW (M-1)
                "am": r.amount,
                "st": r.status,
                "m": list(r.markers),
                "rv": RULES_VERSION,
                "h": _hash(r.record_id, str(r.amount), r.status, r.markers, ch_row.scoring_version),
            },
        )
    for d in credits:
        if d.challenge_day in frozen:
            continue
        await s.execute(
            text(
                "insert into arena.daily_credits (participant_id, challenge_day, local_date, raw_amount, held_amount,"
                " counted_amount, qualifies, is_paused, steps_overlap_corrected, scoring_version, input_hash)"
                " values (:p,:d,:ld,:raw,:held,:cnt,:q,:pa,:oc,:sv,:h)"
            ),
            {
                "p": p.id,
                "d": d.challenge_day,
                "ld": d.local_date,
                "raw": d.raw_amount,
                "held": d.held_amount,
                "cnt": d.counted_amount,
                "q": d.qualifies,
                "pa": d.is_paused,
                "oc": False,
                "sv": ch_row.scoring_version,
                "h": _hash(d.challenge_day, str(d.counted_amount), d.qualifies, d.is_paused),
            },
        )
    return await stored_credits(s, p.id)


async def stored_credits(s: AsyncSession, pid) -> list[scoring.DailyCredit]:
    rows = await s.execute(
        text("select * from arena.daily_credits where participant_id=:p order by challenge_day"), {"p": pid}
    )
    return [
        scoring.DailyCredit(
            r.challenge_day,
            r.local_date,
            _dec(r.raw_amount),
            _dec(r.held_amount),
            _dec(r.counted_amount),
            r.is_paused,
            r.qualifies,
        )
        for r in rows
    ]


# ------------------------------------------------------------------ standings & results


async def standings(s: AsyncSession, ch_row, parts, c: EngineConstants):
    """Engine standings for the results set. Returns (standings, crew_result, no_result_reason)."""
    if ch_row.mode == "CREW_GOAL":
        members = []
        for p in parts:
            if p.metric is None or p.window_start_date is None or p.state in ("JOINED", "READY", "EXPIRED"):
                continue
            members.append(
                scoring.CrewMember(
                    participant_id=str(p.id),
                    window=window_of(p, ch_row, await pauses_of(s, p.id), await _end_before(s, p)),
                    credits=await stored_credits(s, p.id),
                    is_minor=p.is_minor_at_join,
                    finished=p.state in ("ACTIVE", "PAUSED", "FINISHED"),
                )
            )
        crew = scoring.crew_goal(ch_row.crew_metric, _dec(ch_row.pledge_per_week), members, c)
        return [], crew, None
    prelim: list[scoring.Standing] = []
    for p in parts:
        if p.state not in IN_RESULTS or p.metric is None or p.window_start_date is None:
            continue
        credits = await stored_credits(s, p.id)
        pauses = await pauses_of(s, p.id)
        w = window_of(p, ch_row, pauses)
        if ch_row.mode == "PERSONAL_GOAL_RACE":
            target = caps.target_total(_dec(p.par_value), w.days, len(pauses))
            st = scoring.pgr_standing(str(p.id), credits, target, c)
        else:
            rule = await qualifying_rule(s, p.id)
            st = scoring.consistency_standing(str(p.id), credits, w, rule.weekly_target_days if rule else 0, c)
        if p.state == "WITHDRAWN_HEALTH":  # stepped back: shown, never ranked (P-T13)
            st = scoring.Standing(
                st.participant_id,
                st.score,
                st.score_rank_value,
                False,
                None,
                "STEPPED_BACK",
                st.counted_total,
                st.detail,
            )
        prelim.append(st)
    ranked, reason = scoring.rank_standings(prelim, c)
    return ranked, None, reason


async def markers_for(s: AsyncSession, ch_row, p) -> list[str]:
    m = []
    if p.par_kind == "STARTER":
        m.append("STARTER")
    if p.par_kind == "COMEBACK":
        m.append("COMEBACK")
    if p.window_start_date and p.window_start_date > ch_row.start_date:
        m.append("LATE_JOIN")
    if p.state == "WITHDRAWN_HEALTH":
        m.append("STEPPED_BACK")
    disputed = (
        await s.execute(
            text(
                "select 1 from arena.disputes where owner_participant_id=:p and state in"
                " ('RESOLVED_KEPT_BY_OWNER','RESOLVED_EXPIRED','OPEN','OWNER_RESPONDED') limit 1"
            ),
            {"p": p.id},
        )
    ).first()
    if disputed:
        m.append("DISPUTED")
    confirmed = (
        await s.execute(
            text(
                "select 1 from arena.contributions where participant_id=:p and status='COUNTED'"
                " and 'SELF_CONFIRMED' = any(markers) limit 1"
            ),
            {"p": p.id},
        )
    ).first()
    if confirmed:
        m.append("SELF_CONFIRMED")
    return m


async def _insert_result(s, cid, kind, revision, p, completion, rank_value, rankable, rank, outcome, markers):
    await s.execute(
        text(
            "insert into arena.results (challenge_id, result_kind, revision, participant_id, completion,"
            " score_rank_value, rankable, rank, rank_group, outcome, markers) values"
            " (:c,:k,:r,:p,:co,:rv,:ra,:rk,:rg,:o,:m) on conflict do nothing"
        ),
        {
            "c": str(cid),
            "k": kind,
            "r": revision,
            "p": p.id,
            "co": completion,
            "rv": rank_value,
            "ra": rankable,
            "rk": rank,
            "rg": rank,
            "o": outcome,
            "m": markers,
        },
    )


async def compute_results(s: AsyncSession, cid, kind: str, now: datetime) -> None:
    """C-T11 / C-T12: snapshot (freeze credits) and insert a new PROVISIONAL revision (R-GRACE-4, R-12)."""
    ch_row = await challenge_row(s, cid)
    c = await consts(s, ch_row.scoring_version)
    parts = await participant_rows(s, cid)
    for p in parts:
        if p.state in IN_RESULTS or (ch_row.mode == "CREW_GOAL" and p.state in ("LEFT", "REMOVED")):
            await recompute(s, ch_row, p, c)
    await s.execute(
        text(
            "update arena.daily_credits set frozen_at = coalesce(frozen_at, :n) where participant_id in"
            " (select id from arena.participants where challenge_id=:c)"
        ),
        {"n": now, "c": str(cid)},
    )
    # PROVISIONAL revision = challenges.provisional_revision (0 at C-T11, +1 only via C-T12) — C, 0004 review.
    revision = ch_row.provisional_revision
    st, crew, reason = await standings(s, ch_row, parts, c)
    by_id = {str(p.id): p for p in parts}
    if crew is not None:
        reached_day = (crew.reached_on - ch_row.start_date).days + 1 if crew.reached_on else None
        await s.execute(
            text(
                "insert into arena.challenge_results (challenge_id, result_kind, revision, outcome, crew_target_g,"
                " crew_progress, reached_on_day) values (:c,:k,:r,:o,:g,:pr,:d) on conflict do nothing"
            ),
            {
                "c": str(cid),
                "k": kind,
                "r": revision,
                "o": crew.outcome,
                "g": crew.goal,
                "pr": crew.progress,
                "d": reached_day,
            },
        )
        for m in crew.members:
            p = by_id[m.participant_id]
            share = min(Decimal(1), m.counted / m.member_cap) if m.member_cap > 0 else Decimal(0)
            outcome = crew.outcome if p.state in ("ACTIVE", "PAUSED", "FINISHED") else p.state
            await _insert_result(
                s, cid, kind, revision, p, share, None, False, None, outcome, await markers_for(s, ch_row, p)
            )
        return
    await s.execute(
        text(
            "insert into arena.challenge_results (challenge_id, result_kind, revision, outcome)"
            " values (:c,:k,:r,:o) on conflict do nothing"
        ),
        {"c": str(cid), "k": kind, "r": revision, "o": reason or "RANKED"},
    )
    for x in st:
        p = by_id[x.participant_id]
        await _insert_result(
            s,
            cid,
            kind,
            revision,
            p,
            x.score,
            x.score_rank_value,
            x.rankable,
            x.rank,
            x.outcome,
            await markers_for(s, ch_row, p),
        )


async def finalise(s: AsyncSession, cid) -> None:
    """C-T13: disputes resolve (DS-T5/T6), FINAL rows copy the latest provisional revision, XP is posted."""
    rows = await s.execute(
        text("select id, state from arena.disputes where challenge_id=:c and state in ('OPEN','OWNER_RESPONDED')"),
        {"c": str(cid)},
    )
    for d in rows.all():
        await s.execute(
            text("update arena.disputes set state=:s, updated_at=now() where id=:i"),
            {"s": trust.resolve_at_window_end(d.state), "i": d.id},
        )
    ch_row = await challenge_row(s, cid)
    latest = (
        await s.execute(
            text(
                "select max(revision) from arena.challenge_results where challenge_id=:c and result_kind='PROVISIONAL'"
            ),
            {"c": str(cid)},
        )
    ).scalar()
    params = {"c": str(cid), "v": ch_row.result_version, "r": latest}
    await s.execute(
        text(
            "insert into arena.challenge_results (challenge_id, result_kind, revision, outcome, crew_target_g,"
            " crew_progress, reached_on_day) select challenge_id, 'FINAL', :v, outcome, crew_target_g, crew_progress,"
            " reached_on_day from arena.challenge_results where challenge_id=:c and result_kind='PROVISIONAL'"
            " and revision=:r on conflict do nothing"
        ),
        params,
    )
    await s.execute(
        text(
            "insert into arena.results (challenge_id, result_kind, revision, participant_id, completion,"
            " score_rank_value, rankable, rank, rank_group, outcome, markers) select challenge_id, 'FINAL', :v,"
            " participant_id, completion, score_rank_value, rankable, rank, rank_group, outcome, markers"
            " from arena.results where challenge_id=:c and result_kind='PROVISIONAL' and revision=:r"
            " on conflict do nothing"
        ),
        params,
    )
    await post_xp(s, ch_row)


async def post_xp(s: AsyncSession, ch_row) -> None:
    """Challenge XP from the engine's eligibility (D-040, D-048). Placement earns nothing (S-3)."""
    from project_next_api.modules.progression import service as xp

    c = await consts(s, ch_row.scoring_version)
    parts = await participant_rows(s, ch_row.id)
    st, crew, _ = await standings(s, ch_row, parts, c)
    finished = {str(p.id) for p in parts if p.state == "FINISHED"}
    if ch_row.mode == "CREW_GOAL":
        awards = scoring.xp_awards("CREW_GOAL", crew=crew, finished=finished)
    else:
        awards = scoring.xp_awards(ch_row.mode, standings=[x for x in st if x.participant_id in finished])
    by_id = {str(p.id): p for p in parts}
    for a in awards:
        p = by_id[a.participant_id]
        if p.user_id is None:
            continue
        await xp.award(s, p.user_id, a.source, ch_row.end_date, challenge_id=str(ch_row.id), ref_id=str(p.id))


# ------------------------------------------------------------------ scheduler


async def tick(s: AsyncSession, now: datetime | None = None, challenge_id=None) -> dict[str, list[str]]:
    """One scheduler pass: recompute in-window participants, then apply the engine's due transitions.

    Safe to run twice or concurrently: rows are locked challenge-first and every transition is keyed (INV-2).
    """
    now = now or now_utc()
    q = "select id from arena.challenges where state in ('SCHEDULED','ACTIVE','GRACE','PROVISIONAL')"
    params: dict = {}
    if challenge_id is not None:
        q += " and id=:i"
        params["i"] = str(challenge_id)
    out: dict[str, list[str]] = {}
    for (cid,) in (await s.execute(text(q + " order by id"), params)).all():
        ch_row = await challenge_row(s, cid, lock=True)
        await participant_rows(s, cid, lock=True)
        c = await consts(s, ch_row.scoring_version)
        if ch_row.state in ("ACTIVE", "GRACE"):
            for p in await participant_rows(s, cid):
                if p.state in ("ACTIVE", "PAUSED"):
                    await recompute(s, ch_row, p, c)
        done: list[str] = []
        for _ in range(6):  # a pass may cross several due transitions after downtime; GRACE is never skipped
            ch_row = await challenge_row(s, cid)
            parts = await participant_rows(s, cid)
            ch = await engine_challenge(s, ch_row)
            eps = [await engine_participant(s, p) for p in parts]
            applied = await apply(s, cid, sm.scheduler_tick(ch, eps, now, c), "SCHEDULER", now)
            if not applied:
                break
            done += applied
            if "C-T4" in applied or "P-T8" in applied:
                ch_row = await challenge_row(s, cid)
                for p in await participant_rows(s, cid):
                    if p.state in ("ACTIVE", "PAUSED"):
                        await recompute(s, ch_row, p, c)
        if done:
            out[str(cid)] = done
    return out


# ------------------------------------------------------------------ Crew hooks (called by social)


async def invite(s: AsyncSession, ch_row, user_id, inviter) -> None:
    await s.execute(
        text(
            "insert into social.invitations (id, kind, crew_id, challenge_id, inviter_id, invitee_id, expires_at)"
            " values (:i, 'CHALLENGE', :c, :ch, :by, :u, :e) on conflict do nothing"
        ),
        {
            "i": uuid.uuid7(),
            "c": ch_row.crew_id,
            "ch": ch_row.id,
            "by": inviter,
            "u": user_id,
            "e": datetime.combine(
                ch_row.end_date + timedelta(days=1), datetime.min.time(), ZoneInfo(ch_row.reference_tz)
            ),
        },
    )


async def on_crew_joined(s: AsyncSession, crew_id, user_id) -> None:
    """P-T1: a new member is invited to the Crew's joinable challenges."""
    rows = await s.execute(
        text("select * from arena.challenges where crew_id=:c and state in ('SCHEDULED','ACTIVE')"),
        {"c": str(crew_id)},
    )
    for ch_row in rows.all():
        c = await consts(s, ch_row.scoring_version)
        if sm.is_joinable(await engine_challenge(s, ch_row), now_utc(), c):
            await invite(s, ch_row, user_id, None)


async def on_crew_left(s: AsyncSession, crew_id, user_id) -> None:
    """P-T17: leaving the Crew leaves its challenges that are not yet in results."""
    rows = await s.execute(
        text(
            "select p.id, p.state, p.challenge_id from arena.participants p"
            " join arena.challenges c on c.id=p.challenge_id where c.crew_id=:c and p.user_id=:u"
            " and p.state in ('JOINED','READY','ACTIVE','PAUSED') and c.state in ('DRAFT','SCHEDULED','ACTIVE','GRACE')"
        ),
        {"c": str(crew_id), "u": user_id},
    )
    for p in rows.all():
        t = sm.Transition("PARTICIPANT", "P-T17", str(p.id), p.state, "LEFT", f"P-T17:{p.id}", None, "LEFT_CREW")
        await apply(s, p.challenge_id, [t], "USER", now_utc())
