"""Social service: Crew membership checks used by other modules (arena). ARCHITECTURE §2 rule 2:
other modules call these functions instead of reading social tables directly."""

import uuid

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.errors import ApiError


async def active_role(s: AsyncSession, crew_id: uuid.UUID | str, user_id: uuid.UUID) -> str | None:
    return (
        await s.execute(
            text(
                "select m.role from social.crew_members m join social.crews c on c.id = m.crew_id"
                " where m.crew_id = :c and m.user_id = :u and m.left_at is null and c.hidden_at is null"
            ),
            {"c": str(crew_id), "u": user_id},
        )
    ).scalar()


async def require_member(s: AsyncSession, crew_id: uuid.UUID | str, user_id: uuid.UUID) -> str:
    """Non-members get 404, never 403, so a Crew's existence isn't revealed (API_CONTRACT §2)."""
    role = await active_role(s, crew_id, user_id)
    if role is None:
        raise ApiError(404, "not_found", "Not found")
    return role


async def active_member_ids(s: AsyncSession, crew_id: uuid.UUID | str) -> list[uuid.UUID]:
    rows = await s.execute(
        text("select user_id from social.crew_members where crew_id = :c and left_at is null order by joined_at"),
        {"c": str(crew_id)},
    )
    return [r[0] for r in rows]


async def blocked_either_way(s: AsyncSession, a: uuid.UUID, b: uuid.UUID) -> bool:
    return bool(
        (
            await s.execute(
                text(
                    "select 1 from social.blocks where (blocker_id = :a and blocked_id = :b)"
                    " or (blocker_id = :b and blocked_id = :a)"
                ),
                {"a": a, "b": b},
            )
        ).first()
    )


async def hidden_ids_for(s: AsyncSession, viewer: uuid.UUID) -> set[uuid.UUID]:
    """Users hidden from `viewer` because of a block in either direction."""
    rows = await s.execute(
        text(
            "select blocked_id from social.blocks where blocker_id = :v"
            " union select blocker_id from social.blocks where blocked_id = :v"
        ),
        {"v": viewer},
    )
    return {r[0] for r in rows}
