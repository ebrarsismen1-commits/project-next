"""Crews (Phase 4 deliverable 4): create, invite by code/link, join, leave, roles, block, report.
No chat or free-text endpoint exists (R-022)."""

from tests.conftest import sign_in


async def _uid(client, h) -> str:
    return (await client.get("/me", headers=h)).json()["id"]


async def _crew(client, h, name="Morning Crew") -> dict:
    r = await client.post("/crews", headers=h, json={"name": name})
    assert r.status_code == 201, r.text
    return r.json()


async def _invite(client, h, crew_id) -> dict:
    r = await client.post(f"/crews/{crew_id}/invitations", headers=h, json={})
    assert r.status_code == 201, r.text
    return r.json()


async def test_create_invite_preview_join_and_members(client):
    a = await sign_in(client, "crew-a", display_name="Ada Kaya")
    b = await sign_in(client, "crew-b", display_name="Bora Demir")
    crew = await _crew(client, a)
    assert crew["role"] == "OWNER" and crew["member_count"] == 1

    inv = await _invite(client, a, crew["id"])
    assert len(inv["code"]) == 8 and inv["url"].endswith(inv["code"])
    pre = (await client.get(f"/invitations/{inv['code'].lower()}", headers=b)).json()
    assert pre == {"crew_id": crew["id"], "crew_name": "Morning Crew", "member_count": 1, "already_member": False}

    joined = await client.post(f"/invitations/{inv['code']}/accept", headers=b)
    assert joined.status_code == 200 and joined.json()["role"] == "MEMBER"
    again = await client.post(f"/invitations/{inv['code']}/accept", headers=b)
    assert again.status_code == 200 and again.json()["member_count"] == 2  # idempotent

    members = (await client.get(f"/crews/{crew['id']}/members", headers=b)).json()
    assert [m["display_name"] for m in members] == ["Ada Kaya", "Bora Demir"]
    assert set(members[0]) == {"user_id", "display_name", "initials", "role", "is_me"}  # no health/age fields
    assert [c["name"] for c in (await client.get("/crews", headers=b)).json()] == ["Morning Crew"]


async def test_non_member_gets_404_never_403(client):
    a = await sign_in(client, "nm-a")
    x = await sign_in(client, "nm-x")
    crew = await _crew(client, a)
    for path in (f"/crews/{crew['id']}", f"/crews/{crew['id']}/members", f"/crews/{crew['id']}/challenges"):
        r = await client.get(path, headers=x)
        assert r.status_code == 404 and r.json()["code"] == "not_found", path
    assert (await client.post(f"/crews/{crew['id']}/invitations", headers=x, json={})).status_code == 404


async def test_bad_codes_and_revoked_or_full_invites(client):
    a = await sign_in(client, "full-a")
    b = await sign_in(client, "full-b")
    crew = await _crew(client, a)
    assert (await client.post("/invitations/ZZZZZZZZ/accept", headers=b)).status_code == 404
    inv = await _invite(client, a, crew["id"])
    assert (await client.delete(f"/crews/{crew['id']}/invitations/{inv['id']}", headers=a)).status_code == 204
    r = await client.post(f"/invitations/{inv['code']}/accept", headers=b)
    assert r.status_code == 410 and r.json()["code"] == "not_joinable"


async def test_crew_name_rules(client):
    a = await sign_in(client, "name-a")
    for bad in ("ab", "x" * 41, "visit www.example.com", "http://spam.io"):
        r = await client.post("/crews", headers=a, json={"name": bad})
        assert r.status_code == 422, bad


