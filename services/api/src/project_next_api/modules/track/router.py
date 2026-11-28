"""Track API (openapi-v1.draft.yaml §Track)."""

import json
import uuid
from datetime import UTC, date, datetime, timedelta
from typing import Literal
from zoneinfo import ZoneInfo

from fastapi import APIRouter, Depends, Header, Response
from pydantic import BaseModel, Field, model_validator
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.consent import has_consent, require_consent
from project_next_api.core.db import get_session
from project_next_api.core.errors import ApiError
from project_next_api.core.security import CurrentUser, current_user
from project_next_api.modules.progression.service import constants as xp_constants
from project_next_api.modules.track import gps, overlap
from project_next_api.modules.track import service as svc

router = APIRouter(prefix="/track", tags=["Track"])

# ANTI_CHEAT Part 6 rate limits [C3] (D-073 G-7): same values for minors. Counted per local calendar day
# (profile timezone, or the PTZ inside a challenge) and reset at local midnight. Only manual creates and
# manual edits count; health imports and deletes never do. One neutral code: `daily_limit_reached`.
MANUAL_CREATES_PER_DAY = 10
MANUAL_EDITS_PER_DAY = 20


def _now() -> datetime:
    """Request time; a seam so tests can place entries inside a simulated challenge window."""
    return datetime.now(UTC)


async def _limit_timezone(s: AsyncSession, user_id, profile_tz: str) -> str:
    from project_next_api.modules.arena import service as arena

    return await arena.active_ptz(s, user_id) or profile_tz or "UTC"


async def _used_today(s: AsyncSession, u: CurrentUser, sql: str) -> int:
    """Count the user's rows whose timestamp falls on today's local date (`:tz`, `:day` bound here)."""
    tz = await _limit_timezone(s, u.id, u.timezone)
    day = _now().astimezone(ZoneInfo(tz)).date()
    return (await s.execute(text(sql), {"u": u.id, "tz": tz, "day": day})).scalar()


def _daily_limit() -> ApiError:
    return ApiError(429, "daily_limit_reached", "Daily limit reached")


def _check_entry_time(c: dict, started_at: datetime, now: datetime) -> None:
    if started_at < now - timedelta(hours=int(c["backdate_hours"])):  # D-059: rolling 48 h
        raise ApiError(422, "backdate_limit_exceeded", "This is too far in the past to add")
    if started_at > now + timedelta(minutes=5):
        raise ApiError(422, "activity_in_future", "This starts in the future")


class ActivityInput(BaseModel):
    activity_type: str = Field(min_length=1, max_length=60)
    started_at: datetime
    ended_at: datetime
    timezone: str
    distance_m: float | None = Field(default=None, ge=0)

    @model_validator(mode="after")
    def _order(self):
        if self.ended_at <= self.started_at:
            raise ValueError("ended_at must be after started_at")
        return self


class ManualActivityInput(ActivityInput):
    # ANTI_CHEAT Part 4: required while the 2-confirmed-holds rule is active. Storage is EQ-5 (pending),
    # so this is an opaque client reference for now.
    attachment_ref: str | None = Field(default=None, max_length=200)


class DeviceActivityInput(ActivityInput):
    source: Literal["DEVICE:healthkit", "DEVICE:health_connect"]
    source_id: str
    origin_app: str | None = None
    has_workout_summary: bool = False


class StepSampleInput(BaseModel):
    source: Literal["DEVICE:healthkit", "DEVICE:health_connect"]
    source_device_key: str | None = None
    source_id: str
    started_at: datetime
    ended_at: datetime
    steps: float = Field(ge=0)


def _out(r) -> dict:
    return {
        "id": str(r.id),
        "source": r.source,
        "source_id": r.source_id,
        "activity_type": r.activity_type,
        "activity_family": r.activity_family,
        "started_at": r.started_at.isoformat(),
        "ended_at": r.ended_at.isoformat(),
        "duration_s": r.duration_s,
        "distance_m": float(r.distance_m) if r.distance_m is not None else None,
        "trust": r.trust,
        "merged_into_id": str(r.merged_into_id) if r.merged_into_id else None,
        "overlap_flags": list(r.overlap_flags),
        "hold_reason": r.hold_reason,
        "version": r.version,
    }


