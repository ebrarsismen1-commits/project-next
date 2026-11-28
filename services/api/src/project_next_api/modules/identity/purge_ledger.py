"""D-077 purge ledger: a restored backup must not bring back accounts purged after it was taken.

Only HMAC(user id, PN_PURGE_LEDGER_KEY) and purged_at are kept: no id, no PII.
- Every purge records a row (service.purge_user) and, when PN_PURGE_LEDGER_FILE is set, appends it to that file,
  which lives outside the database and its backups.
- After a restore, `apply` runs before the API serves (scripts/docker-entrypoint.sh): it loads the file into the
  table and purges again every account whose HMAC is listed.

CLI:  python -m project_next_api.modules.identity.purge_ledger export FILE
      python -m project_next_api.modules.identity.purge_ledger apply FILE
"""

from __future__ import annotations

import asyncio
import hashlib
import hmac
import json
import sys
from datetime import UTC, datetime
from pathlib import Path

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.config import get_settings


def user_hmac(user_id) -> str:
    key = get_settings().purge_key.encode()
    return hmac.new(key, str(user_id).encode(), hashlib.sha256).hexdigest()


def _line(h: str, at: datetime) -> str:
    return json.dumps({"user_hmac": h, "purged_at": at.astimezone(UTC).isoformat()}) + "\n"


async def record(s: AsyncSession, user_id, now: datetime | None = None) -> None:
    at = now or datetime.now(UTC)
    h = user_hmac(user_id)
    await s.execute(
        text("insert into identity.purge_ledger (user_hmac, purged_at) values (:h, :t) on conflict do nothing"),
        {"h": h, "t": at},
    )
    f = get_settings().purge_ledger_file
    if f:
        with open(f, "a", encoding="utf-8") as out:
            out.write(_line(h, at))


async def export(s: AsyncSession, path: Path | str) -> int:
    rows = (await s.execute(text("select user_hmac, purged_at from identity.purge_ledger order by purged_at"))).all()
    tmp = Path(f"{path}.tmp")
    tmp.write_text("".join(_line(r.user_hmac, r.purged_at) for r in rows), encoding="utf-8")
    tmp.replace(path)
    return len(rows)


async def apply(s: AsyncSession, path: Path | str) -> int:
    """Re-apply the ledger after a restore. Returns how many restored accounts were purged again."""
    from project_next_api.modules.identity import service as svc

    p = Path(path)
    if not p.exists():
        return 0
    entries = [json.loads(ln) for ln in p.read_text(encoding="utf-8").splitlines() if ln.strip()]
    wanted = {e["user_hmac"]: datetime.fromisoformat(e["purged_at"]) for e in entries}
    for h, at in wanted.items():
        await s.execute(
            text("insert into identity.purge_ledger (user_hmac, purged_at) values (:h, :t) on conflict do nothing"),
            {"h": h, "t": at},
        )
    ids = (await s.execute(text("select id from identity.users"))).scalars().all()
    again = [uid for uid in ids if user_hmac(uid) in wanted]
    for uid in again:
        await svc.purge_user(s, uid, record_ledger=False)  # already listed
    return len(again)


async def _main(cmd: str, path: str) -> None:
    from project_next_api.core.db import session_scope

    async with session_scope() as s:
        n = await (export(s, path) if cmd == "export" else apply(s, path))
    print(f"purge_ledger {cmd}: {n}")


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("export", "apply"):
        sys.exit("usage: python -m project_next_api.modules.identity.purge_ledger export|apply FILE")
    asyncio.run(_main(sys.argv[1], sys.argv[2]))
