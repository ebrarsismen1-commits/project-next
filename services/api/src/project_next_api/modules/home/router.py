"""Home summary: today's own activity, steps, fuel totals and XP (S-100)."""

from datetime import date, timedelta

from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.db import get_session
from project_next_api.core.security import CurrentUser, current_user
from project_next_api.modules.fuel.router import summary as fuel_summary
from project_next_api.modules.progression.router import get_xp
from project_next_api.modules.track.router import daily_summary

router = APIRouter(prefix="/home", tags=["Home"])


def par_week_bounds(day: date) -> tuple[date, date]:
    """The par week is the server's week, the same in every language: ISO Monday..Sunday around `day`.

    Clients must use these bounds for the weekly % and the week chart, never the device locale's week start
    (governance ruling on Pist flag (a): an ar device on a Saturday sees the same week and % as tr).
    """
    start = day - timedelta(days=day.weekday())
    return start, start + timedelta(days=6)


CALIBRATION_DAYS = 4  # days with steps needed before a personal reference exists (placeholder until C2)
PAR_MIN_HISTORY_DAYS = 28  # CD-043 §6
PAR_FLOOR_HISTORY_DAYS = 56  # CD-043 §3
PAR_WEEK_MIN, PAR_WEEK_MAX = 7_000, 140_000  # CD-043 §5; minors use 0.75 × the upper bound


def _median(v: list[float]) -> float:
    v = sorted(v)
    n = len(v)
    return v[n // 2] if n % 2 else (v[n // 2 - 1] + v[n // 2]) / 2


def _blocks(daily: dict[date, int], day: date, count: int) -> list[int]:
    """Rolling 7-day totals ending yesterday (today excluded); missing days count as 0."""
    return [sum(daily.get(day - timedelta(days=1 + 7 * k + i), 0) for i in range(7)) for k in range(count)]


def steps_par_week(daily: dict[date, int], first_day: date | None, day: date, is_minor: bool = False) -> int | None:
    """Personal weekly steps par for Home (PAR_BASELINE_PROPOSAL §3.3, CD-043). Not a challenge par.

    `daily` holds, per local date, the highest single source_device_key steps_union (never summed across devices).
    """
    if first_day is None or (day - first_day).days < PAR_MIN_HISTORY_DAYS:
        return None
    recent = sum(1 for i in range(1, 15) if daily.get(day - timedelta(days=i), 0) > 0)
    if recent < CALIBRATION_DAYS:
        return None
    par_raw = _median(_blocks(daily, day, 4))
    if (day - first_day).days >= PAR_FLOOR_HISTORY_DAYS:
        par_raw = max(par_raw, 0.8 * _median(_blocks(daily, day, 12)))
    par = int((par_raw + 50) // 100 * 100)  # round half-up to 100
    upper = int(PAR_WEEK_MAX * 0.75) if is_minor else PAR_WEEK_MAX
    return min(max(par, PAR_WEEK_MIN), upper)


def par_days_left(daily: dict[date, int], first_day: date | None, day: date) -> int:
    """Days until a par can exist: the larger of the history gap and the missing recent recorded days."""
    span_left = PAR_MIN_HISTORY_DAYS - ((day - first_day).days if first_day else 0)
    recent = sum(1 for i in range(1, 15) if daily.get(day - timedelta(days=i), 0) > 0)
    return max(span_left, CALIBRATION_DAYS - recent, 1)


@router.get("/summary")
async def home_summary(
    day: date, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    track = (await daily_summary(day, day, u, s))[0]
    from project_next_api.core.consent import has_consent

    fuel_ok = await has_consent(s, u.id, "SENSITIVE_DATA_PROCESSING")
    steps_ok = await has_consent(s, u.id, "HEALTH_STEPS")
    fuel = (await fuel_summary(day, day, u, s))[0] if fuel_ok else None
    xp = await get_xp(u, s)
    # Personal reference line (Home redesign): median daily steps over the previous 28 days (best device key per day).
    # Days with steps count toward calibration; fewer than CALIBRATION_DAYS means "calibrating" (REDESIGN_V1_1 §4.1).
    ref, history_days = (
        await s.execute(
            text(
                "select percentile_cont(0.5) within group (order by d.steps), count(*) from (select local_date,"
                " max(steps_union) steps from track.daily_steps where user_id=:u and local_date between :a and :b"
                " group by local_date having max(steps_union) > 0) d"
            ),
            {"u": u.id, "a": day - timedelta(days=28), "b": day - timedelta(days=1)},
        )
    ).one()
    rows = (
        await s.execute(
            text(
                "select local_date, max(steps_union) steps from track.daily_steps where user_id=:u and local_date < :d"
                " group by local_date"
            ),
            {"u": u.id, "d": day},
        )
    ).all()
    daily = {r.local_date: int(r.steps) for r in rows if r.local_date >= day - timedelta(days=84)}
    first_day = min((r.local_date for r in rows if r.steps > 0), default=None)
    par_week = steps_par_week(daily, first_day, day, u.is_minor) if steps_ok else None
    active_days = (
        await s.execute(
            text(
                "select count(distinct local_date) from progression.xp_ledger l where user_id=:u and source='ACTIVE_DAY'"
                " and local_date between :a and :b and not exists (select 1 from progression.xp_ledger r where r.reverses_id=l.id)"
            ),
            {"u": u.id, "a": day - timedelta(days=6), "b": day},
        )
    ).scalar_one()
    week_start, week_end = par_week_bounds(day)
    return {
        "local_date": day.isoformat(),
        "week_start": week_start.isoformat(),
        "week_end": week_end.isoformat(),
        "track": track,
        "fuel": fuel,
        "xp": {"total": xp["total"], "level": xp["level"], "today_behaviour": xp["today_behaviour"]},
        "typical_daily_steps": int(ref)
        if (ref is not None and steps_ok and history_days >= CALIBRATION_DAYS)
        else None,
        "steps_history_days": int(history_days) if steps_ok else None,
        "calibration_days": CALIBRATION_DAYS,
        "steps_par_week": par_week,
        "par_days_left": None if (par_week is not None or not steps_ok) else par_days_left(daily, first_day, day),
        "active_days_7d": int(active_days),
        "arena": {"available": False},
    }
