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


@router.get("/summary")
async def home_summary(day: date, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    track = (await daily_summary(day, day, u, s))[0]
    from project_next_api.core.consent import has_consent

    fuel_ok = await has_consent(s, u.id, "SENSITIVE_DATA_PROCESSING")
    steps_ok = await has_consent(s, u.id, "HEALTH_STEPS")
    fuel = (await fuel_summary(day, day, u, s))[0] if fuel_ok else None
    xp = await get_xp(u, s)
    # Personal reference line (Home redesign): median daily steps over the previous 28 days (best device key per day).
    ref = (
        await s.execute(
            text(
                "select percentile_cont(0.5) within group (order by d.steps) from (select local_date, max(steps_union) steps"
                " from track.daily_steps where user_id=:u and local_date between :a and :b group by local_date) d"
            ),
            {"u": u.id, "a": day - timedelta(days=28), "b": day - timedelta(days=1)},
        )
    ).scalar_one_or_none()
    active_days = (
        await s.execute(
            text(
                "select count(distinct local_date) from progression.xp_ledger l where user_id=:u and source='ACTIVE_DAY'"
                " and local_date between :a and :b and not exists (select 1 from progression.xp_ledger r where r.reverses_id=l.id)"
            ),
            {"u": u.id, "a": day - timedelta(days=6), "b": day},
        )
    ).scalar_one()
    return {
        "local_date": day.isoformat(),
        "track": track,
        "fuel": fuel,
        "xp": {"total": xp["total"], "level": xp["level"], "today_behaviour": xp["today_behaviour"]},
        "typical_daily_steps": int(ref) if (ref is not None and steps_ok) else None,
        "active_days_7d": int(active_days),
        "arena": {"available": False},
    }
