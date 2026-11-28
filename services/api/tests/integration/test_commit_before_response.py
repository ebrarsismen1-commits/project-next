"""P0 (governance): a fresh Crew invite code returned 404 on accept, intermittently.

Root cause: the request's DB session is a FastAPI `yield` dependency. With FastAPI's default "request" scope, the
response is sent BEFORE the dependency's exit (our commit) runs, so a client that accepts right away can arrive
before the invitation row is committed. These tests pin the fix: every write is committed before its response.
"""

import asyncio
import json

import psycopg
from httpx import ASGITransport, AsyncClient

from project_next_api.core.config import get_settings
from tests.conftest import sign_in


def _row_exists_now(table: str, column: str, value: str) -> bool:
    url = get_settings().database_url.replace("postgresql+psycopg://", "postgresql://")
    with psycopg.connect(url) as c:  # a separate connection: sees committed rows only
        return c.execute(f"select 1 from {table} where {column} = %s", (value,)).fetchone() is not None


async def test_invite_is_committed_before_the_response_is_sent(client):
    """Raw ASGI call: at the moment the 201 goes out, the invitation row must already be committed."""
    from project_next_api.main import create_app

    h = await sign_in(client, subject="commit-owner")
    crew = (await client.post("/crews", headers=h, json={"name": "Commit"})).json()
    app = create_app()
    body = b"{}"
    path = f"/api/v1/crews/{crew['id']}/invitations"
    scope = {
        "type": "http",
        "asgi": {"version": "3.0"},
        "http_version": "1.1",
        "method": "POST",
        "scheme": "http",
        "path": path,
        "raw_path": path.encode(),
        "query_string": b"",
        "root_path": "",
        "headers": [
            (b"authorization", h["Authorization"].encode()),
            (b"content-type", b"application/json"),
            (b"content-length", str(len(body)).encode()),
        ],
        "client": ("127.0.0.1", 1),
        "server": ("test", 80),
    }
    sent_body = b""
    committed_at_send: list[bool] = []

    async def receive():
        return {"type": "http.request", "body": body, "more_body": False}

    async def send(message):
        nonlocal sent_body
        if message["type"] == "http.response.body":
            sent_body += message.get("body", b"")
            if not message.get("more_body"):
                inv_id = json.loads(sent_body)["id"]
                committed_at_send.append(await asyncio.to_thread(_row_exists_now, "social.invitations", "id", inv_id))

    await app(scope, receive, send)
    assert committed_at_send == [True], "the invite code reached the client before its row was committed"


async def test_hammer_create_then_accept(client):
    owner = await sign_in(client, subject="hammer-owner")
    joiner = await sign_in(client, subject="hammer-joiner")
    for i in range(25):
        crew = (await client.post("/crews", headers=owner, json={"name": f"Hammer {i}"})).json()
        code = (await client.post(f"/crews/{crew['id']}/invitations", headers=owner, json={})).json()["code"]
        r = await client.post(f"/invitations/{code}/accept", headers=joiner)
        assert r.status_code == 200, (i, r.text)
        assert (await client.post(f"/crews/{crew['id']}/leave", headers=joiner)).status_code == 204


async def test_concurrent_accepts_of_one_code(client):
    """Several people accept the same fresh code at once: everyone gets in (the code is multi-use), nobody 404s."""
    from project_next_api.main import create_app

    owner = await sign_in(client, subject="conc-owner")
    joiners = [await sign_in(client, subject=f"conc-{i}") for i in range(6)]
    crew = (await client.post("/crews", headers=owner, json={"name": "Concurrent"})).json()
    code = (await client.post(f"/crews/{crew['id']}/invitations", headers=owner, json={})).json()["code"]
    app = create_app()
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test/api/v1") as c2:
        results = await asyncio.gather(*(c2.post(f"/invitations/{code}/accept", headers=h) for h in joiners))
    assert [r.status_code for r in results] == [200] * 6, [r.text for r in results]
    members = (await client.get(f"/crews/{crew['id']}/members", headers=owner)).json()
    assert len(members) == 7


def test_every_route_commits_before_responding():
    """Structural: every route's DB session dependency is function-scoped (commit before the response)."""
    from fastapi.routing import APIRoute

    from project_next_api.core.db import get_session
    from project_next_api.main import create_app

    def sessions(dep):
        for d in dep.dependencies:
            if d.call is get_session or getattr(d.call, "__name__", "") == "get_session":
                yield d
            yield from sessions(d)

    found = 0
    offenders = []
    for route in create_app().router.routes:
        # Included routers (FastAPI 0.16x) keep their routes on `original_router`.
        inner = getattr(route, "original_router", None)
        for r in inner.routes if inner is not None else [route]:
            if isinstance(r, APIRoute):
                deps = list(sessions(r.dependant))
                found += len(deps)
                offenders += [f"{r.path} ({d.scope})" for d in deps if d.scope != "function"]
    assert found > 50, found  # the matcher really sees the session dependencies
    assert not offenders, offenders[:10]
