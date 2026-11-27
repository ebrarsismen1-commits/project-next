"""D-072: SENSITIVE_DATA_PROCESSING is the Fuel (food-logging) consent. Arena must never require it, or anyone who
skips food logging could not take part (D-017)."""

import pathlib
import re

from fastapi.routing import APIRoute

from tests.conftest import sign_in
from tests.integration.test_arena_flow import TZ, _setup
from tests.integration.test_arena_integration import _par_challenge

FUEL = "SENSITIVE_DATA_PROCESSING"
HEALTH = ("HEALTH_STEPS", "HEALTH_WORKOUTS", "HEALTH_DISTANCE")


async def _without_fuel(client, subject):
    h = await sign_in(client, subject, consents=False, timezone=TZ)
    for p in HEALTH:
        await client.post("/me/consents", headers=h, json={"purpose": p, "granted": True, "notice_version": "test"})
    consents = (await client.get("/me/consents", headers=h)).json()
    assert not any(c["purpose"] == FUEL and c["granted"] for c in consents)
    return h


async def test_fuel_consent_off_can_create_join_and_complete_setup(client):
    a = await _without_fuel(client, "d072-a")
    b = await _without_fuel(client, "d072-b")
    _, ch, _ = await _par_challenge(client, a, [])  # creator without Fuel consent
    r = await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=b)
    assert r.status_code == 200, r.text
    for h in (a, b):
        assert (await _setup(client, h, ch["id"]))["me"]["state"] in ("READY", "JOINED", "ACTIVE")


def test_no_arena_route_checks_the_fuel_consent():
    """Grep-style: nothing in the arena module, or behind any /arena route or /crews/{id}/challenges, names it."""
    from project_next_api.main import create_app

    root = pathlib.Path(__file__).resolve().parents[2] / "src" / "project_next_api"
    arena = root / "modules" / "arena"
    hits = [str(p.relative_to(root)) for p in arena.rglob("*.py") if FUEL in p.read_text()]
    assert hits == []
    arena_routes = [
        r for r in create_app().routes if isinstance(r, APIRoute) and re.match(r"/api/v1/(arena/|crews/\{[^}]+\}/challenges)", r.path)
    ]
    assert arena_routes
    outside = {pathlib.Path(r.endpoint.__code__.co_filename).resolve() for r in arena_routes} - set(arena.rglob("*.py"))
    assert outside == set(), outside
