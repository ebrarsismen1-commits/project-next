"""D-072: SENSITIVE_DATA_PROCESSING is the Fuel (food-logging) consent. Arena must never require it, or anyone who
skips food logging could not take part (D-017)."""

import pathlib
import re
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

from tests.conftest import sign_in
from tests.integration.test_arena_flow import TZ, _crew_of, _setup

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
    crew = await _crew_of(client, a, [b])
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)
    body = {"template_id": "pgr.minutes_only", "name": "D-072", "start_date": start.isoformat(), "duration_days": 7}
    r = await client.post(f"/crews/{crew['id']}/challenges", headers=a, json=body)  # creator without Fuel consent
    assert r.status_code == 201, r.text
    ch = r.json()
    assert (await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)).status_code == 200
    r = await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=b)
    assert r.status_code == 200, r.text
    for h in (a, b):
        assert (await _setup(client, h, ch["id"]))["state"] in ("READY", "JOINED", "ACTIVE")


def test_no_arena_route_checks_the_fuel_consent():
    """Grep-style: every /arena/* and /crews/{id}/challenges route is declared in the arena module, and nothing in
    that module names the Fuel consent purpose."""
    root = pathlib.Path(__file__).resolve().parents[2] / "src" / "project_next_api"
    arena = root / "modules" / "arena"
    route = re.compile(r'@router\.\w+\(\s*"(/arena/[^"]*|/crews/\{[^}]+\}/challenges[^"]*)"')
    declared = {p: route.findall(p.read_text()) for p in root.rglob("*.py")}
    assert declared[arena / "router.py"], "arena routes not found"
    outside = {str(p.relative_to(root)): r for p, r in declared.items() if r and arena not in p.parents}
    assert outside == {}
    assert [str(p.relative_to(root)) for p in arena.rglob("*.py") if FUEL in p.read_text()] == []
