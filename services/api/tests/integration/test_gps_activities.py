"""D-076 POST /track/gps-activities (GPS_API_DESIGN.md + Challenge GPS_RECORDING.md), test-first."""

import uuid
from datetime import UTC, datetime, timedelta

from tests.conftest import sign_in

T0 = (datetime.now(UTC) - timedelta(days=1)).replace(hour=7, minute=0, second=0, microsecond=0)
LAT, LON0 = 40.99, 29.03
M_PER_DEG_LON = 84_000.0  # close enough at 41° N for test geometry


def points(n=201, step_m=10.0, dt_s=3, **kw):
    return [
        {
            "t": int((T0 + timedelta(seconds=i * dt_s)).timestamp() * 1000),
            "lat": LAT,
            "lon": LON0 + i * step_m / M_PER_DEG_LON,
            "h_acc": 5.0,
            "speed": step_m / dt_s,
            "alt": 10.0 + (i % 3),
            "simulated": kw.get("simulated", False),
            "accessory": None,
        }
        for i in range(n)
    ]


def body(rid=None, pts=None, sport="running", **kw):
    pts = pts if pts is not None else points()
    return {
        "recording_id": rid or str(uuid.uuid4()),
        "activity_type": sport,
        "started_at": (T0).isoformat(),
        "ended_at": (T0 + timedelta(minutes=10)).isoformat(),
        "timezone": "Europe/Istanbul",
        "summary": {"distance_m": 99999, "moving_s": 1, "elapsed_s": 600, "pause_count": 0},
        "points": pts,
        "pauses": [],
        "keep_route": True,
        **kw,
    }


async def gps_sign_in(client, **kw):
    h = await sign_in(client, **kw)
    await client.post(
        "/me/consents", headers=h, json={"purpose": "LOCATION_RECORDING", "granted": True, "notice_version": "t"}
    )
    return h


async def post(client, h, b):
    return await client.post("/track/gps-activities", headers={**h, "Idempotency-Key": b["recording_id"]}, json=b)


async def test_consent_required(client):
    h = await sign_in(client)
    r = await post(client, h, body())
    assert r.status_code == 403 and r.json()["code"] == "consent_required"


async def test_server_distance_wins_and_source_is_app_gps(client):
    h = await gps_sign_in(client)
    r = await post(client, h, body())
    assert r.status_code == 201, r.text
    a = r.json()
    assert a["source"] == "APP:gps" and a["trust"] == "DEVICE_SOURCED"
    assert 1900 < a["distance_m"] < 2100  # not the client's 99,999
    assert a["route_stored"] is True


async def test_idempotent_by_recording_id(client):
    h = await gps_sign_in(client)
    b = body()
    first = (await post(client, h, b)).json()
    again = await post(client, h, b)
    assert again.status_code == 201 and again.json()["id"] == first["id"]
    acts = (await client.get("/track/activities", headers=h)).json()
    assert len([x for x in acts if x["source"] == "APP:gps"]) == 1


async def test_not_subject_to_manual_daily_limit(client):
    h = await gps_sign_in(client)
    for i in range(12):
        b = body()
        for p in b["points"]:
            p["t"] += i * 3_600_000  # a separate hour each
        r = await post(client, h, b)
        assert r.status_code == 201, (i, r.text)


async def test_route_is_owner_only_and_trimmed(client):
    h = await gps_sign_in(client)
    a = (await post(client, h, body())).json()
    mine = await client.get(f"/track/gps-activities/{a['id']}/route", headers=h)
    assert mine.status_code == 200
    pts = mine.json()["points"]
    assert len(pts) < 201  # 200 m trimmed at each end
    other = await gps_sign_in(client, subject="someone-else")
    assert (await client.get(f"/track/gps-activities/{a['id']}/route", headers=other)).status_code == 404


async def test_minor_route_is_never_stored(client):
    h = await gps_sign_in(client, subject="teen", birth=f"{datetime.now(UTC).year - 17}-01")
    a = (await post(client, h, body())).json()
    assert a["route_stored"] is False and 1900 < a["distance_m"] < 2100
    assert (await client.get(f"/track/gps-activities/{a['id']}/route", headers=h)).status_code == 404


async def test_keep_route_false_stores_totals_only(client):
    h = await gps_sign_in(client)
    a = (await post(client, h, body(keep_route=False))).json()
    assert a["route_stored"] is False


async def test_simulated_is_held(client):
    h = await gps_sign_in(client)
    a = (await post(client, h, body(pts=points(simulated=True)))).json()
    assert a["hold_reason"] == "GPS_SIMULATED"


async def test_app_gps_is_canonical_over_healthkit_copy(client):
    h = await gps_sign_in(client)
    a = (await post(client, h, body())).json()
    hk = {
        "items": [
            {
                "source": "DEVICE:healthkit",
                "source_id": "watch-1",
                "activity_type": "running",
                "started_at": T0.isoformat(),
                "ended_at": (T0 + timedelta(minutes=10)).isoformat(),
                "timezone": "Europe/Istanbul",
                "distance_m": 2100,
                "has_workout_summary": True,
            }
        ]
    }
    r = await client.post("/track/device-activities/batch", headers=h, json=hk)
    assert r.status_code == 200, r.text
    acts = {x["source"]: x for x in (await client.get("/track/activities", headers=h)).json()}
    assert acts["DEVICE:healthkit"]["merged_into_id"] == a["id"]
    assert acts["APP:gps"]["merged_into_id"] is None


async def test_delete_removes_route(client):
    h = await gps_sign_in(client)
    a = (await post(client, h, body())).json()
    assert (await client.delete(f"/track/activities/{a['id']}", headers=h)).status_code == 204
    assert (await client.get(f"/track/gps-activities/{a['id']}/route", headers=h)).status_code == 404
