"""Arena API (OpenAPI 0.4.0-draft, API_CONTRACT §2–§4).

Every response is built for the specific viewer (§4); fields a viewer may not see are omitted.
No arena response carries a nutrition, body or XP field (D-017, ADV-23).
Authorization: the caller must be an active member of the challenge's Crew; otherwise 404.
"""

from __future__ import annotations

import uuid
from datetime import UTC, date, datetime, timedelta
from decimal import Decimal
from typing import Literal

from fastapi import APIRouter, Depends, Query, Response
from pydantic import BaseModel, Field, field_validator
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.db import get_session
from project_next_api.core.errors import ApiError
from project_next_api.core.security import CurrentUser, current_user
from project_next_api.modules.arena import service as svc
from project_next_api.modules.arena.engine import caps, par, scoring, trust
from project_next_api.modules.arena.engine import state_machine as sm
from project_next_api.modules.arena.engine.errors import EngineError
from project_next_api.modules.social import service as social

router = APIRouter(tags=["Arena"])
internal_router = APIRouter(prefix="/internal/arena", tags=["Internal"])

Metric = Literal[
    "ACTIVE_MINUTES", "SESSIONS", "STEPS", "DISTANCE_WALK_RUN", "DISTANCE_CYCLE", "DISTANCE_SWIM", "QUALIFYING_DAYS"
]
MAX_CREW_ACTIVE = 3  # R-CRE-4 [C2]
MAX_USER_CONCURRENT = 3  # R-CRE-4 [C2]
START_MAX_AHEAD_DAYS = 30  # §5.1


def _f(v):
    return None if v is None else float(v)


def _iso(v):
    return v.isoformat() if v is not None else None


def _e(fn, *a, **k):
    try:
        return fn(*a, **k)
    except EngineError as e:
        raise svc.engine_error(e) from e


# ------------------------------------------------------------------ helpers


async def _visible_challenge(s: AsyncSession, cid, u: CurrentUser, *, lock=False):
    row = await svc.challenge_row(s, cid, lock=lock)
    if await social.active_role(s, row.crew_id, u.id) is None:
        raise ApiError(404, "not_found", "Not found")
    if row.state == "DRAFT" and row.created_by != u.id:
        raise ApiError(404, "not_found", "Not found")  # DRAFT visible to the creator only
    return row


async def _me(s: AsyncSession, cid, u: CurrentUser, *, lock=False):
    row = (
        await s.execute(
            text(
                "select * from arena.participants where challenge_id=:c and user_id=:u"
                + (" for update" if lock else "")
            ),
            {"c": str(cid), "u": u.id},
        )
    ).one_or_none()
    if row is None:
        raise ApiError(404, "not_found", "Not found")
    return row


async def _my_invitation(s: AsyncSession, cid, u: CurrentUser):
    return (
        await s.execute(
            text("select * from social.invitations where kind='CHALLENGE' and challenge_id=:c and invitee_id=:u"),
            {"c": str(cid), "u": u.id},
        )
    ).one_or_none()


async def _participant_out(s: AsyncSession, p, ch_row) -> dict:
    rule = await svc.qualifying_rule(s, p.id)
    pauses = sorted(await svc.pauses_of(s, p.id))
    out = {
        "id": str(p.id),
        "state": sm.derived_state(await svc.engine_participant(s, p), svc.local_today(p.timezone or "UTC")),
        "metric": p.metric,
        "unit": svc.METRIC_UNIT.get(rule.metric if rule else p.metric or "", None),
        "par_value": _f(p.par_value),
        "par_kind": p.par_kind,
        "planned_active_days": p.planned_active_days,
        "threshold": _f(rule.threshold) if rule else None,
        "qualifying_metric": rule.metric if rule else None,
        "weekly_target_days": rule.weekly_target_days if rule else None,
        "declared_step_source": p.declared_step_source,
        "ptz": p.timezone,
        "target_locked_at": _iso(p.target_locked_at),
        "window_start_date": _iso(p.window_start_date),
        "target_total": _f(p.target_total),
        "cap_day": _f(p.cap_day),
        "paused_dates": [d.isoformat() for d in pauses],
        "share_activity_list": p.share_activity_list,
        "share_crew_contribution": p.share_crew_contribution,
    }
    if p.window_start_date:
        c = await svc.consts(s, ch_row.scoring_version)
        days = (ch_row.end_date - p.window_start_date).days + 1
        out["pause_limit"] = sm.pause_limit(days, c)
    return out


async def _challenge_out(s: AsyncSession, row, u: CurrentUser) -> dict:
    n = (
        await s.execute(
            text(
                "select count(*) from arena.participants where challenge_id=:c"
                " and state in ('JOINED','READY','ACTIVE','PAUSED','FINISHED','WITHDRAWN_HEALTH')"
            ),
            {"c": row.id},
        )
    ).scalar()
    me = (
        await s.execute(
            text("select * from arena.participants where challenge_id=:c and user_id=:u"), {"c": row.id, "u": u.id}
        )
    ).one_or_none()
    inv = await _my_invitation(s, row.id, u)
    c = await svc.consts(s, row.scoring_version)
    joinable = sm.is_joinable(await svc.engine_challenge(s, row), svc.now_utc(), c)
    crew_name = (await s.execute(text("select name from social.crews where id=:c"), {"c": row.crew_id})).scalar()
    return {
        "id": str(row.id),
        "crew_id": str(row.crew_id),
        "crew_name": crew_name,
        "template_id": row.template_id,
        "mode": row.mode,
        "state": row.state,
        "name": row.name,
        "start_date": row.start_date.isoformat(),
        "duration_days": row.duration_days,
        "end_date": row.end_date.isoformat(),
        "reference_tz": row.reference_tz,
        "late_join_allowed": row.late_join_allowed,
        "max_participants": row.max_participants,
        "crew_metric": row.crew_metric,
        "pledge_per_week": _f(row.pledge_per_week),
        "template_version": row.template_version,
        "rule_version": row.rule_version,
        "scoring_version": row.scoring_version,
        "cancel_reason": row.cancel_reason,
        "active_started_at": _iso(row.active_started_at),
        "grace_ends_at": _iso(row.grace_ends_at),
        "provisional_at": _iso(row.provisional_at),
        "dispute_window_ends_at": _iso(row.dispute_window_ends_at),
        "provisional_revision": row.provisional_revision,
        "participant_count": n,
        "is_creator": row.created_by == u.id,
        "joinable": joinable,
        "my_invitation": inv.status if inv is not None and me is None else None,
        # Brand R1 Q4: the person who invited (the creator at publish); null → the client names the Crew
        "inviter_name": (
            await s.execute(text("select display_name from identity.users where id=:u"), {"u": inv.inviter_id})
        ).scalar()
        if inv is not None and inv.inviter_id is not None
        else None,
        "me": await _participant_out(s, me, row) if me is not None else None,
    }


# ------------------------------------------------------------------ templates & challenges


