"""Track API: manual log, HealthKit ingest, upsert, time-union cache, OV-8, OV-11."""

from tests.conftest import sign_in


def act(start, end, type_="running", **kw):
    return {"activity_type": type_, "started_at": start, "ended_at": end, "timezone": "Europe/Istanbul", **kw}


async def test_manual_activity_and_daily_summary(client):
    h = await sign_in(client)
    r = await client.post(
        "/track/activities", headers=h, json=act("2026-12-01T07:00:00Z", "2026-12-01T07:40:00Z", distance_m=6000)
    )
    assert r.status_code == 201 and r.json()["trust"] == "SELF_REPORTED" and r.json()["activity_family"] == "WALK_RUN"
    day = (await client.get("/track/daily-summary?from_date=2026-12-01&to_date=2026-12-01", headers=h)).json()[0]
    assert day["active_minutes"] == 40 and day["sessions"] == 1 and day["distance_m"] == 6000


async def test_validation_end_before_start(client):
    h = await sign_in(client)
    r = await client.post("/track/activities", headers=h, json=act("2026-12-01T08:00:00Z", "2026-12-01T07:00:00Z"))
    assert r.status_code == 422 and r.json()["code"] == "validation_failed"


async def test_step_samples_upsert_and_union(client):
    h = await sign_in(client)
    batch = {
        "items": [
            {
                "source": "DEVICE:healthkit",
                "source_device_key": "healthkit:phone",
                "source_id": "s1",
                "started_at": "2026-12-01T07:00:00Z",
                "ended_at": "2026-12-01T07:10:00Z",
                "steps": 600,
            },
            {
                "source": "DEVICE:healthkit",
                "source_device_key": "healthkit:phone",
                "source_id": "s2",
                "started_at": "2026-12-01T07:05:00Z",
                "ended_at": "2026-12-01T07:15:00Z",
                "steps": 300,
            },
        ]
    }
    r = await client.post("/track/step-samples/batch", headers=h, json=batch)
    assert r.json() == {"inserted": 2, "updated": 0, "unchanged": 0, "rejected": []}
    again = await client.post("/track/step-samples/batch", headers=h, json=batch)
    assert again.json()["unchanged"] == 2
    days = (await client.get("/track/daily-steps?from_date=2026-12-01&to_date=2026-12-01", headers=h)).json()
    assert days[0]["steps"] == 750 and days[0]["overlap_corrected"] is True
    # TU-9 via the API: re-upload with new value replaces the old one.
    batch["items"][1]["steps"] = 0
    await client.post("/track/step-samples/batch", headers=h, json=batch)
    days = (await client.get("/track/daily-steps?from_date=2026-12-01&to_date=2026-12-01", headers=h)).json()
    assert days[0]["steps"] == 600


async def test_device_import_idempotent_and_merge(client):
    h = await sign_in(client)
    items = {
        "items": [
            {
                **act("2026-12-01T06:00:00Z", "2026-12-01T06:40:00Z"),
                "source": "DEVICE:healthkit",
                "source_id": "w1",
                "has_workout_summary": True,
                "distance_m": 5000,
            },
            {
                **act("2026-12-01T06:00:00Z", "2026-12-01T06:40:00Z", type_="walking"),
                "source": "DEVICE:healthkit",
                "source_id": "p1",
                "distance_m": 5600,
            },
        ]
    }
    assert (await client.post("/track/device-activities/batch", headers=h, json=items)).json()["inserted"] == 2
    assert (await client.post("/track/device-activities/batch", headers=h, json=items)).json()["unchanged"] == 2
    acts = {a["source_id"]: a for a in (await client.get("/track/activities", headers=h)).json()}
    assert acts["p1"]["merged_into_id"] == acts["w1"]["id"]
    day = (await client.get("/track/daily-summary?from_date=2026-12-01&to_date=2026-12-01", headers=h)).json()[0]
    assert day["distance_m"] == 5000 and day["active_minutes"] == 40


async def test_ov8_same_workout_question(client):
    h = await sign_in(client)
    await client.post(
        "/track/device-activities/batch",
        headers=h,
        json={
            "items": [
                {**act("2026-12-01T10:05:00Z", "2026-12-01T10:45:00Z"), "source": "DEVICE:healthkit", "source_id": "d1"}
            ]
        },
    )
    m = (
        await client.post("/track/activities", headers=h, json=act("2026-12-01T10:00:00Z", "2026-12-01T10:45:00Z"))
    ).json()
    assert m["hold_reason"] == "SAME_WORKOUT_QUESTION"
    r = (await client.post(f"/track/activities/{m['id']}/same-workout", headers=h, json={"same": True})).json()
    assert r["hold_reason"] is None and r["merged_into_id"] is not None


async def test_ov11_edit_moves_record_out_of_group(client):
    h = await sign_in(client)
    await client.post(
        "/track/device-activities/batch",
        headers=h,
        json={
            "items": [
                {
                    **act("2026-12-01T10:00:00Z", "2026-12-01T11:00:00Z"),
                    "source": "DEVICE:healthkit",
                    "source_id": "a",
                    "has_workout_summary": True,
                },
                {**act("2026-12-01T10:30:00Z", "2026-12-01T11:00:00Z"), "source": "DEVICE:healthkit", "source_id": "b"},
            ]
        },
    )
    acts = {a["source_id"]: a for a in (await client.get("/track/activities", headers=h)).json()}
    assert acts["b"]["merged_into_id"] == acts["a"]["id"]
    await client.post(
        "/track/device-activities/batch",
        headers=h,
        json={
            "items": [
                {**act("2026-12-01T12:00:00Z", "2026-12-01T12:30:00Z"), "source": "DEVICE:healthkit", "source_id": "b"}
            ]
        },
    )
    acts = {a["source_id"]: a for a in (await client.get("/track/activities", headers=h)).json()}
    assert acts["b"]["merged_into_id"] is None
    day = (await client.get("/track/daily-summary?from_date=2026-12-01&to_date=2026-12-01", headers=h)).json()[0]
    assert day["active_minutes"] == 90


async def test_tu5_phone_and_watch_two_rows(client):
    h = await sign_in(client)
    same = {
        "source": "DEVICE:healthkit",
        "started_at": "2026-12-01T09:00:00Z",
        "ended_at": "2026-12-01T09:10:00Z",
        "steps": 600,
    }
    await client.post(
        "/track/step-samples/batch",
        headers=h,
        json={
            "items": [
                {**same, "source_device_key": "healthkit:phone", "source_id": "p1"},
                {**same, "source_device_key": "healthkit:watch", "source_id": "w1"},
            ]
        },
    )
    rows = (await client.get("/track/daily-steps?from_date=2026-12-01&to_date=2026-12-01", headers=h)).json()
    assert sorted((r["source_device_key"], r["steps"]) for r in rows) == [
        ("healthkit:phone", 600),
        ("healthkit:watch", 600),
    ]
    assert all(r["overlap_corrected"] is False for r in rows)


async def test_other_users_data_not_visible(client):
    a = await sign_in(client, "a")
    b = await sign_in(client, "b")
    await client.post("/track/activities", headers=a, json=act("2026-12-01T07:00:00Z", "2026-12-01T07:30:00Z"))
    assert (await client.get("/track/activities", headers=b)).json() == []
