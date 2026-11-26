"""Server-side consent enforcement (Brand P0-2/P0-3, PRIVACY_BY_DEFAULT §3).

A purpose counts as granted only if its latest append-only consent row says so.
"""

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.errors import ApiError


async def require_consent(s: AsyncSession, user_id, *purposes: str) -> None:
    for p in purposes:
        granted = (
            await s.execute(
                text(
                    "select granted from identity.consents where user_id=:u and purpose=:p order by created_at desc, id desc limit 1"
                ),
                {"u": user_id, "p": p},
            )
        ).scalar_one_or_none()
        if not granted:
            raise ApiError(403, "consent_required", "Turn this on in your privacy choices first")


async def has_consent(s: AsyncSession, user_id, purpose: str) -> bool:
    granted = (
        await s.execute(
            text(
                "select granted from identity.consents where user_id=:u and purpose=:p order by created_at desc, id desc limit 1"
            ),
            {"u": user_id, "p": purpose},
        )
    ).scalar_one_or_none()
    return bool(granted)
