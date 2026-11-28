"""Progression API: own XP only (never exposed to other users)."""

from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.db import get_session
from project_next_api.core.security import CurrentUser, current_user

router = APIRouter(prefix="/progression", tags=["Progression"])


def level_for(total: int) -> int:
    return 1 + max(total, 0) // 100  # placeholder curve; owned by C/B


@router.get("/xp")
async def get_xp(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")):
    rows = (
        await s.execute(
            text(
                "select id, local_date, source, amount, reverses_id from progression.xp_ledger where user_id=:u"
                " order by created_at desc limit 100"
            ),
            {"u": u.id},
        )
    ).all()
    total = int(
        (
            await s.execute(
                text("select coalesce(sum(amount),0) from progression.xp_ledger where user_id=:u"), {"u": u.id}
            )
        ).scalar_one()
    )
    today = (
        await s.execute(
            text(
                "select coalesce(behaviour_total,0) from progression.xp_daily where user_id=:u and local_date = (now() at time zone :tz)::date"
            ),
            {"u": u.id, "tz": u.timezone},
        )
    ).scalar_one_or_none() or 0
    return {
        "user_id": str(u.id),
        "total": total,
        "level": level_for(total),
        "today_behaviour": int(today),
        "ledger": [
            {
                "id": str(r.id),
                "local_date": r.local_date.isoformat(),
                "source": r.source,
                "amount": r.amount,
                "reverses_id": str(r.reverses_id) if r.reverses_id else None,
            }
            for r in rows
        ],
    }
