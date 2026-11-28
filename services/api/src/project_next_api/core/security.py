"""Session tokens and the current-user dependency.

Local slice uses HS256 with PN_JWT_SECRET. ADR-0006 specifies asymmetric signing
(EdDSA/ES256 with kid rotation) for staging/production; that lands with real
Apple/Google sign-in.
"""

import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta

import jwt
from fastapi import Depends, Request
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.config import get_settings
from project_next_api.core.db import get_session
from project_next_api.core.errors import ApiError


@dataclass
class CurrentUser:
    id: uuid.UUID
    is_minor: bool
    timezone: str
    status: str


def issue_access_token(user_id: uuid.UUID, token_version: int = 0) -> str:
    """`tv` = the user's token_version at issue (D-066: a deletion request bumps it, revoking all tokens)."""
    s = get_settings()
    now = datetime.now(UTC)
    return jwt.encode(
        {
            "sub": str(user_id),
            "tv": token_version,
            "iat": now,
            "exp": now + timedelta(minutes=s.access_token_minutes),
        },
        s.jwt_secret,
        algorithm="HS256",
    )


def is_minor(birth_year_month, today=None) -> bool:
    today = today or datetime.now(UTC).date()
    months = (today.year * 12 + today.month) - (birth_year_month.year * 12 + birth_year_month.month)
    return months < 18 * 12


async def current_user(request: Request, s: AsyncSession = Depends(get_session, scope="function")) -> CurrentUser:
    auth = request.headers.get("authorization", "")
    if not auth.lower().startswith("bearer "):
        raise ApiError(401, "unauthenticated", "Authentication required")
    try:
        claims = jwt.decode(auth[7:], get_settings().jwt_secret, algorithms=["HS256"])
    except jwt.PyJWTError as e:
        raise ApiError(401, "unauthenticated", "Invalid or expired token") from e
    row = (
        await s.execute(
            text("select id, birth_year_month, timezone, status, token_version from identity.users where id = :id"),
            {"id": claims["sub"]},
        )
    ).one_or_none()
    if row is None or row.status == "DELETED":
        raise ApiError(401, "unauthenticated", "Account not found")
    if claims.get("tv", 0) != row.token_version:  # D-066: revoked by a deletion request
        raise ApiError(401, "session_revoked", "Please sign in again")
    return CurrentUser(row.id, is_minor(row.birth_year_month), row.timezone, row.status)
