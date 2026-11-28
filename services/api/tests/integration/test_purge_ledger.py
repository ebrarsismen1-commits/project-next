"""D-077: purge ledger. A restored backup must not bring back accounts purged after the backup was taken.

The ledger keeps only HMAC(user id, server key) and purged_at: no id, no PII. It is exported to a file outside
the database and re-applied after a restore, before the API serves.
"""

import json
from datetime import UTC, datetime, timedelta

import pytest
from sqlalchemy import text

from project_next_api.core.config import Settings
from tests.conftest import sign_in


async def _me(client, h) -> str:
    return (await client.get("/me", headers=h)).json()["id"]


async def _snapshot(s, uid) -> dict:
    """The rows a backup taken now would hold for this user (only the tables the test restores)."""
    user = (await s.execute(text("select * from identity.users where id=:u"), {"u": uid})).mappings().one()
    idents = (
        (await s.execute(text("select * from identity.user_identities where user_id=:u"), {"u": uid})).mappings().all()
    )
    return {"users": [dict(user)], "user_identities": [dict(r) for r in idents]}


async def _restore(s, snap: dict) -> None:
    for table, rows in snap.items():
        for r in rows:
            cols = ", ".join(r)
            vals = ", ".join(f":{k}" for k in r)
            await s.execute(text(f"insert into identity.{table} ({cols}) values ({vals})"), r)


async def test_purge_writes_hmac_only_and_restore_reapplies_it(client, tmp_path):
    from project_next_api.core.db import session_scope
    from project_next_api.modules.identity import purge_ledger
    from project_next_api.modules.identity import service as svc

    ha = await sign_in(client, "ledger-gone")
    hb = await sign_in(client, "ledger-stays")
    gone, stays = await _me(client, ha), await _me(client, hb)
    async with session_scope() as s:
        backup = await _snapshot(s, gone)  # the backup is taken before the deletion

    assert (await client.post("/me/deletion", headers=ha, json={"reauth_subject": "ledger-gone"})).status_code == 202
    async with session_scope() as s:
        assert await svc.purge_due(s, now=datetime.now(UTC) + timedelta(days=31)) == 1

    async with session_scope() as s:
        rows = (await s.execute(text("select * from identity.purge_ledger"))).mappings().all()
    assert len(rows) == 1
    assert set(rows[0].keys()) == {"user_hmac", "purged_at"}  # nothing else
    assert rows[0]["user_hmac"] == purge_ledger.user_hmac(gone)
    assert gone not in rows[0]["user_hmac"] and len(rows[0]["user_hmac"]) == 64

    ledger_file = tmp_path / "purge_ledger.jsonl"
    async with session_scope() as s:
        assert await purge_ledger.export(s, ledger_file) == 1
    exported = ledger_file.read_text()
    assert gone not in exported
    assert json.loads(exported.splitlines()[0])["user_hmac"] == purge_ledger.user_hmac(gone)

    # Restore the backup: the purged account comes back, and the backup's ledger is older (empty).
    # A restore runs as the database owner (the app role can't delete ledger rows: it is append-only).
    from sqlalchemy import create_engine

    from project_next_api.core.config import get_settings

    eng = create_engine(get_settings().database_url)
    with eng.begin() as c:
        c.execute(text("delete from identity.purge_ledger"))
    eng.dispose()
    async with session_scope() as s:
        await _restore(s, backup)
    async with session_scope() as s:
        assert (await s.execute(text("select count(*) from identity.users where id=:u"), {"u": gone})).scalar() == 1

    async with session_scope() as s:
        assert await purge_ledger.apply(s, ledger_file) == 1
    async with session_scope() as s:
        assert (await s.execute(text("select count(*) from identity.users where id=:u"), {"u": gone})).scalar() == 0
        assert (await s.execute(text("select count(*) from identity.users where id=:u"), {"u": stays})).scalar() == 1
        assert (await s.execute(text("select count(*) from identity.purge_ledger"))).scalar() == 1  # ledger restored
    # Applying again changes nothing.
    async with session_scope() as s:
        assert await purge_ledger.apply(s, ledger_file) == 0


async def test_purge_appends_to_the_ledger_file_when_configured(client, tmp_path, monkeypatch):
    from project_next_api.core.config import get_settings
    from project_next_api.core.db import session_scope
    from project_next_api.modules.identity import purge_ledger
    from project_next_api.modules.identity import service as svc

    f = tmp_path / "live.jsonl"
    monkeypatch.setenv("PN_PURGE_LEDGER_FILE", str(f))
    get_settings.cache_clear()
    try:
        h = await sign_in(client, "ledger-file")
        uid = await _me(client, h)
        await client.post("/me/deletion", headers=h, json={"reauth_subject": "ledger-file"})
        async with session_scope() as s:
            assert await svc.purge_due(s, now=datetime.now(UTC) + timedelta(days=31)) == 1
        lines = f.read_text().splitlines()
        assert len(lines) == 1 and json.loads(lines[0])["user_hmac"] == purge_ledger.user_hmac(uid)
    finally:
        get_settings.cache_clear()


def test_deployed_servers_need_their_own_ledger_key():
    base = {"jwt_secret": "s" * 48, "database_url": "postgresql+psycopg://o:x@db.internal/p"}
    with pytest.raises(ValueError, match="purge_ledger_key"):
        Settings(environment="production", dev_auth_enabled=False, **base)
    with pytest.raises(ValueError, match="purge_ledger_file"):
        Settings(environment="production", dev_auth_enabled=False, purge_ledger_key="k" * 48, **base)
    ok = Settings(
        environment="production", dev_auth_enabled=False, purge_ledger_key="k" * 48, purge_ledger_file="/x", **base
    )
    assert ok.purge_key == "k" * 48
    assert Settings(environment="local", **base).purge_key  # local/test derive one