@router.get("/arena/templates")
async def list_templates(
    u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    region = (await s.execute(text("select data_region from identity.users where id=:u"), {"u": u.id})).scalar()
    rows = await s.execute(
        text(
            "select * from arena.templates where active and (:r = any(regions) or :r not in ('TR','EU','AMERICAS','ARAB'))"
            " order by template_id"
        ),
        {"r": region},
    )
    return [
        {
            "template_id": r.template_id,
            "template_version": r.template_version,
            "mode": r.mode,
            "durations": list(r.durations),
            "allowed_metrics": list(r.allowed_metrics),
            "defaults": r.defaults,
        }
        for r in rows
    ]


class ChallengeIn(BaseModel):
    template_id: str
    name: str = Field(min_length=3, max_length=40)
    start_date: date
    duration_days: int = Field(ge=7, le=42)
    late_join_allowed: bool = True
    max_participants: int | None = Field(default=None, ge=2, le=10)
    crew_metric: Literal["ACTIVE_MINUTES", "QUALIFYING_DAYS"] | None = None
    pledge_per_week: float | None = Field(default=None, gt=0)
    default_weekly_target_days: int | None = Field(default=None, ge=1, le=6)

    @field_validator("name")
    @classmethod
    def _name(cls, v: str) -> str:
        v = " ".join(v.split())
        low = v.lower()
        if len(v) < 3 or "http" in low or "www." in low or "://" in low:
            raise ValueError("name_invalid")
        return v


async def _validate_input(s: AsyncSession, body: ChallengeIn, crew_id) -> object:
    tpl = (
        await s.execute(
            text(
                "select * from arena.templates where template_id=:t and active order by template_version desc limit 1"
            ),
            {"t": body.template_id},
        )
    ).one_or_none()
    if tpl is None:
        raise ApiError(422, "template_not_allowed", "Template not available")
    if body.duration_days not in tpl.durations:
        raise ApiError(422, "duration_not_allowed", "Duration not allowed for this template")
    if tpl.mode == "CREW_GOAL":
        metric = tpl.allowed_metrics[0]
        if body.pledge_per_week is None:
            raise ApiError(422, "pledge_required", "Crew Goal needs a weekly pledge")
        if metric == "QUALIFYING_DAYS" and body.pledge_per_week > 6:
            raise ApiError(422, "pledge_out_of_range", "At most 6 days per week")
        body.crew_metric = metric
    else:
        body.crew_metric, body.pledge_per_week = None, None
    return tpl


@router.post("/crews/{crew_id}/challenges", status_code=201)
async def create_challenge(
    crew_id: uuid.UUID,
    body: ChallengeIn,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    await social.require_member(s, crew_id, u.id)
    tpl = await _validate_input(s, body, crew_id)
    active = (
        await s.execute(
            text("select count(*) from arena.challenges where crew_id=:c and state in ('SCHEDULED','ACTIVE')"),
            {"c": crew_id},
        )
    ).scalar()
    if active >= MAX_CREW_ACTIVE:
        raise ApiError(409, "crew_challenge_limit", "This Crew already has 3 challenges running")
    await _check_concurrent(s, u.id)
    members = await social.active_member_ids(s, crew_id)
    cid = uuid.uuid7()
    await s.execute(
        text(
            "insert into arena.challenges (id, crew_id, name, template_id, template_version, rule_version,"
            " scoring_version, mode, state, start_date, duration_days, end_date, reference_tz, late_join_allowed,"
            " max_participants, crew_metric, pledge_per_week, default_weekly_target_days, created_by) values"
            " (:i,:c,:n,:t,:tv,:rv,:sv,:m,'DRAFT',:sd,:d,:ed,:tz,:lj,:mp,:cm,:p,:w,:u)"
        ),
        {
            "i": cid,
            "c": crew_id,
            "n": body.name,
            "t": tpl.template_id,
            "tv": tpl.template_version,
            "rv": svc.RULES_VERSION,
            "sv": svc.ARENA_SCORING_VERSION,
            "m": tpl.mode,
            "sd": body.start_date,
            "d": body.duration_days,
            "ed": body.start_date + timedelta(days=body.duration_days - 1),
            "tz": u.timezone,  # RTZ = creator's zone (R-CRE-5)
            "lj": body.late_join_allowed,
            "mp": body.max_participants or max(2, min(10, len(members))),
            "cm": body.crew_metric,
            "p": body.pledge_per_week,
            "w": body.default_weekly_target_days,
            "u": u.id,
        },
    )
    await _add_participant(s, cid, u)  # R-CRE-2: creator JOINED
    await svc.apply(s, cid, [sm.Transition("CHALLENGE", "C-T1", str(cid), "", "DRAFT", "C-T1")], "USER", svc.now_utc())
    return await _challenge_out(s, await svc.challenge_row(s, cid), u)


async def _check_concurrent(s: AsyncSession, user_id) -> None:
    n = (
        await s.execute(
            text(
                "select count(*) from arena.participants p join arena.challenges c on c.id=p.challenge_id"
                " where p.user_id=:u and p.state in ('JOINED','READY','ACTIVE','PAUSED')"
                " and c.state in ('DRAFT','SCHEDULED','ACTIVE')"
            ),
            {"u": user_id},
        )
    ).scalar()
    if n >= MAX_USER_CONCURRENT:
        raise ApiError(409, "concurrent_challenge_limit", "You're already in 3 challenges")


async def _add_participant(s: AsyncSession, cid, u: CurrentUser, joined_on_day: int | None = None):
    pid = uuid.uuid7()
    await s.execute(
        text(
            "insert into arena.participants (id, challenge_id, user_id, state, is_minor_at_join, timezone, joined_on_day)"
            " values (:i,:c,:u,'JOINED',:m,:tz,:d)"
        ),
        {"i": pid, "c": str(cid), "u": u.id, "m": u.is_minor, "tz": u.timezone, "d": joined_on_day},
    )
    return pid


@router.get("/crews/{crew_id}/challenges")
async def list_crew_challenges(
    crew_id: uuid.UUID, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    await social.require_member(s, crew_id, u.id)
    rows = await s.execute(
        text(
            "select * from arena.challenges where crew_id=:c and (state <> 'DRAFT' or created_by=:u)"
            " order by case state when 'ACTIVE' then 0 when 'SCHEDULED' then 1 when 'GRACE' then 2"
            " when 'PROVISIONAL' then 3 when 'DRAFT' then 4 when 'FINAL' then 5 else 6 end, start_date desc"
        ),
        {"c": crew_id, "u": u.id},
    )
    return [await _challenge_out(s, r, u) for r in rows.all()]


@router.get("/arena/me/challenges")
async def list_my_challenges(
    u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    """Arena tab: challenges in all my Crews that I'm in or invited to (extension, OpenAPI 0.5.0 proposal)."""
    rows = await s.execute(
        text(
            "select distinct c.* from arena.challenges c join social.crew_members m on m.crew_id=c.crew_id"
            " and m.user_id=:u and m.left_at is null"
            " left join arena.participants p on p.challenge_id=c.id and p.user_id=:u"
            " left join social.invitations i on i.challenge_id=c.id and i.invitee_id=:u and i.kind='CHALLENGE'"
            " where (p.id is not null or i.status in ('PENDING','DECLINED')) and (c.state <> 'DRAFT' or c.created_by=:u)"
        ),
        {"u": u.id},
    )
    order = {"ACTIVE": 0, "SCHEDULED": 1, "GRACE": 2, "PROVISIONAL": 3, "DRAFT": 4, "FINAL": 5, "CANCELLED": 6}
    out = [await _challenge_out(s, r, u) for r in rows.all()]
    return sorted(out, key=lambda c: (order.get(c["state"], 9), c["start_date"]))


@router.get("/arena/challenges/{challenge_id}")
async def get_challenge(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    return await _challenge_out(s, await _visible_challenge(s, challenge_id, u), u)


@router.patch("/arena/challenges/{challenge_id}/draft")
async def update_draft(
    challenge_id: uuid.UUID,
    body: ChallengeIn,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    if row.created_by != u.id:
        raise ApiError(403, "not_creator", "Only the creator can do this")
    if row.state != "DRAFT":
        raise ApiError(409, "invalid_state", "Only a draft can be edited")
    tpl = await _validate_input(s, body, row.crew_id)
    await s.execute(
        text(
            "update arena.challenges set name=:n, template_id=:t, template_version=:tv, mode=:m, start_date=:sd,"
            " duration_days=:d, end_date=:ed, late_join_allowed=:lj, max_participants=coalesce(:mp, max_participants),"
            " crew_metric=:cm, pledge_per_week=:p, default_weekly_target_days=:w, updated_at=now() where id=:i"
        ),
        {
            "n": body.name,
            "t": tpl.template_id,
            "tv": tpl.template_version,
            "m": tpl.mode,
            "sd": body.start_date,
            "d": body.duration_days,
            "ed": body.start_date + timedelta(days=body.duration_days - 1),
            "lj": body.late_join_allowed,
            "mp": body.max_participants,
            "cm": body.crew_metric,
            "p": body.pledge_per_week,
            "w": body.default_weekly_target_days,
            "i": challenge_id,
        },
    )
    return await _challenge_out(s, await svc.challenge_row(s, challenge_id), u)


@router.post("/arena/challenges/{challenge_id}/publish")
async def publish(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    if row.created_by != u.id:
        raise ApiError(403, "not_creator", "Only the creator can do this")
    if row.state != "DRAFT":
        raise ApiError(409, "invalid_state", "Already published")
    today = svc.local_today(row.reference_tz)
    if not (today + timedelta(days=1) <= row.start_date <= today + timedelta(days=START_MAX_AHEAD_DAYS)):
        raise ApiError(422, "start_date_invalid", "Start tomorrow or within 30 days")  # CD-006
    await svc.apply(
        s,
        challenge_id,
        [sm.Transition("CHALLENGE", "C-T2", str(challenge_id), "DRAFT", "SCHEDULED", "C-T2")],
        "USER",
        svc.now_utc(),
    )
    hidden = await social.hidden_ids_for(s, u.id)
    for member in await social.active_member_ids(s, row.crew_id):
        if member != u.id and member not in hidden:
            await svc.invite(s, row, member, u.id)  # R-INV-1
    return await _challenge_out(s, await svc.challenge_row(s, challenge_id), u)


class CancelIn(BaseModel):
    reason: Literal["CREATOR_CHANGED_MIND", "NOT_ENOUGH_PARTICIPANTS", "OTHER"] | None = None


@router.post("/arena/challenges/{challenge_id}/cancel")
async def cancel(
    challenge_id: uuid.UUID,
    body: CancelIn | None = None,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    if row.created_by != u.id:
        raise ApiError(403, "not_creator", "Only the creator can do this")
    parts = await svc.participant_rows(s, challenge_id, lock=True)
    c = await svc.consts(s, row.scoring_version)
    ts = _e(
        sm.cancel_by_creator,
        await svc.engine_challenge(s, row),
        [await svc.engine_participant(s, p) for p in parts],
        svc.now_utc(),
        c,
    )
    await svc.apply(s, challenge_id, ts, "USER", svc.now_utc())
    return await _challenge_out(s, await svc.challenge_row(s, challenge_id), u)


# ------------------------------------------------------------------ invitations


async def accept_challenge(s: AsyncSession, challenge_id, u: CurrentUser) -> dict:
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    inv = await _my_invitation(s, challenge_id, u)
    if inv is None:
        raise ApiError(404, "not_found", "Not found")
    previous = (
        await s.execute(
            text("select * from arena.participants where challenge_id=:c and user_id=:u"),
            {"c": str(challenge_id), "u": u.id},
        )
    ).one_or_none()
    c = await svc.consts(s, row.scoring_version)
    _e(
        sm.accept,
        await svc.engine_challenge(s, row),
        await svc.engine_participant(s, previous) if previous else None,
        svc.now_utc(),
        c,
    )
    if previous is not None and previous.state in svc.NON_TERMINAL:
        return await _challenge_out(s, row, u)
    # D-072: joining needs no Fuel (food-logging) consent; requiring it broke D-017.
    n = (
        await s.execute(
            text(
                "select count(*) from arena.participants where challenge_id=:c"
                " and state in ('JOINED','READY','ACTIVE','PAUSED')"
            ),
            {"c": str(challenge_id)},
        )
    ).scalar()
    if n >= row.max_participants:
        raise ApiError(409, "challenge_full", "This challenge is full")
    await _check_concurrent(s, u.id)
    day = None
    if row.state == "ACTIVE":
        day = (svc.local_today(u.timezone) - row.start_date).days + 1
    if previous is not None:  # X-2: a cancelled-challenge LEFT row is reused (terminal anyway)
        raise ApiError(409, "rejoin_not_allowed", "You can't rejoin this challenge")
    await _add_participant(s, challenge_id, u, day)
    await s.execute(
        text("update social.invitations set status='ACCEPTED', responded_at=now() where id=:i"), {"i": inv.id}
    )
    return await _challenge_out(s, await svc.challenge_row(s, challenge_id), u)


@router.post("/arena/challenges/{challenge_id}/invitation/accept")
async def accept_invitation(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    return await accept_challenge(s, challenge_id, u)


@router.post("/arena/challenges/{challenge_id}/invitation/decline", status_code=204)
async def decline_invitation(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    inv = await _my_invitation(s, challenge_id, u)
    if inv is None or inv.status not in ("PENDING", "DECLINED"):
        raise ApiError(410, "not_joinable", "This invitation is no longer open")
    c = await svc.consts(s, row.scoring_version)
    if not sm.is_joinable(await svc.engine_challenge(s, row), svc.now_utc(), c):
        raise ApiError(410, "not_joinable", "This invitation is no longer open")
    await s.execute(
        text("update social.invitations set status='DECLINED', responded_at=now() where id=:i"), {"i": inv.id}
    )
    return Response(status_code=204)


# ------------------------------------------------------------------ setup


async def _par_for(
    s, row, p, u: CurrentUser, metric: str, a: int | None, *, comeback=False, starter_level=None, step_source=None
):
    c = await svc.consts(s, row.scoring_version)
    tz = p.timezone or u.timezone
    today = svc.local_today(tz)
    integ = (
        await s.execute(text("select * from arena.user_integrity_state where user_id=:u"), {"u": u.id})
    ).one_or_none()
    last_comeback = (
        await s.execute(text("select max(comeback_declared_at) from arena.participants where user_id=:u"), {"u": u.id})
    ).scalar()
    prev = (
        await s.execute(
            text(
                "select par_value from arena.participants where user_id=:u and metric=:m and target_locked_at is not null"
                " and id <> :p order by target_locked_at desc limit 1"
            ),
            {"u": u.id, "m": metric, "p": p.id},
        )
    ).scalar()
    hist = await svc.history(s, u.id, metric, tz, today, step_source)
    req = par.ParRequest(
        metric=metric,
        join_date=today,
        history=hist,
        is_minor=p.is_minor_at_join,
        previous_par=svc._dec(prev),
        comeback=comeback,
        last_comeback_on=last_comeback.astimezone(svc.UTC).date() if last_comeback else None,
        starter_level=starter_level,
        starter_races_used=integ.starter_races_used if integ else 0,
        starter_first_used_on=integ.starter_first_used_at.date() if integ and integ.starter_first_used_at else None,
    )
    calibrated = par.is_calibrated(hist, today, c)
    levels = par.allowed_starter_levels(req.starter_races_used, req.starter_first_used_on, today, c)
    comeback_ok = par.comeback_available(req.last_comeback_on, today, c)
    if not calibrated and starter_level is None:
        return None, {"calibrated": False, "starter_levels": list(levels), "comeback_available": comeback_ok}, hist, c
    res = _e(par.compute_par, req, c)
    return res, {"calibrated": calibrated, "starter_levels": list(levels), "comeback_available": comeback_ok}, hist, c


def _window_days_estimate(row, tz: str) -> int:
    start = row.start_date
    if row.state == "ACTIVE":
        start = max(row.start_date, svc.local_today(tz) + timedelta(days=1))
    return max(0, (row.end_date - start).days + 1)


@router.get("/arena/challenges/{challenge_id}/me/par-preview")
async def preview_par(
    challenge_id: uuid.UUID,
    metric: Metric,
    planned_active_days: int | None = Query(default=None, ge=2, le=7),
    declared_step_source: str | None = None,
    starter_level: str | None = None,
    comeback: bool = False,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    p = await _me(s, challenge_id, u)
    if p.state not in ("JOINED", "READY"):
        raise ApiError(409, "target_locked", "Your setup is locked")
    unit = await _check_metric(s, row, metric)
    res, meta, _, c = await _par_for(
        s,
        row,
        p,
        u,
        unit,
        planned_active_days,
        comeback=comeback,
        starter_level=starter_level,
        step_source=declared_step_source,
    )
    out = {
        "comeback_available": meta["comeback_available"],
        "starter_levels": meta["starter_levels"],
        "calibrated": meta["calibrated"],
        "unit": svc.METRIC_UNIT[unit],
    }
    if res is None:
        return {**out, "par": None, "par_kind": "STARTER", "comeback_prompt": False}
    days = _window_days_estimate(row, p.timezone or u.timezone)
    out.update(
        par=_f(res.par),
        par_kind=res.par_kind,
        comeback_prompt=res.comeback_prompt,
        derivation_trace=res.trace,  # owner only
        target_total=_f(caps.target_total(res.par, days, 0)),
    )
    if planned_active_days and row.mode == "PERSONAL_GOAL_RACE":
        out["cap_day"] = _f(caps.display_cap(unit, caps.cap_day(unit, res.par, planned_active_days, c), c))
    if row.mode != "PERSONAL_GOAL_RACE" and planned_active_days:
        thr = scoring.consistency_threshold(unit, res.par, planned_active_days, c)
        out["threshold"] = _f(thr)
    return out


async def _check_metric(s, row, metric: str) -> str:
    """Return the counting unit; for QUALIFYING_DAYS Crew Goals the member picks the unit (§9.2)."""
    tpl = (
        await s.execute(
            text("select allowed_metrics from arena.templates where template_id=:t and template_version=:v"),
            {"t": row.template_id, "v": row.template_version},
        )
    ).scalar()
    if row.mode == "CREW_GOAL" and row.crew_metric == "QUALIFYING_DAYS":
        if metric == "QUALIFYING_DAYS" or metric not in svc.METRIC_UNIT:
            raise ApiError(422, "metric_not_allowed", "Pick the unit for your active days")
        return metric
    if metric not in tpl or metric == "QUALIFYING_DAYS":
        if not (row.mode == "CONSISTENCY" and metric != "QUALIFYING_DAYS"):
            raise ApiError(422, "metric_not_allowed", "This metric isn't allowed here")
    return metric


class SetupIn(BaseModel):
    metric: Metric
    declared_step_source: str | None = None
    planned_active_days: int | None = Field(default=None, ge=2, le=7)
    comeback: bool = False
    starter_level: str | None = None
    ptz: str | None = None


@router.put("/arena/challenges/{challenge_id}/me")
async def setup_participation(
    challenge_id: uuid.UUID,
    body: SetupIn,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    p = await _me(s, challenge_id, u, lock=True)
    if p.target_locked_at is not None or p.state in ("ACTIVE", "PAUSED"):
        raise ApiError(409, "target_locked", "Your setup is locked")
    if p.state not in ("JOINED", "READY"):
        raise ApiError(409, "invalid_state", "You're not in this challenge")
    unit = await _check_metric(s, row, body.metric)
    if unit == "STEPS" and not body.declared_step_source:
        raise ApiError(422, "step_source_required", "Pick your step source")
    crew_minutes = row.mode == "CREW_GOAL" and row.crew_metric == "ACTIVE_MINUTES"
    if not crew_minutes and body.planned_active_days is None:
        raise ApiError(422, "planned_days_out_of_range", "Pick how many days a week")
    if body.ptz:
        await s.execute(text("update arena.participants set timezone=:t where id=:p"), {"t": body.ptz, "p": p.id})
        p = await _me(s, challenge_id, u)
    c = await svc.consts(s, row.scoring_version)
    fields = {
        "metric": "QUALIFYING_DAYS" if row.crew_metric == "QUALIFYING_DAYS" else unit,
        "src": body.declared_step_source if unit == "STEPS" else None,
        "a": body.planned_active_days,
        "pv": None,
        "pk": None,
        "sl": None,
        "d1": None,
        "ba": None,
        "bc": None,
        "tt": None,
        "cd": None,
        "pi": None,
    }
    if not crew_minutes:
        res, meta, hist, c = await _par_for(
            s,
            row,
            p,
            u,
            unit,
            body.planned_active_days,
            comeback=body.comeback,
            starter_level=body.starter_level,
            step_source=fields["src"],
        )
        if res is None:
            raise ApiError(422, "setup_incomplete", "Pick a starting level")
        days = _window_days_estimate(row, p.timezone or u.timezone)
        fields.update(
            pv=res.par,
            pk=res.par_kind,
            sl=res.starter_level,
            d1=res.d1_flagged,
            ba=res.band_applied,
            bc=res.bound_clamped,
            tt=caps.target_total(res.par, days, 0),
            cd=_e(caps.cap_day, unit, res.par, body.planned_active_days, c)
            if row.mode == "PERSONAL_GOAL_RACE"
            else None,
            pi=res.trace,
        )
        await s.execute(text("delete from arena.qualifying_rules where participant_id=:p"), {"p": p.id})
        if row.mode != "PERSONAL_GOAL_RACE":
            thr = scoring.consistency_threshold(unit, res.par, body.planned_active_days, c)
            dp = scoring.days_par(
                threshold=thr,
                daily=hist.daily,
                first_data_date=hist.first_data_date,
                join_date=svc.local_today(p.timezone or u.timezone),
                calibrated=par.is_calibrated(hist, svc.local_today(p.timezone or u.timezone), c),
                d1_flagged=res.d1_flagged,
                comeback=body.comeback,
                previous_w=None,
                is_minor=p.is_minor_at_join,
                c=c,
            )
            await s.execute(
                text(
                    "insert into arena.qualifying_rules (participant_id, metric, threshold, weekly_target_days, w_raw,"
                    " w_floor) values (:p,:m,:t,:w,:wr,:wf)"
                ),
                {"p": p.id, "m": unit, "t": dp.threshold, "w": dp.w, "wr": dp.w_raw, "wf": dp.w_floor},
            )
    import json

    await s.execute(
        text(
            "update arena.participants set metric=:metric, declared_step_source=:src, planned_active_days=:a,"
            " par_value=:pv, par_source=:pk, par_kind=:pk, starter_level=:sl, d1_flagged=:d1, band_applied=:ba,"
            " bound_clamped=:bc, target_total=:tt, cap_day=:cd, par_inputs=cast(:pi as jsonb),"
            " par_scoring_version=:sv, comeback_declared_at=case when :cb then now() else null end,"
            " state='JOINED', updated_at=now() where id=:p"
        ),
        {
            **fields,
            "pi": json.dumps(fields["pi"]) if fields["pi"] is not None else None,
            "sv": row.scoring_version,
            "cb": body.comeback,
            "p": p.id,
        },
    )
    return await _participant_out(s, await _me(s, challenge_id, u), row)


class CompleteIn(BaseModel):
    rules_ack_version: str
    sharing_consent_ack: bool
    ptz: str


@router.post("/arena/challenges/{challenge_id}/me/complete-setup")
async def complete_setup(
    challenge_id: uuid.UUID,
    body: CompleteIn,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    p = await _me(s, challenge_id, u, lock=True)
    if body.rules_ack_version != row.rule_version:
        raise ApiError(422, "rules_version_mismatch", "Rules changed; review them again")
    if not body.sharing_consent_ack or p.metric is None:
        raise ApiError(422, "setup_incomplete", "Finish your setup first")
    if p.metric != "QUALIFYING_DAYS" and row.mode != "CREW_GOAL" and p.par_value is None:
        raise ApiError(422, "setup_incomplete", "Finish your setup first")
    today = svc.local_today(body.ptz)
    ep = _e(sm.complete_setup, await svc.engine_participant(s, p), await svc.engine_challenge(s, row), today)
    days = (row.end_date - ep.window_start_date).days + 1
    target = caps.target_total(svc._dec(p.par_value), days, 0) if p.par_value is not None else None
    await s.execute(
        text(
            "update arena.participants set state='READY', window_start_date=:ws, window_days=:wd, timezone=:tz,"
            " rules_ack_version=:r, target_total=:tt, updated_at=now() where id=:p"
        ),
        {"ws": ep.window_start_date, "wd": days, "tz": body.ptz, "r": body.rules_ack_version, "tt": target, "p": p.id},
    )
    if p.par_kind == "STARTER":
        await s.execute(
            text(
                "insert into arena.user_integrity_state (user_id, starter_races_used, starter_first_used_at)"
                " values (:u, 1, now()) on conflict (user_id) do update set"
                " starter_races_used = arena.user_integrity_state.starter_races_used + 1,"
                " starter_first_used_at = coalesce(arena.user_integrity_state.starter_first_used_at, now())"
            ),
            {"u": u.id},
        )
    await svc.apply(
        s,
        challenge_id,
        [
            sm.Transition(
                "PARTICIPANT", "P-T6", str(p.id), "JOINED", "READY", f"P-T6:{p.id}:{svc.now_utc().timestamp()}"
            )
        ],
        "USER",
        svc.now_utc(),
    )
    if row.state == "ACTIVE":  # late joiner: lock happens at own window start (P-T8) on the next tick
        await svc.tick(s, challenge_id=challenge_id)
    return await _participant_out(s, await _me(s, challenge_id, u), row)


# ------------------------------------------------------------------ during the challenge


class LeaveIn(BaseModel):
    health_withdrawal: bool = False


@router.post("/arena/challenges/{challenge_id}/me/leave", status_code=204)
async def leave(
    challenge_id: uuid.UUID,
    body: LeaveIn | None = None,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    parts = await svc.participant_rows(s, challenge_id, lock=True)
    p = await _me(s, challenge_id, u)
    ep = await svc.engine_participant(s, p)
    t = _e(sm.leave, ep, await svc.engine_challenge(s, row), health=bool(body and body.health_withdrawal))
    await svc.apply(s, challenge_id, [t], "USER", svc.now_utc())
    after = [await svc.engine_participant(s, x) for x in await svc.participant_rows(s, challenge_id)]
    total = (
        await s.execute(
            text(
                "select coalesce(sum(counted_amount),0) from arena.daily_credits where participant_id in"
                " (select id from arena.participants where challenge_id=:c)"
            ),
            {"c": str(challenge_id)},
        )
    ).scalar()
    t9 = sm.cancels_for_no_participants(await svc.engine_challenge(s, row), after, float(total))
    if t9:
        await svc.apply(s, challenge_id, [t9], "SCHEDULER", svc.now_utc())
    del parts
    return Response(status_code=204)


@router.post("/arena/challenges/{challenge_id}/participants/{participant_id}/remove", status_code=204)
async def remove_participant(
    challenge_id: uuid.UUID,
    participant_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    if row.created_by != u.id:
        raise ApiError(403, "not_creator", "Only the creator can do this")
    target = (
        await s.execute(
            text("select * from arena.participants where id=:p and challenge_id=:c for update"),
            {"p": participant_id, "c": str(challenge_id)},
        )
    ).one_or_none()
    if target is None:
        raise ApiError(404, "not_found", "Not found")
    t = _e(sm.remove_by_creator, await svc.engine_participant(s, target), await svc.engine_challenge(s, row))
    await svc.apply(s, challenge_id, [t], "USER", svc.now_utc())
    return Response(status_code=204)


class PausesIn(BaseModel):
    dates: list[date] = Field(min_length=1)


@router.post("/arena/challenges/{challenge_id}/me/pauses")
async def add_pauses(
    challenge_id: uuid.UUID,
    body: PausesIn,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    p = await _me(s, challenge_id, u, lock=True)
    if row.state not in ("ACTIVE",):
        raise ApiError(
            409,
            "challenge_closed" if row.state in ("GRACE", "PROVISIONAL", "FINAL") else "invalid_state",
            "Pauses aren't possible now",
        )
    tz = p.timezone or u.timezone
    today = svc.local_today(tz)
    c = await svc.consts(s, row.scoring_version)
    await svc.recompute(s, row, p, c)
    counted_today = (
        await s.execute(
            text(
                "select coalesce(counted_amount,0) > 0 from arena.daily_credits where participant_id=:p and local_date=:d"
            ),
            {"p": p.id, "d": today},
        )
    ).scalar() or False
    new = _e(
        sm.add_pauses,
        await svc.engine_participant(s, p),
        await svc.engine_challenge(s, row),
        set(body.dates),
        today,
        counted_today,
        c,
    )
    for d in new:
        await s.execute(
            text(
                "insert into arena.participant_pauses (participant_id, local_date) values (:p,:d)"
                " on conflict (participant_id, local_date) do update set cancelled_at = null"
            ),
            {"p": p.id, "d": d},
        )
    await svc.recompute(s, row, await _me(s, challenge_id, u), c)
    return await _participant_out(s, await _me(s, challenge_id, u), row)


@router.delete("/arena/challenges/{challenge_id}/me/pauses/{day}", status_code=204)
async def cancel_pause(
    challenge_id: uuid.UUID,
    day: date,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    p = await _me(s, challenge_id, u, lock=True)
    _e(sm.cancel_pause, await svc.engine_participant(s, p), day, svc.local_today(p.timezone or u.timezone))
    await s.execute(
        text("update arena.participant_pauses set cancelled_at=now() where participant_id=:p and local_date=:d"),
        {"p": p.id, "d": day},
    )
    await svc.recompute(s, row, await _me(s, challenge_id, u), await svc.consts(s, row.scoring_version))
    return Response(status_code=204)


class SharingIn(BaseModel):
    share_activity_list: bool | None = None
    share_crew_contribution: bool | None = None


@router.put("/arena/challenges/{challenge_id}/me/sharing")
async def update_sharing(
    challenge_id: uuid.UUID,
    body: SharingIn,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    p = await _me(s, challenge_id, u, lock=True)
    if p.is_minor_at_join and (body.share_activity_list or body.share_crew_contribution):
        raise ApiError(403, "sharing_not_allowed_for_minor", "Sharing stays off")  # R-MIN-2
    await s.execute(
        text(
            "update arena.participants set share_activity_list=coalesce(:a, share_activity_list),"
            " share_crew_contribution=coalesce(:c, share_crew_contribution), updated_at=now() where id=:p"
        ),
        {"a": body.share_activity_list, "c": body.share_crew_contribution, "p": p.id},
    )
    return await _participant_out(s, await _me(s, challenge_id, u), row)


@router.get("/arena/challenges/{challenge_id}/me/days")
async def my_days(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    p = await _me(s, challenge_id, u)
    if row.state in ("ACTIVE", "GRACE") and p.state in ("ACTIVE", "PAUSED"):
        await svc.recompute(s, row, p, await svc.consts(s, row.scoring_version))
    credits = await s.execute(
        text("select * from arena.daily_credits where participant_id=:p order by challenge_day"), {"p": p.id}
    )
    items = await s.execute(
        text(
            "select c.challenge_day, c.activity_id, c.steps_day, c.amount, c.status, c.markers, a.activity_type,"
            " a.started_at from arena.contributions c left join track.activities a on a.id=c.activity_id"
            " where c.participant_id=:p order by c.challenge_day, a.started_at"
        ),
        {"p": p.id},
    )
    by_day: dict[int, list] = {}
    for it in items.all():
        by_day.setdefault(it.challenge_day, []).append(
            {
                "activity_id": str(it.activity_id) if it.activity_id else None,
                "activity_type": it.activity_type,
                "started_at": _iso(it.started_at),
                "amount": _f(it.amount),
                "status": it.status,
                "markers": list(it.markers),
            }
        )
    return [
        {
            "challenge_day": d.challenge_day,
            "local_date": d.local_date.isoformat(),
            "raw_amount": _f(d.raw_amount),
            "counted_amount": _f(d.counted_amount),
            "held_amount": _f(d.held_amount),
            "is_paused": d.is_paused,
            "qualifies": d.qualifies if row.mode != "PERSONAL_GOAL_RACE" else None,
            "steps_overlap_corrected": d.steps_overlap_corrected,
            "late_sync": any("LATE_SYNC" in i["markers"] for i in by_day.get(d.challenge_day, [])),
            "items": by_day.get(d.challenge_day, []),
        }
        for d in credits.all()
    ]


# ------------------------------------------------------------------ board & results


async def _names(s: AsyncSession, user_ids) -> dict:
    ids = [x for x in user_ids if x is not None]
    if not ids:
        return {}
    rows = await s.execute(text("select id, display_name from identity.users where id = any(:i)"), {"i": ids})
    return {r.id: (r.display_name or "").strip() for r in rows}


def _initials(name: str) -> str | None:
    return "".join(w[0] for w in name.split()[:2]).upper() or None


async def _entry(s, row, p, viewer_pid, completion, rank, markers, names) -> dict:
    """BoardEntry projection (API_CONTRACT §4). Fields a viewer may not see are omitted."""
    name = names.get(p.user_id) or ("Former member" if p.user_id is None else "")
    rule = await svc.qualifying_rule(s, p.id)
    self_view = viewer_pid == p.id
    shown = [m for m in markers if m != "LATE_SYNC"]
    if p.is_minor_at_join and not self_view:
        shown = [m for m in shown if m != "SELF_CONFIRMED"]  # R-MIN-5
    pauses = await svc.pauses_of(s, p.id)
    unit_metric = rule.metric if (rule and p.metric == "QUALIFYING_DAYS") else p.metric
    e = {
        "participant_id": str(p.id),
        "display_name": name,
        "initials": _initials(name),
        "is_me": self_view,
        "metric": p.metric,
        "completion": float(min(Decimal(1), completion)),
        "par_week": _f(p.par_value),
        "unit": svc.METRIC_UNIT.get(unit_metric or "", None),
        "weekly_target_days": rule.weekly_target_days if (rule and row.mode == "CONSISTENCY") else None,
        "paused_days_count": len(pauses),
        "late_join_day": (p.window_start_date - row.start_date).days + 1
        if p.window_start_date and p.window_start_date > row.start_date
        else None,
        "state": p.state,
        "markers": shown,
        "rank_group": rank,
    }
    if p.is_minor_at_join and not self_view:
        # R-MIN-2 / D-069: others see a 16–17-year-old's %, rank, outcome and markers only. An allowlist,
        # so a field added to BoardEntry later stays hidden by default (no pause count, no late-join day).
        e = {k: e[k] for k in MINOR_ROW_KEYS_FOR_OTHERS}
    return e


# What another viewer may receive on a minor's board row; callers add `state` and `outcome` (R-MIN-2, D-069).
MINOR_ROW_KEYS_FOR_OTHERS = (
    "participant_id",
    "display_name",
    "initials",
    "is_me",
    "completion",
    "markers",
    "rank_group",
    "state",
)


async def _live_individual(s, row, parts, c):
    st, _, reason = await svc.standings(s, row, parts, c)
    return st, reason


@router.get("/arena/challenges/{challenge_id}/board")
async def board(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    parts = await svc.participant_rows(s, challenge_id)
    me = next((p for p in parts if p.user_id == u.id), None)
    in_challenge = me is not None and me.state not in ("EXPIRED",)
    c = await svc.consts(s, row.scoring_version)
    hidden = await social.hidden_ids_for(s, u.id)
    parts = [p for p in parts if p.user_id not in hidden]
    names = await _names(s, [p.user_id for p in parts])
    final = row.state in ("PROVISIONAL", "FINAL")
    if not in_challenge and row.state != "FINAL":
        raise ApiError(404, "not_found", "Not found")  # other Crew members: final outcome only (OD-12)
    if row.state in ("ACTIVE", "GRACE"):
        for p in parts:
            if p.state in ("ACTIVE", "PAUSED"):
                await svc.recompute(s, row, p, c)
    base = {"mode": row.mode, "challenge_id": str(row.id), "state": row.state, "updated_at": svc.now_utc().isoformat()}
    if row.mode == "CREW_GOAL":
        return await _crew_board(s, row, parts, me, names, c, base, final)
    if final:
        res = await _latest_results(s, row)
        rows = []
        for r in res:
            p = next((x for x in parts if x.id == r.participant_id), None)
            if p is None:
                continue
            e = await _entry(
                s, row, p, me.id if me else None, svc._dec(r.completion), r.rank_group, list(r.markers), names
            )
            e["outcome"] = r.outcome
            if not in_challenge:  # final outcome only
                e = {k: e[k] for k in ("participant_id", "display_name", "initials", "completion", "rank_group")}
                e["outcome"] = r.outcome
            rows.append(e)
        outcome = (
            await s.execute(
                text(
                    "select outcome from arena.challenge_results where challenge_id=:c order by"
                    " (result_kind='FINAL') desc, revision desc limit 1"
                ),
                {"c": row.id},
            )
        ).scalar()
        return {**base, "outcome": outcome, "entries": _sort_entries(rows)}
    st, _ = await _live_individual(s, row, parts, c)
    by = {x.participant_id: x for x in st}
    entries = []
    for p in parts:
        if p.state not in ("JOINED", "READY", "ACTIVE", "PAUSED", "WITHDRAWN_HEALTH", "FINISHED"):
            continue
        x = by.get(str(p.id))
        markers = await svc.markers_for(s, row, p)
        e = await _entry(
            s, row, p, me.id if me else None, x.score if x else Decimal(0), x.rank if x else None, markers, names
        )
        e["state"] = sm.derived_state(await svc.engine_participant(s, p), svc.local_today(p.timezone or "UTC"))
        entries.append(e)
    return {**base, "entries": _sort_entries(entries)}


def _sort_entries(entries: list[dict]) -> list[dict]:
    return sorted(
        entries,
        key=lambda e: (
            e.get("rank_group") is None,
            e.get("rank_group") or 0,
            -e.get("completion", 0),
            e["display_name"],
        ),
    )


async def _latest_results(s, row):
    kind = "FINAL" if row.state == "FINAL" else "PROVISIONAL"
    rows = await s.execute(
        text(
            "select * from arena.results where challenge_id=:c and result_kind=:k and revision ="
            " (select max(revision) from arena.results where challenge_id=:c and result_kind=:k)"
        ),
        {"c": row.id, "k": kind},
    )
    return rows.all()


async def _crew_board(s, row, parts, me, names, c, base, final):
    _, crew, _ = await svc.standings(s, row, parts, c)
    reached_day = None
    outcome = None
    progress, goal = crew.progress, crew.goal
    if final:
        cr = (
            await s.execute(
                text(
                    "select * from arena.challenge_results where challenge_id=:c order by (result_kind='FINAL') desc,"
                    " revision desc limit 1"
                ),
                {"c": row.id},
            )
        ).one_or_none()
        if cr:
            outcome, progress, goal, reached_day = (
                cr.outcome,
                svc._dec(cr.crew_progress or 0),
                svc._dec(cr.crew_target_g or 0),
                cr.reached_on_day,
            )
    elif crew.reached_on is not None:
        reached_day = (crew.reached_on - row.start_date).days + 1
    elif goal > 0 and crew.outcome != "NO_RESULT":
        progress = min(Decimal(1), sum((m.counted for m in crew.members), Decimal(0)) / goal)
    mres = {m.participant_id: m for m in crew.members}
    members = []
    for p in parts:
        if p.state in ("EXPIRED",) or (p.state == "REMOVED" and str(p.id) not in mres):
            continue
        name = names.get(p.user_id) or "Former member"
        status = {
            "WITHDRAWN_HEALTH": "STEPPED_BACK",
            "LEFT": "LEFT",
            "REMOVED": "LEFT",
        }.get(p.state, "PARTICIPATING")
        if (
            p.state in ("ACTIVE", "PAUSED")
            and sm.derived_state(await svc.engine_participant(s, p), svc.local_today(p.timezone or "UTC")) == "PAUSED"
        ):
            status = "PAUSED"
        if p.state in ("JOINED", "READY"):
            status = "SETTING_UP" if p.state == "JOINED" else "READY"
        m = {
            "participant_id": str(p.id),
            "display_name": name,
            "initials": _initials(name),
            "status": status,
            "is_me": me is not None and me.id == p.id,
        }
        r = mres.get(str(p.id))
        self_view = me is not None and me.id == p.id
        if r is not None and r.member_cap > 0 and (self_view or (p.share_crew_contribution and not p.is_minor_at_join)):
            # A-20 (Brand R2-1): amounts in the goal's unit, never a percentage of a cap.
            m["contribution"] = float(r.counted)
        if r is not None and self_view:
            m["share"] = float(r.share)
            m["capped"] = r.member_cap > 0 and r.counted >= r.member_cap  # R2-2: cap note only once reached
        members.append(m)
    unit = svc.METRIC_UNIT.get(row.crew_metric or "", None)
    return {
        **base,
        "unit": unit,
        "crew_progress": float(min(Decimal(1), progress)),
        "crew_target_g": float(goal),
        "reached_on_day": reached_day,
        "outcome": outcome,
        "members": members,
    }


@router.get("/arena/challenges/{challenge_id}/results")
async def results(
    challenge_id: uuid.UUID,
    version: int | None = None,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    if row.state not in ("PROVISIONAL", "FINAL"):
        raise ApiError(409, "invalid_state", "Results aren't ready yet")
    b = await board(challenge_id, u, s)
    return {
        "challenge_id": str(row.id),
        "status": row.state,
        "result_version": row.result_version,
        "provisional_revision": row.provisional_revision,
        **{k: v for k, v in b.items() if k != "state"},
    }


@router.get("/arena/challenges/{challenge_id}/scoring-rules")
async def scoring_rules(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    c = await svc.consts(s, row.scoring_version)
    keys = {
        "PERSONAL_GOAL_RACE": ["rules.pgr.par", "rules.pgr.cap", "rules.pgr.completion", "rules.pgr.ties"],
        "CONSISTENCY": ["rules.cons.threshold", "rules.cons.weeks", "rules.cons.ties"],
        "CREW_GOAL": ["rules.crew.goal", "rules.crew.cap", "rules.crew.together"],
    }[row.mode]
    return {
        "rule_version": row.rule_version,
        "scoring_version": row.scoring_version,
        "copy_keys": keys,
        "constants": {
            "daily_cap_m": c.daily_cap_m,
            "daily_cap_h": c.daily_cap_h,
            "pause_share": c.pause_share,
            "grace_hours": c.grace_hours,
            "dispute_window_hours": c.dispute_window_hours,
            "crew_member_cap_c": c.crew_member_cap_c,
        },
    }


# ------------------------------------------------------------------ disputes


class DisputeIn(BaseModel):
    participant_id: uuid.UUID
    target_type: Literal["CONTRIBUTION", "PAR"]
    contribution_id: uuid.UUID | None = None
    reason: Literal["IMPLAUSIBLE", "DUPLICATE", "WRONG_TYPE", "OTHER"]
    note: str | None = Field(default=None, max_length=200)


@router.post("/arena/challenges/{challenge_id}/disputes", status_code=201)
async def open_dispute(
    challenge_id: uuid.UUID,
    body: DisputeIn,
    response: Response,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u, lock=True)
    me = await _me(s, challenge_id, u, lock=True)
    owner = (
        await s.execute(
            text("select * from arena.participants where id=:p and challenge_id=:c"),
            {"p": body.participant_id, "c": str(challenge_id)},
        )
    ).one_or_none()
    if owner is None:
        raise ApiError(422, "invalid_target", "Not in this challenge")
    ref = str(body.contribution_id) if body.target_type == "CONTRIBUTION" else str(owner.id)
    if body.target_type == "CONTRIBUTION":
        ok = (
            await s.execute(
                text("select 1 from arena.contributions where participant_id=:p and activity_id=:a"),
                {"p": owner.id, "a": body.contribution_id},
            )
        ).first()
        if not ok:
            raise ApiError(422, "invalid_target", "Not a counted entry")
    counts = (
        await s.execute(
            text(
                "select (select count(*) from arena.disputes where challenge_id=:c and flagger_participant_id=:f),"
                " (select count(*) from arena.disputes where challenge_id=:c and owner_participant_id=:o)"
            ),
            {"c": str(challenge_id), "f": me.id, "o": owner.id},
        )
    ).one()
    c = await svc.consts(s, row.scoring_version)
    dec = _e(
        trust.open_dispute,
        trust.DisputeRequest(
            flagger_participant_id=str(me.id),
            flagger_state=me.state,
            owner_participant_id=str(owner.id),
            owner_is_minor=owner.is_minor_at_join,
            challenge_state=row.state,
            now=svc.now_utc(),
            dispute_window_ends_at=row.dispute_window_ends_at,
            flags_by_flagger=counts[0],
            flags_received_by_owner=counts[1],
        ),
        c,
    )
    if dec.route == "MODERATION":
        await s.execute(
            text(
                "insert into moderation.reports (id, reporter_id, target_type, target_id, reason)"
                " values (:i,:u,'DISPUTE_NOTE',:t,'OTHER') on conflict do nothing"
            ),
            {"i": uuid.uuid7(), "u": u.id, "t": owner.id},
        )
        response.status_code = 202
        return {"routed": "MODERATION"}
    did = uuid.uuid7()
    await s.execute(
        text(
            "insert into arena.disputes (id, challenge_id, flagger_participant_id, owner_participant_id, target_type,"
            " target_ref, reason, note, hide_flagger_identity) values (:i,:c,:f,:o,:t,:r,:re,:n,:h)"
        ),
        {
            "i": did,
            "c": str(challenge_id),
            "f": me.id,
            "o": owner.id,
            "t": body.target_type,
            "r": ref,
            "re": body.reason,
            "n": body.note,
            "h": dec.hide_flagger_identity,
        },
    )
    await svc.audit(
        s,
        challenge_id,
        "DISPUTE_OPENED",
        "USER",
        object_type="DISPUTE",
        object_id=did,
        rule_id="R-DISP-1",
        decision=dec.route,
        actor=u.id,
    )
    return {"id": str(did), "state": "OPEN"}


@router.get("/arena/challenges/{challenge_id}/disputes")
async def list_disputes(
    challenge_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    row = await _visible_challenge(s, challenge_id, u)
    me = await _me(s, challenge_id, u)
    rows = await s.execute(
        text(
            "select d.*, o.is_minor_at_join owner_minor, f.user_id flagger_user_id from arena.disputes d"
            " join arena.participants o on o.id=d.owner_participant_id"
            " join arena.participants f on f.id=d.flagger_participant_id"
            " where d.challenge_id=:c order by d.created_at"
        ),
        {"c": str(challenge_id)},
    )
    ds = rows.all()
    # R-DISP-2 + D-033 (Challenge F-2): the flagged adult owner sees who flagged them, by display name only
    # (never a user id). A minor owner never does (R-MIN-5); the creator and other members never do.
    named = [d.flagger_user_id for d in ds if d.owner_participant_id == me.id and not d.owner_minor]
    names = await _names(s, named)
    hidden = await social.hidden_ids_for(s, u.id) if named else set()
    out = []
    for d in ds:
        mine_f, mine_o = d.flagger_participant_id == me.id, d.owner_participant_id == me.id
        is_creator = row.created_by == u.id
        if not (mine_f or mine_o or (is_creator and not d.owner_minor)):
            continue  # R-MIN-5: a minor's flags are shown only to them
        flagger_name = None
        if mine_o and not d.owner_minor and d.flagger_user_id not in hidden:
            flagger_name = names.get(d.flagger_user_id) or None
        out.append(
            {
                "id": str(d.id),
                "flagger_display_name": flagger_name,
                "target_type": d.target_type,
                "target_ref": d.target_ref,
                "state": d.state,
                "reason": d.reason,
                "owner_note": d.owner_note,
                "is_mine_as_flagger": mine_f,
                "is_mine_as_owner": mine_o,
                "owner_participant_id": str(d.owner_participant_id),
            }
        )
    return out


class RespondIn(BaseModel):
    action: Literal["keep", "remove"]
    note: str | None = Field(default=None, max_length=200)


@router.post("/arena/disputes/{dispute_id}/respond")
async def respond(
    dispute_id: uuid.UUID,
    body: RespondIn,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    d = (await s.execute(text("select * from arena.disputes where id=:i"), {"i": dispute_id})).one_or_none()
    if d is None:
        raise ApiError(404, "not_found", "Not found")
    row = await _visible_challenge(s, d.challenge_id, u, lock=True)
    me = await _me(s, d.challenge_id, u)
    if d.owner_participant_id != me.id:
        raise ApiError(403, "not_owner", "Only the owner can respond")
    if d.state not in ("OPEN", "OWNER_RESPONDED") or row.state not in ("ACTIVE", "GRACE", "PROVISIONAL"):
        raise ApiError(409, "dispute_window_closed", "This dispute is closed")
    if row.state == "PROVISIONAL" and svc.now_utc() >= row.dispute_window_ends_at:
        raise ApiError(409, "dispute_window_closed", "This dispute is closed")
    if body.action == "keep":
        await s.execute(
            text("update arena.disputes set state='OWNER_RESPONDED', owner_note=:n, updated_at=now() where id=:i"),
            {"n": body.note, "i": dispute_id},
        )
        return {"state": "OWNER_RESPONDED"}
    if d.target_type != "CONTRIBUTION":
        raise ApiError(422, "invalid_target", "Only an entry can be removed")
    await s.execute(
        text("update arena.disputes set state='RESOLVED_WITHDRAWN_BY_OWNER', updated_at=now() where id=:i"),
        {"i": dispute_id},
    )
    c = await svc.consts(s, row.scoring_version)
    if row.state == "PROVISIONAL":  # C-T12: unfreeze that day, recompute, new provisional revision
        await s.execute(
            text(
                "update arena.daily_credits set frozen_at=null where participant_id=:p and challenge_day in"
                " (select challenge_day from arena.contributions where participant_id=:p and activity_id=:a)"
            ),
            {"p": me.id, "a": uuid.UUID(d.target_ref)},
        )
        await svc.recompute(s, row, me, c)
        t12 = _e(sm.dispute_removal, await svc.engine_challenge(s, row), svc.now_utc())  # key C-T12#<rev>
        await svc.apply(s, row.id, [t12], "USER", svc.now_utc())
    else:
        await svc.recompute(s, row, me, c)
    return {"state": "RESOLVED_WITHDRAWN_BY_OWNER"}


@router.post("/arena/disputes/{dispute_id}/withdraw")
async def withdraw(
    dispute_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    d = (await s.execute(text("select * from arena.disputes where id=:i"), {"i": dispute_id})).one_or_none()
    if d is None:
        raise ApiError(404, "not_found", "Not found")
    await _visible_challenge(s, d.challenge_id, u)
    me = await _me(s, d.challenge_id, u)
    if d.flagger_participant_id != me.id:
        raise ApiError(403, "not_flagger", "Only the flagger can withdraw")
    if d.state not in ("OPEN", "OWNER_RESPONDED"):
        raise ApiError(409, "invalid_state", "Already closed")
    await s.execute(
        text("update arena.disputes set state='RESOLVED_DISMISSED_BY_FLAGGER', updated_at=now() where id=:i"),
        {"i": dispute_id},
    )
    return {"state": "RESOLVED_DISMISSED_BY_FLAGGER"}


# ------------------------------------------------------------------ holds & appeals

HOLD_COPY = {"O-5": "hold.same_workout"}


@router.get("/arena/me/holds")
async def my_holds(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")):
    rows = await s.execute(
        text("select * from arena.activity_holds where user_id=:u and state='OPEN' order by opened_at"), {"u": u.id}
    )
    return [
        {
            "id": str(h.id),
            "activity_id": h.record_id,
            "rule": h.rule,
            "copy_key": HOLD_COPY.get(h.rule, "hold.check"),
            "state": h.state,
            "opened_at": _iso(h.opened_at),
        }
        for h in rows
    ]


@router.post("/arena/me/holds/{hold_id}/confirm")
async def confirm_hold(
    hold_id: uuid.UUID, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    h = (
        await s.execute(
            text("select * from arena.activity_holds where id=:i and user_id=:u for update"), {"i": hold_id, "u": u.id}
        )
    ).one_or_none()
    if h is None:
        raise ApiError(404, "not_found", "Not found")
    if h.state != "OPEN":
        raise ApiError(409, "invalid_state", "Already resolved")
    await s.execute(
        text("update arena.activity_holds set state='CONFIRMED_BY_OWNER', resolved_at=now() where id=:i"),
        {"i": hold_id},
    )
    days = [
        r[0].date()
        for r in await s.execute(
            text("select resolved_at from arena.activity_holds where user_id=:u and state='CONFIRMED_BY_OWNER'"),
            {"u": u.id},
        )
    ]
    until = trust.attachment_required(days, datetime.now(UTC).date())
    if until:
        await s.execute(
            text(
                "insert into arena.user_integrity_state (user_id, attachment_required_until) values (:u,:t)"
                " on conflict (user_id) do update set attachment_required_until=:t"
            ),
            {"u": u.id, "t": datetime.combine(until, datetime.min.time(), UTC)},
        )
    await svc.audit(
        s,
        None,
        "HOLD_CONFIRMED",
        "USER",
        object_type="HOLD",
        object_id=hold_id,
        rule_id=h.rule,
        decision="CONFIRMED_BY_OWNER",
        actor=u.id,
    )
    return {"state": "CONFIRMED_BY_OWNER"}


class AppealIn(BaseModel):
    object_type: Literal["HOLD", "PLATFORM_ACTION"]
    object_id: uuid.UUID
    note: str | None = Field(default=None, max_length=500)


@router.post("/arena/appeals", status_code=201)
async def create_appeal(
    body: AppealIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    if body.object_type == "HOLD":
        own = (
            await s.execute(
                text("select 1 from arena.activity_holds where id=:i and user_id=:u"), {"i": body.object_id, "u": u.id}
            )
        ).first()
        if not own:
            raise ApiError(404, "not_found", "Not found")
    res = await s.execute(
        text(
            "insert into arena.appeals (id, user_id, object_type, object_id) values (:i,:u,:t,:o)"
            " on conflict (user_id, object_type, object_id) do nothing"
        ),
        {"i": uuid.uuid7(), "u": u.id, "t": body.object_type, "o": body.object_id},
    )
    if res.rowcount == 0:
        raise ApiError(409, "appeal_exists", "You've already appealed this")
    return {"state": "OPEN"}


# ------------------------------------------------------------------ DEV: scheduler tick (never mounted in prod)


class TickIn(BaseModel):
    now: datetime | None = None
    challenge_id: uuid.UUID | None = None


@internal_router.post("/tick")
async def dev_tick(body: TickIn | None = None, s: AsyncSession = Depends(get_session, scope="function")):
    body = body or TickIn()
    return await svc.tick(s, body.now, body.challenge_id)
