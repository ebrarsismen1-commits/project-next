"""Track persistence: ingest, regrouping (O-1…O-6), daily step union cache, ACTIVE_DAY XP."""

import uuid
from datetime import date, datetime, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.modules.progression import service as xp
from project_next_api.modules.track import overlap, union

ALGO_VERSION = "union-1+cd039"


def _local_date(ts: datetime, tz: str) -> date:
    return ts.astimezone(ZoneInfo(tz)).date()


async def _activities_between(s: AsyncSession, user_id, start: datetime, end: datetime):
    return (
        await s.execute(
            text(
                "select * from track.activities where user_id=:u and deleted_at is null"
                " and started_at < :e and ended_at > :s order by started_at"
            ),
            {"u": user_id, "s": start, "e": end},
        )
    ).all()


def _to_rec(r) -> overlap.Rec:
    return overlap.Rec(
        str(r.id),
        r.activity_family,
        r.started_at,
        r.ended_at,
        device=r.source != "MANUAL",
        has_summary=r.has_workout_summary,
        first_seen_at=r.first_seen_at,
        distance_m=float(r.distance_m) if r.distance_m is not None else None,
        app_gps=r.source == GPS_SOURCE,
        moving_s=float(r.duration_s) if r.source == GPS_SOURCE and r.duration_s is not None else None,
    )


GPS_SOURCE = "APP:gps"
# Holds the GPS computation sets on its own row (Challenge GPS_RECORDING §2.6, §3.2); regrouping keeps them.
GPS_HOLDS = ("GPS_SIMULATED", "GPS_PATTERN", "GPS_LOW_QUALITY", "P-1", "P-2")


def _gps_hold(r) -> str | None:
    return r.hold_reason if r.source == GPS_SOURCE and r.hold_reason in GPS_HOLDS else None


async def regroup(s: AsyncSession, user_id, start: datetime, end: datetime, user_tz: str, is_minor: bool) -> None:
    """Recompute merge groups, holds and flags for a window, in the caller's transaction (OV-11)."""
    await s.execute(text("select pg_advisory_xact_lock(hashtextextended(:k, 0))"), {"k": f"track:{user_id}"})
    lo, hi = start - timedelta(days=1), end + timedelta(days=1)
    rows = await _activities_between(s, user_id, lo, hi)
    recs = [_to_rec(r) for r in rows]
    answers = {str(r.id): r.same_workout_answer for r in rows if r.same_workout_answer is not None}
    decisions = overlap.group(recs, answers)
    for r in rows:
        d = decisions[str(r.id)]
        await s.execute(
            text(
                "update track.activities set merged_into_id=:m, hold_reason=:h, overlap_flags=:f, updated_at=now()"
                " where id=:i"
            ),
            {"m": d.merged_into, "h": d.hold or _gps_hold(r), "f": sorted(d.flags), "i": r.id},
        )
    days = {_local_date(r.started_at, user_tz) for r in rows} | {_local_date(start, user_tz)}
    for day in days:
        await refresh_active_day_xp(s, user_id, day, user_tz, is_minor)


async def day_activity_stats(s: AsyncSession, user_id, day: date, user_tz: str) -> dict:
    tz = ZoneInfo(user_tz)
    ds = datetime.combine(day, datetime.min.time(), tzinfo=tz)
    rows = [
        r
        for r in await _activities_between(s, user_id, ds - timedelta(hours=12), ds + timedelta(days=1, hours=12))
        if _local_date(r.started_at, user_tz) == day
    ]
    recs = [_to_rec(r) for r in rows]
    dec = {
        str(r.id): overlap.Decision(
            merged_into=str(r.merged_into_id) if r.merged_into_id else None,
            hold=r.hold_reason,
            flags=set(r.overlap_flags),
        )
        for r in rows
    }
    counted = [r for r in recs if dec[r.id].merged_into is None and dec[r.id].hold is None]
    return {
        "longest_counted_minutes": max((r.minutes for r in counted), default=0.0),
        "active_minutes": round(overlap.active_minutes(recs, dec), 1),
        "sessions": overlap.sessions(recs, dec),
        "distance_m": overlap.counted_distance_m(recs, dec),
        "held": sum(1 for d in dec.values() if d.hold),
    }


async def refresh_active_day_xp(s: AsyncSession, user_id, day: date, user_tz: str, is_minor: bool) -> None:
    c = await xp.constants(s)
    stats = await day_activity_stats(s, user_id, day, user_tz)
    steps = (
        await s.execute(
            text("select coalesce(max(steps_union), 0) from track.daily_steps where user_id=:u and local_date=:d"),
            {"u": user_id, "d": day},
        )
    ).scalar_one()
    # RV-1 (SCORING_SPEC §10.1): one counted activity ≥ min minutes, OR a steps day ≥ min steps.
    # Outside a challenge there is no declared source, so the personal view uses the best device key.
    qualifies = stats["longest_counted_minutes"] >= c["active_day_min_minutes"] or steps >= c["active_day_min_steps"]
    current = await xp.active_award_for(s, user_id, "ACTIVE_DAY", day)
    if qualifies and current is None:
        # Re-award after a reversal uses a new key suffix so the ledger stays append-only.
        n = (
            await s.execute(
                text(
                    "select count(*) from progression.xp_ledger where user_id=:u and local_date=:d"
                    " and source='ACTIVE_DAY'"
                ),
                {"u": user_id, "d": day},
            )
        ).scalar_one()
        await xp.award(s, user_id, "ACTIVE_DAY", day, is_minor=is_minor, key_suffix=f"r{n}" if n else "")
    elif not qualifies and current is not None:
        await xp.reverse(s, current)


async def recompute_daily_steps(
    s: AsyncSession, user_id, source: str, device_key: str, days: set[date], user_tz: str
) -> None:
    tz = ZoneInfo(user_tz)
    for day in days:
        ds = datetime.combine(day, datetime.min.time(), tzinfo=tz)
        rows = (
            await s.execute(
                text(
                    "select source_id, started_at, ended_at, steps from track.step_samples where user_id=:u and source=:src"
                    " and source_device_key=:k and started_at < :e and ended_at >= :s"
                ),
                {"u": user_id, "src": source, "k": device_key, "s": ds, "e": ds + timedelta(days=1)},
            )
        ).all()
        res = union.step_union(
            [union.Sample(r.source_id, r.started_at, r.ended_at, float(r.steps)) for r in rows], tz, day
        )
        await s.execute(
            text(
                "insert into track.daily_steps (user_id, source, source_device_key, local_date, timezone, steps_union,"
                " steps_raw, overlap_share, overlap_corrected, algo_version) values (:u,:src,:k,:d,:tz,:su,:raw,:sh,:oc,:av)"
                " on conflict (user_id, source, source_device_key, local_date) do update set steps_union=excluded.steps_union,"
                " steps_raw=excluded.steps_raw, overlap_share=excluded.overlap_share,"
                " overlap_corrected=excluded.overlap_corrected, timezone=excluded.timezone, computed_at=now()"
            ),
            {
                "u": user_id,
                "src": source,
                "k": device_key,
                "d": day,
                "tz": user_tz,
                "su": res.steps,
                "raw": res.raw,
                "sh": res.overlap_share,
                "oc": res.overlap_corrected,
                "av": ALGO_VERSION,
            },
        )


def new_id() -> uuid.UUID:
    return uuid.uuid7()