async def test_roles_transfer_remove_and_owner_leave(client):
    a = await sign_in(client, "role-a")
    b = await sign_in(client, "role-b")
    c = await sign_in(client, "role-c")
    crew = await _crew(client, a)
    code = (await _invite(client, a, crew["id"]))["code"]
    for h in (b, c):
        assert (await client.post(f"/invitations/{code}/accept", headers=h)).status_code == 200
    bid, cid = await _uid(client, b), await _uid(client, c)

    r = await client.delete(f"/crews/{crew['id']}/members/{cid}", headers=b)
    assert r.status_code == 403 and r.json()["code"] == "not_owner"
    assert (await client.delete(f"/crews/{crew['id']}/members/{cid}", headers=a)).status_code == 204
    assert (await client.get(f"/crews/{crew['id']}", headers=c)).status_code == 404

    r = await client.post(f"/crews/{crew['id']}/owner", headers=a, json={"user_id": bid})
    assert r.status_code == 200 and r.json()["role"] == "MEMBER"
    assert (await client.get(f"/crews/{crew['id']}", headers=b)).json()["role"] == "OWNER"

    # The last owner leaving hands ownership to the longest-standing member
    assert (await client.post(f"/crews/{crew['id']}/leave", headers=b)).status_code == 204
    assert (await client.get(f"/crews/{crew['id']}", headers=a)).json()["role"] == "OWNER"
    assert (await client.post(f"/crews/{crew['id']}/leave", headers=a)).status_code == 204
    assert (await client.get("/crews", headers=a)).json() == []


async def test_block_hides_members_both_ways(client):
    a = await sign_in(client, "blk-a", display_name="Ada")
    b = await sign_in(client, "blk-b", display_name="Bora")
    crew = await _crew(client, a)
    code = (await _invite(client, a, crew["id"]))["code"]
    await client.post(f"/invitations/{code}/accept", headers=b)
    assert (await client.post("/blocks", headers=a, json={"user_id": await _uid(client, b)})).status_code == 204
    assert [m["display_name"] for m in (await client.get(f"/crews/{crew['id']}/members", headers=a)).json()] == ["Ada"]
    assert [m["display_name"] for m in (await client.get(f"/crews/{crew['id']}/members", headers=b)).json()] == ["Bora"]
    assert [x["display_name"] for x in (await client.get("/blocks", headers=a)).json()] == ["Bora"]
    assert (await client.delete(f"/blocks/{await _uid(client, b)}", headers=a)).status_code == 204
    assert len((await client.get(f"/crews/{crew['id']}/members", headers=a)).json()) == 2


async def test_report_fixed_reasons_only(client):
    a = await sign_in(client, "rep-a")
    b = await sign_in(client, "rep-b")
    crew = await _crew(client, a)
    code = (await _invite(client, a, crew["id"]))["code"]
    await client.post(f"/invitations/{code}/accept", headers=b)
    ok = await client.post(
        "/reports", headers=b, json={"target_type": "CREW_NAME", "target_id": crew["id"], "reason": "HARASSMENT"}
    )
    assert ok.status_code == 202
    dup = await client.post(
        "/reports", headers=b, json={"target_type": "CREW_NAME", "target_id": crew["id"], "reason": "HARASSMENT"}
    )
    assert dup.status_code == 202
    free = await client.post(
        "/reports", headers=b, json={"target_type": "PROFILE", "target_id": await _uid(client, a), "reason": "rude!"}
    )
    assert free.status_code == 422
    stranger = await sign_in(client, "rep-x")
    r = await client.post(
        "/reports",
        headers=stranger,
        json={"target_type": "PROFILE", "target_id": await _uid(client, a), "reason": "SPAM"},
    )
    assert r.status_code == 404  # only people you share a Crew with


async def test_reactions_are_a_fixed_set(client):
    a = await sign_in(client, "rx-a")
    crew = await _crew(client, a)
    target = crew["id"]
    ok = await client.post(
        f"/crews/{crew['id']}/reactions",
        headers=a,
        json={"target_type": "CHALLENGE_PROGRESS", "target_id": target, "kind": "CHEER"},
    )
    assert ok.status_code == 201
    bad = await client.post(
        f"/crews/{crew['id']}/reactions",
        headers=a,
        json={"target_type": "CHALLENGE_PROGRESS", "target_id": target, "kind": "great job!"},
    )
    assert bad.status_code == 422


def test_no_message_or_chat_routes_exist():
    from project_next_api.main import create_app

    app = create_app()
    paths = [r.path for r in app.router.routes if hasattr(r, "path")]
    for sub in getattr(app.router, "routes", []):
        paths += [x.path for x in getattr(getattr(sub, "router", None), "routes", []) if hasattr(x, "path")]
    assert not [p for p in paths if any(w in p for w in ("message", "chat", "comment", "/posts"))]
