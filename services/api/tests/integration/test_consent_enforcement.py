"""Brand P0-2/P0-3: health and fuel data are refused unless the matching consent is granted."""

from datetime import UTC, datetime, timedelta

from tests.conftest import sign_in

NOW = datetime.now(UTC) - timedelta(hours=2)
STEP = {
    "source": "DEVICE:healthkit",
    "source_device_key": "healthkit:phone",
    "source_id": "s1",
    "started_at": NOW.isoformat(),
    "ended_at": (NOW + timedelta(minutes=10)).isoformat(),
    "steps": 500,
}
WORKOUT = {
    "source": "DEVICE:healthkit",
    "source_id": "w1",
    "activity_type": "running",
    "timezone": "UTC",
    "started_at": NOW.isoformat(),
    "ended_at": (NOW + timedelta(minutes=30)).isoformat(),
}
FOOD = {"local_date": NOW.date().isoformat(), "meal": "LUNCH", "food_id": "lentil-soup", "quantity": 1}


async def grant(client, h, purpose, granted=True):
    await client.post("/me/consents", headers=h, json={"purpose": purpose, "granted": granted, "notice_version": "t"})


async def test_steps_refused_without_consent_then_accepted(client):
    h = await sign_in(client, consents=False)
    r = await client.post("/track/step-samples/batch", headers=h, json={"items": [STEP]})
    assert r.status_code == 403 and r.json()["code"] == "consent_required"
    await grant(client, h, "HEALTH_STEPS")
    assert (await client.post("/track/step-samples/batch", headers=h, json={"items": [STEP]})).status_code == 200


async def test_workouts_refused_without_consent(client):
    h = await sign_in(client, consents=False)
    r = await client.post("/track/device-activities/batch", headers=h, json={"items": [WORKOUT]})
    assert r.status_code == 403 and r.json()["code"] == "consent_required"
    await grant(client, h, "HEALTH_WORKOUTS")
    assert (
        await client.post("/track/device-activities/batch", headers=h, json={"items": [WORKOUT]})
    ).status_code == 200


async def test_distance_requires_its_own_consent(client):
    h = await sign_in(client, consents=False)
    await grant(client, h, "HEALTH_WORKOUTS")
    r = await client.post(
        "/track/device-activities/batch", headers=h, json={"items": [{**WORKOUT, "distance_m": 5000}]}
    )
    assert r.status_code == 403 and r.json()["code"] == "consent_required"


async def test_revoked_consent_refuses_again(client):
    h = await sign_in(client, consents=False)
    await grant(client, h, "HEALTH_STEPS")
    await grant(client, h, "HEALTH_STEPS", granted=False)
    r = await client.post("/track/step-samples/batch", headers=h, json={"items": [STEP]})
    assert r.status_code == 403


async def test_fuel_log_refused_without_consent(client):
    h = await sign_in(client, consents=False)
    r = await client.post("/fuel/logs", headers=h, json=FOOD)
    assert r.status_code == 403 and r.json()["code"] == "consent_required"
    await grant(client, h, "SENSITIVE_DATA_PROCESSING")
    assert (await client.post("/fuel/logs", headers=h, json=FOOD)).status_code == 201


async def test_manual_activity_needs_no_health_consent(client):
    h = await sign_in(client, consents=False)
    r = await client.post(
        "/track/activities",
        headers=h,
        json={
            "activity_type": "running",
            "timezone": "UTC",
            "started_at": NOW.isoformat(),
            "ended_at": (NOW + timedelta(minutes=20)).isoformat(),
        },
    )
    assert r.status_code == 201


async def test_reads_refuse_or_hide_without_consent(client):
    h = await sign_in(client, consents=False)
    d = NOW.date().isoformat()
    for path in (
        f"/track/daily-steps?from_date={d}&to_date={d}",
        f"/fuel/logs?date={d}",
        f"/fuel/summary?from_date={d}&to_date={d}",
    ):
        r = await client.get(path, headers=h)
        assert r.status_code == 403 and r.json()["code"] == "consent_required", path
    day = (await client.get(f"/track/daily-summary?from_date={d}&to_date={d}", headers=h)).json()[0]
    assert day["steps"] is None  # manual activity stats stay; steps hidden without HEALTH_STEPS
    home = (await client.get(f"/home/summary?day={d}", headers=h)).json()
    assert home["fuel"] is None and home["typical_daily_steps"] is None


async def test_reads_allowed_with_consent(client):
    h = await sign_in(client)
    d = NOW.date().isoformat()
    assert (await client.get(f"/fuel/logs?date={d}", headers=h)).status_code == 200
    assert (await client.get(f"/track/daily-steps?from_date={d}&to_date={d}", headers=h)).status_code == 200