async def _get(s, user_id, aid):
    r = (
        await s.execute(
            text("select * from track.activities where id=:i and user_id=:u and deleted_at is null"),
            {"i": aid, "u": user_id},
        )
    ).one_or_none()
    if r is None:
        raise ApiError(404, "not_found", "Activity not found")
    return r


@router.get("/config")
async def track_config(
    u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    """Values the app needs for manual entries; read from the scoring constants, never duplicated in the app."""
    c = await xp_constants(s)
    return {"backdate_hours": int(c["backdate_hours"])}


@router.get("/activities")
async def list_activities(
    frm: datetime | None = None,
    to: datetime | None = None,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    rows = (
        await s.execute(
            text(
                "select * from track.activities where user_id=:u and deleted_at is null"
                " and (cast(:f as timestamptz) is null or started_at >= :f) and (cast(:t as timestamptz) is null or started_at < :t)"
                " order by started_at desc limit 200"
            ),
            {"u": u.id, "f": frm, "t": to},
        )
    ).all()
    return [_out(r) for r in rows]


@router.post("/activities", status_code=201)
async def create_manual(
    body: ManualActivityInput,
    response: Response,
    idempotency_key: str | None = Header(default=None, max_length=100),
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    now = _now()
    if idempotency_key:  # ADV-24: a replay returns the original entry; one activity, one XP transaction
        source_id = f"idem:{idempotency_key}"
        prev = (
            await s.execute(
                text("select * from track.activities where user_id=:u and source='MANUAL' and source_id=:k"),
                {"u": u.id, "k": source_id},
            )
        ).one_or_none()
        if prev is not None:
            if (prev.activity_type, prev.started_at, prev.ended_at) != (
                body.activity_type,
                body.started_at,
                body.ended_at,
            ):
                raise ApiError(422, "idempotency_key_reused", "This key was used for a different entry")
            return _out(prev)
    else:
        source_id = None
    required_until = (
        await s.execute(
            text("select attachment_required_until from arena.user_integrity_state where user_id=:u"), {"u": u.id}
        )
    ).scalar()
    if required_until is not None and required_until > now and not body.attachment_ref:
        raise ApiError(422, "attachment_required", "Add a photo or screenshot for this entry")
    c = await xp_constants(s)
    _check_entry_time(c, body.started_at, now)
    created = await _used_today(
        s,
        u,
        "select count(*) from track.activities where user_id=:u and source='MANUAL'"
        " and (created_at at time zone :tz)::date = :day",
    )
    if created >= MANUAL_CREATES_PER_DAY:
        raise _daily_limit()
    aid = svc.new_id()
    await s.execute(
        text(
            "insert into track.activities (id, user_id, source, source_id, activity_type, activity_family,"
            " family_rule_version, started_at, ended_at, timezone, duration_s, distance_m, trust)"
            " values (:i,:u,'MANUAL',:sid,:t,:fam,:rv,:s,:e,:tz,:dur,:dist,'SELF_REPORTED')"
        ),
        {
            "i": aid,
            "u": u.id,
            "sid": source_id,
            "t": body.activity_type,
            "fam": overlap.family_of(body.activity_type),
            "rv": overlap.RULE_VERSION,
            "s": body.started_at,
            "e": body.ended_at,
            "tz": body.timezone,
            "dur": int((body.ended_at - body.started_at).total_seconds()),
            "dist": body.distance_m,
        },
    )
    await svc.regroup(s, u.id, body.started_at, body.ended_at, u.timezone, u.is_minor)
    return _out(await _get(s, u.id, aid))


@router.patch("/activities/{aid}")
async def update_activity(
    aid: str,
    body: ActivityInput,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    """updateActivity (ANTI_CHEAT Part 5): a manual entry gets a new version, the previous one is kept in
    track.activity_versions, and the arena recomputes the affected days on its next pass (R-ACT-4)."""
    r = await _get(s, u.id, aid)
    if r.source != "MANUAL":
        raise ApiError(409, "invalid_state", "Device activities are edited on the device")
    new = (body.activity_type, body.started_at, body.ended_at, body.timezone, body.distance_m)
    old = (
        r.activity_type,
        r.started_at,
        r.ended_at,
        r.timezone,
        float(r.distance_m) if r.distance_m is not None else None,
    )
    if new == old:
        return _out(r)  # nothing changed: no version, not counted
    _check_entry_time(await xp_constants(s), body.started_at, _now())
    edits = await _used_today(
        s,
        u,
        "select count(*) from track.activity_versions where user_id=:u and (changed_at at time zone :tz)::date = :day",
    )
    if edits >= MANUAL_EDITS_PER_DAY:
        raise _daily_limit()
    await s.execute(
        text(
            "insert into track.activity_versions (activity_id, version, user_id, activity_type, activity_family,"
            " started_at, ended_at, timezone, duration_s, distance_m, change_source)"
            " select id, version, user_id, activity_type, activity_family, started_at, ended_at, timezone,"
            " duration_s, distance_m, 'USER_EDIT' from track.activities where id=:i"
        ),
        {"i": r.id},
    )
    await s.execute(
        text(
            "update track.activities set activity_type=:t, activity_family=:fam, family_rule_version=:rv,"
            " started_at=:s, ended_at=:e, timezone=:tz, duration_s=:dur, distance_m=:dist,"
            " version=version+1, updated_at=now() where id=:i"
        ),
        {
            "i": r.id,
            "t": body.activity_type,
            "fam": overlap.family_of(body.activity_type),
            "rv": overlap.RULE_VERSION,
            "s": body.started_at,
            "e": body.ended_at,
            "tz": body.timezone,
            "dur": int((body.ended_at - body.started_at).total_seconds()),
            "dist": body.distance_m,
        },
    )
    from project_next_api.modules.arena import service as arena  # the engine owns holds (ANTI_CHEAT Part 2)

    await arena.on_activity_edited(s, r.id)
    await svc.regroup(
        s, u.id, min(r.started_at, body.started_at), max(r.ended_at, body.ended_at), u.timezone, u.is_minor
    )
    return _out(await _get(s, u.id, aid))


@router.delete("/activities/{aid}", status_code=204)
async def delete_activity(
    aid: str, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    r = await _get(s, u.id, aid)
    await s.execute(text("update track.activities set deleted_at=now() where id=:i"), {"i": r.id})
    # D-076 / GPS_RECORDING §4.3: deleting the activity hard-deletes its route.
    await s.execute(text("delete from track.gps_routes where activity_id=:i"), {"i": r.id})
    from project_next_api.modules.arena import service as arena  # the engine owns holds (ANTI_CHEAT Part 2)

    await arena.on_activity_deleted(s, r.id)
    await svc.regroup(s, u.id, r.started_at, r.ended_at, u.timezone, u.is_minor)
    return Response(status_code=204)


@router.post("/activities/{aid}/same-workout")
async def answer_same_workout(
    aid: str,
    body: dict,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    if not isinstance(body.get("same"), bool):
        raise ApiError(422, "validation_failed", "`same` must be a boolean")
    r = await _get(s, u.id, aid)
    if r.source != "MANUAL":
        raise ApiError(409, "invalid_state", "Only manual entries can be answered")
    await s.execute(
        text("update track.activities set same_workout_answer=:a where id=:i"), {"a": body["same"], "i": r.id}
    )
    await svc.regroup(s, u.id, r.started_at, r.ended_at, u.timezone, u.is_minor)
    return _out(await _get(s, u.id, aid))


@router.post("/device-activities/batch")
async def import_device_activities(
    body: dict, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    items = [DeviceActivityInput.model_validate(i) for i in body.get("items", [])][:500]
    if items:
        await require_consent(s, u.id, "HEALTH_WORKOUTS")
        if any(i.distance_m is not None for i in items):
            await require_consent(s, u.id, "HEALTH_DISTANCE")
    res = {"inserted": 0, "updated": 0, "unchanged": 0, "rejected": []}
    if not items:
        return res
    for it in items:
        prev = (
            await s.execute(
                text(
                    "select id, started_at, ended_at, activity_type, distance_m, has_workout_summary from track.activities"
                    " where user_id=:u and source=:src and source_id=:sid"
                ),
                {"u": u.id, "src": it.source, "sid": it.source_id},
            )
        ).one_or_none()
        params = {
            "u": u.id,
            "src": it.source,
            "sid": it.source_id,
            "oa": it.origin_app,
            "t": it.activity_type,
            "fam": overlap.family_of(it.activity_type),
            "rv": overlap.RULE_VERSION,
            "s": it.started_at,
            "e": it.ended_at,
            "tz": it.timezone,
            "dur": int((it.ended_at - it.started_at).total_seconds()),
            "dist": it.distance_m,
            "hs": it.has_workout_summary,
        }
        if prev is None:
            await s.execute(
                text(
                    "insert into track.activities (id, user_id, source, source_id, origin_app, activity_type,"
                    " activity_family, family_rule_version, started_at, ended_at, timezone, duration_s, distance_m,"
                    " has_workout_summary, trust) values (:i,:u,:src,:sid,:oa,:t,:fam,:rv,:s,:e,:tz,:dur,:dist,:hs,"
                    " 'DEVICE_SOURCED')"
                ),
                {**params, "i": svc.new_id()},
            )
            res["inserted"] += 1
        elif (prev.started_at, prev.ended_at, prev.activity_type, prev.has_workout_summary) == (
            it.started_at,
            it.ended_at,
            it.activity_type,
            it.has_workout_summary,
        ) and (float(prev.distance_m) if prev.distance_m is not None else None) == it.distance_m:
            res["unchanged"] += 1
            continue
        else:
            await s.execute(
                text(
                    "update track.activities set activity_type=:t, activity_family=:fam, started_at=:s, ended_at=:e,"
                    " timezone=:tz, duration_s=:dur, distance_m=:dist, has_workout_summary=:hs, version=version+1,"
                    " updated_at=now() where user_id=:u and source=:src and source_id=:sid"
                ),
                params,
            )
            res["updated"] += 1
            await svc.regroup(s, u.id, prev.started_at, prev.ended_at, u.timezone, u.is_minor)
    lo = min(i.started_at for i in items)
    hi = max(i.ended_at for i in items)
    await svc.regroup(s, u.id, lo, hi, u.timezone, u.is_minor)
    return res


@router.post("/step-samples/batch")
async def import_step_samples(
    body: dict, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    items = [StepSampleInput.model_validate(i) for i in body.get("items", [])][:5000]
    if items:
        await require_consent(s, u.id, "HEALTH_STEPS")
    res = {"inserted": 0, "updated": 0, "unchanged": 0, "rejected": []}
    touched: dict[tuple[str, str], set[date]] = {}
    tz = ZoneInfo(u.timezone)
    for idx, it in enumerate(items):
        if it.ended_at < it.started_at:
            res["rejected"].append({"index": idx, "code": "invalid_range"})
            continue
        key = it.source_device_key or f"{it.source}:default"
        prev = (
            await s.execute(
                text(
                    "select started_at, ended_at, steps, source_device_key from track.step_samples"
                    " where user_id=:u and source=:src and source_id=:sid"
                ),
                {"u": u.id, "src": it.source, "sid": it.source_id},
            )
        ).one_or_none()
        if prev and (prev.started_at, prev.ended_at, float(prev.steps), prev.source_device_key) == (
            it.started_at,
            it.ended_at,
            it.steps,
            key,
        ):
            res["unchanged"] += 1
            continue
        await s.execute(
            text(
                "insert into track.step_samples (id, user_id, source, source_device_key, source_id, started_at, ended_at,"
                " steps) values (:i,:u,:src,:k,:sid,:s,:e,:st) on conflict (user_id, source, source_id) do update set"
                " started_at=excluded.started_at, ended_at=excluded.ended_at, steps=excluded.steps,"
                " source_device_key=excluded.source_device_key, updated_at=now()"
            ),
            {
                "i": svc.new_id(),
                "u": u.id,
                "src": it.source,
                "k": key,
                "sid": it.source_id,
                "s": it.started_at,
                "e": it.ended_at,
                "st": it.steps,
            },
        )
        res["updated" if prev else "inserted"] += 1
        days = touched.setdefault((it.source, key), set())
        d = it.started_at.astimezone(tz).date()
        while d <= it.ended_at.astimezone(tz).date():
            days.add(d)
            d += timedelta(days=1)
        if prev:
            days.add(prev.started_at.astimezone(tz).date())
    all_days: set[date] = set()
    for (src, key), days in touched.items():
        await svc.recompute_daily_steps(s, u.id, src, key, days, u.timezone)
        all_days |= days
    for d in all_days:
        await svc.refresh_active_day_xp(s, u.id, d, u.timezone, u.is_minor)
    return res


@router.get("/daily-steps")
async def daily_steps(
    from_date: date,
    to_date: date,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    await require_consent(s, u.id, "HEALTH_STEPS")
    rows = (
        await s.execute(
            text(
                "select source, source_device_key, local_date, steps_union, overlap_corrected from track.daily_steps"
                " where user_id=:u and local_date between :a and :b order by local_date, source_device_key"
            ),
            {"u": u.id, "a": from_date, "b": to_date},
        )
    ).all()
    return [
        {
            "source": r.source,
            "source_device_key": r.source_device_key,
            "local_date": r.local_date.isoformat(),
            "steps": r.steps_union,
            "overlap_corrected": r.overlap_corrected,
        }
        for r in rows
    ]


@router.get("/daily-summary")
async def daily_summary(
    from_date: date,
    to_date: date,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    if (to_date - from_date).days > 62:
        raise ApiError(422, "range_too_large", "At most 62 days")
    steps_ok = await has_consent(s, u.id, "HEALTH_STEPS")
    out = []
    d = from_date
    while d <= to_date:
        stats = await svc.day_activity_stats(s, u.id, d, u.timezone)
        steps = (
            await s.execute(
                text("select coalesce(max(steps_union), 0) from track.daily_steps where user_id=:u and local_date=:d"),
                {"u": u.id, "d": d},
            )
        ).scalar_one()
        out.append({"local_date": d.isoformat(), "steps": int(steps) if steps_ok else None, **stats})
        d += timedelta(days=1)
    return out


# --- D-076 in-app GPS recording (GPS_API_DESIGN.md, Challenge GPS_RECORDING.md) --------------------------

GPS_MAX_POINTS = 21_600  # [C3] 6 h at 1 Hz (Challenge GB-2); GPS_API_DESIGN §Storage
_GPS_TYPES = {"RUN": "running", "WALK": "walking", "HIKE": "hiking", "RIDE": "cycling"}


class GpsSummary(BaseModel):
    distance_m: float = Field(ge=0)
    moving_s: int = Field(ge=0)
    elapsed_s: int = Field(ge=0)
    pause_count: int = Field(default=0, ge=0)


class GpsActivityInput(BaseModel):
    recording_id: str = Field(min_length=1, max_length=100)
    activity_type: str = Field(min_length=1, max_length=60)
    started_at: datetime
    ended_at: datetime
    timezone: str
    summary: GpsSummary  # the client's display totals; diagnostics only, the server recomputes
    points: list[dict] = Field(default_factory=list)
    pauses: list[list[int | None]] = Field(default_factory=list)
    keep_route: bool = True


def _norm_point(p: dict) -> dict | None:
    """§2.1 point; accepts the app's channel names (ts, acc) and the spec's (t, h_acc)."""
    try:
        t = p.get("t", p.get("ts"))
        acc = p.get("h_acc", p.get("acc"))
        return {
            "t": int(t),
            "lat": float(p["lat"]),
            "lon": float(p["lon"]),
            "h_acc": float(acc) if acc is not None else -1.0,
            "alt": float(p["alt"]) if p.get("alt") is not None else None,
            "speed": float(p["speed"]) if p.get("speed") is not None else None,
            "simulated": p.get("simulated") if isinstance(p.get("simulated"), bool) else None,
            "accessory": p.get("accessory") if isinstance(p.get("accessory"), bool) else None,
        }
    except KeyError, TypeError, ValueError:
        return None


async def _gps_out(s, user_id, aid) -> dict:
    out = _out(await _get(s, user_id, aid))
    stored = (
        await s.execute(text("select 1 from track.gps_routes where activity_id=:i"), {"i": aid})
    ).scalar_one_or_none()
    return {**out, "route_stored": stored is not None}


@router.post("/gps-activities", status_code=201)
async def create_gps_activity(
    body: GpsActivityInput,
    idempotency_key: str | None = Header(default=None, max_length=100),
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    """A recording is not a manual create: no D-073 daily limit (GPS_RECORDING §9 Q3). It counts toward
    distance and minutes, never steps (Q1)."""
    await require_consent(s, u.id, "LOCATION_RECORDING")
    if idempotency_key is not None and idempotency_key != body.recording_id:
        raise ApiError(422, "idempotency_key_reused", "The key must be the recording id")
    if len(body.points) > GPS_MAX_POINTS:
        raise ApiError(413, "route_too_large", "This route is too large to save")
    prev = (
        await s.execute(
            text("select id from track.activities where user_id=:u and source=:src and source_id=:sid"),
            {"u": u.id, "src": svc.GPS_SOURCE, "sid": body.recording_id},
        )
    ).scalar_one_or_none()
    if prev is not None:  # ADV-24 / §3.3: a late or repeated upload returns the original
        return await _gps_out(s, u.id, prev)

    activity_type = _GPS_TYPES.get(body.activity_type.upper(), body.activity_type.lower())
    pts = [q for q in (_norm_point(p) for p in body.points) if q is not None]
    res = gps.compute(pts, activity_type, body.pauses)
    started = res.started_at or body.started_at
    ended = res.ended_at if res.ended_at and res.ended_at > started else max(body.ended_at, started)
    if ended <= started:
        ended = started + timedelta(seconds=1)
    if started > _now() + timedelta(minutes=5):
        raise ApiError(422, "activity_in_future", "This starts in the future")

    aid = svc.new_id()
    await s.execute(
        text(
            "insert into track.activities (id, user_id, source, source_id, activity_type, activity_family,"
            " family_rule_version, started_at, ended_at, timezone, duration_s, distance_m, has_workout_summary,"
            " trust, hold_reason) values (:i,:u,:src,:sid,:t,:fam,:rv,:s,:e,:tz,:dur,:dist,true,'DEVICE_SOURCED',:h)"
        ),
        {
            "i": aid,
            "u": u.id,
            "src": svc.GPS_SOURCE,
            "sid": body.recording_id,
            "t": activity_type,
            "fam": overlap.family_of(activity_type),
            "rv": overlap.RULE_VERSION,
            "s": started,
            "e": ended,
            "tz": body.timezone,
            # Too short (§2.5): stored, contributes nothing.
            "dur": res.counted_moving_s,
            "dist": round(res.counted_distance_m, 1),
            "h": res.hold,
        },
    )
    # §4.3: trim only after computing. Minors (D-069): points stay in memory, never persisted.
    if body.keep_route and not u.is_minor:
        kept = gps.trim(res.accepted_points)
        if kept:
            await s.execute(
                text(
                    "insert into track.gps_routes (activity_id, user_id, points, point_count)"
                    " values (:i, :u, cast(:p as jsonb), :n)"
                ),
                {
                    "i": aid,
                    "u": u.id,
                    "p": json.dumps([{k: q[k] for k in ("t", "lat", "lon")} for q in kept]),
                    "n": len(kept),
                },
            )
    await svc.regroup(s, u.id, started, ended, u.timezone, u.is_minor)
    return await _gps_out(s, u.id, aid)


@router.get("/gps-activities/{aid}/route")
async def gps_route(
    aid: str, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    """Owner only. Anyone else gets 404, so a route's existence never leaks (GPS_API_DESIGN §Read)."""
    try:
        uuid.UUID(aid)
    except ValueError as e:
        raise ApiError(404, "not_found", "Route not found") from e
    row = (
        await s.execute(
            text(
                "select g.points from track.gps_routes g join track.activities a on a.id = g.activity_id"
                " where g.activity_id=:i and g.user_id=:u and a.deleted_at is null"
            ),
            {"i": aid, "u": u.id},
        )
    ).one_or_none()
    if row is None:
        raise ApiError(404, "not_found", "Route not found")
    return {"points": row.points}
