"""Home summary: today's own activity, steps, fuel totals and XP (S-100)."""

from datetime import date

from fastapi import APIRouter, Depends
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
    fuel = (await fuel_summary(day, day, u, s))[0]
    xp = await get_xp(u, s)
    return {
        "local_date": day.isoformat(),
        "track": track,
        "fuel": fuel,
        "xp": {"total": xp["total"], "level": xp["level"], "today_behaviour": xp["today_behaviour"]},
        "arena": {"available": False},
    }
