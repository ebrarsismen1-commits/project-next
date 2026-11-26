"""Track API: manual log, HealthKit ingest, upsert, time-union cache, OV-8, OV-11."""

from datetime import UTC as _UTC
from datetime import datetime as _dt
from datetime import timedelta as _td

from tests.conftest import sign_in

Y = (_dt.now(_UTC) - _td(days=1)).date().isoformat()  # manual entries must be within 48 h (D-059)


def act(start, end, type_="running", **kw):
    return {"activity_type": type_, "started_at": start, "ended_at": end, "timezone": "Europe/Istanbul", **kw}


async def test_manual_activity_and_daily_summary(client):
    h = await sign_in(client)
    r = await client.post("/track/activities", headers=h, json=act(f"{Y}T07:00:00Z", f"{Y}T07:40:00Z", distance_m=6000))
    assert r.status_code == 201 and r.json()["trust"] == "SELF_REPORTED" and r.json()["activity_family"] == "WALK_RUN"
    day = (await client.get(f"/track/daily-summary?from_date={Y}&to_date={Y}", headers=h)).json()[0]
    assert day["active_minutes"] == 40 and day["sessions"] == 1 and day["distance_m"] == 6000


async def test_validation_end_before_start(client):
    h = await sign_in(client)
    r = await client.post("/track/activities", headers=h, json=act(f"{Y}T08:00:00Z", f"{Y}T07:00:00Z"))
    assert r.status_code == 422 and r.json()["code"] == "validation_failed"


async def test_step_samples_upsert_and_union(client):
    h = await sign_in(client)
    batch = {
        "items": [
            {
                "source": "DEVICE:healthkit",
                "source_device_key": "healthkit:phone",
                "source_id": "s1",
                "started_at": f"{Y}T07:00:00Z",
                "ended_at": f"{Y}T07:10:00Z",
                "steps": 600,
            },
            {
                "source": "DEVICE:healthkit",
                "source_device_key": "healthkit:phone",
                "source_id": "s2",
                "started_at": f"{Y}T07:05:00Z",
                "ended_at": f"{Y}T07:15:00Z",
                "steps": 300,
            },
        ]
    }
    r = await client.post("/track/step-samples/batch", headers=h, json=batch)
    assert r.json() == {"inserted": 2, "updated": 0, "unchanged": 0, "rejected": []}
    again = await client.post("/track/step-samples/batch", headers=h, json=batch)
    assert again.json()["unchanged"] == 2
    days = (await client.get(f"/track/daily-steps?from_date={Y}&to_date={Y}", headers=h)).json()
    assert days[0]["steps"] == 750 and days[0]["overlap_corrected"] is True
    # TU-9 via the API: re-upload with new value replaces the old one.
    batch["items"][1]["steps"] = 0
    await client.post("/track/step-samples/batch", headers=h, json=batch)
    days = (await client.get(f"/track/daily-steps?from_date={Y}&to_date={Y}", headers=h)).json()
    assert days[0]["steps"] == 600


async def test_device_import_idempotent_and_merge(client):
    h = await sign_in(client)
    items = {
        "items": [
            {
                **act(f"{Y}T06:00:00Z", f"{Y}T06:40:00Z"),
                "source": "DEVICE:healthkit",
                "source_id": "w1",
                "has_workout_summary": True,
                "distance_m": 5000,
            },
            {
                **act(f"{Y}T06:00:00Z", f"{Y}T06:40:00Z", type_="walking"),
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
    day = (await client.get(f"/track/daily-summary?from_date={Y}&to_date={Y}", headers=h)).json()[0]
    assert day["distance_m"] == 5000 and day["active_minutes"] == 40


async def test_ov8_same_workout_question(client):
    h = await sign_in(client)
    await client.post(
        "/track/device-activities/batch",
        headers=h,
        json={"items": [{**act(f"{Y}T10:05:00Z", f"{Y}T10:45:00Z"), "source": "DEVICE:healthkit", "source_id": "d1"}]},
    )
    m = (await client.post("/track/activities", headers=h, json=act(f"{Y}T10:00:00Z", f"{Y}T10:45:00Z"))).json()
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
                    **act(f"{Y}T10:00:00Z", f"{Y}T11:00:00Z"),
                    "source": "DEVICE:healthkit",
                    "source_id": "a",
                    "has_workout_summary": True,
                },
                {**act(f"{Y}T10:30:00Z", f"{Y}T11:00:00Z"), "source": "DEVICE:healthkit", "source_id": "b"},
            ]
        },
    )
    acts = {a["source_id"]: a for a in (await client.get("/track/activities", headers=h)).json()}
    assert acts["b"]["merged_into_id"] == acts["a"]["id"]
    await client.post(
        "/track/device-activities/batch",
        headers=h,
        json={"items": [{**act(f"{Y}T12:00:00Z", f"{Y}T12:30:00Z"), "source": "DEVICE:healthkit", "source_id": "b"}]},
    )
    acts = {a["source_id"]: a for a in (await client.get("/track/activities", headers=h)).json()}
    assert acts["b"]["merged_into_id"] is None
    day = (await client.get(f"/track/daily-summary?from_date={Y}&to_date={Y}", headers=h)).json()[0]
    assert day["active_minutes"] == 90


async def test_tu5_phone_and_watch_two_rows(client):
    h = await sign_in(client)
    same = {
        "source": "DEVICE:healthkit",
        "started_at": f"{Y}T09:00:00Z",
        "ended_at": f"{Y}T09:10:00Z",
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
    rows = (await client.get(f"/track/daily-steps?from_date={Y}&to_date={Y}", headers=h)).json()
    assert sorted((r["source_device_key"], r["steps"]) for r in rows) == [
        ("healthkit:phone", 600),
        ("healthkit:watch", 600),
    ]
    assert all(r["overlap_corrected"] is False for r in rows)


async def test_other_users_data_not_visible(client):
    a = await sign_in(client, "a")
    b = await sign_in(client, "b")
    await client.post("/track/activities", headers=a, json=act(f"{Y}T07:00:00Z", f"{Y}T07:30:00Z"))
    assert (await client.get("/track/activities", headers=b)).json() == []


async def test_backdate_limit_48h_rolling(client):
    # D-059: manual entries may start at most 48 h before entry time (rolling).
    from datetime import UTC, datetime, timedelta

    h = await sign_in(client)
    now = datetime.now(UTC)
    ok_start = now - timedelta(hours=47, minutes=50)
    ok = await client.post(
        "/track/activities", headers=h, json=act(ok_start.isoformat(), (ok_start + timedelta(minutes=30)).isoformat())
    )
    assert ok.status_code == 201
    old_start = now - timedelta(hours=48, minutes=10)
    old = await client.post(
        "/track/activities", headers=h, json=act(old_start.isoformat(), (old_start + timedelta(minutes=30)).isoformat())
    )
    assert old.status_code == 422 and old.json()["code"] == "backdate_limit_exceeded"
    future = now + timedelta(hours=2)
    fut = await client.post(
        "/track/activities", headers=h, json=act(future.isoformat(), (future + timedelta(minutes=30)).isoformat())
    )
    assert fut.status_code == 422 and fut.json()["code"] == "activity_in_future"


async def test_home_summary_reference_fields(client):
    h = await sign_in(client, display_name="Ana Yılmaz")
    s = (await client.get(f"/home/summary?day={Y}", headers=h)).json()
    assert {"typical_daily_steps", "active_days_7d"} <= set(s) and s["typical_daily_steps"] is None
    assert (await client.get("/me", headers=h)).json()["initials"] == "AY"


async def test_home_reference_needs_four_calibration_days(client):
    from datetime import date, datetime, timedelta

    h = await sign_in(client)
    today = date.fromisoformat(Y) + timedelta(days=1)

    async def steps_on(d, n):
        start = datetime(d.year, d.month, d.day, 9, 0).astimezone()
        r = await client.post(
            "/track/step-samples/batch",
            headers=h,
            json={
                "items": [
                    {
                        "source": "DEVICE:healthkit",
                        "source_device_key": "healthkit:phone",
                        "source_id": f"cal-{d}",
                        "started_at": start.isoformat(),
                        "ended_at": (start + timedelta(minutes=30)).isoformat(),
                        "steps": n,
                    }
                ]
            },
        )
        assert r.status_code == 200

    for back, n in ((1, 6000), (2, 8000), (3, 7000)):
        await steps_on(today - timedelta(days=back), n)
    s = (await client.get(f"/home/summary?day={today}", headers=h)).json()
    assert s["typical_daily_steps"] is None and s["steps_history_days"] == 3 and s["calibration_days"] == 4
    await steps_on(today - timedelta(days=4), 9000)
    s = (await client.get(f"/home/summary?day={today}", headers=h)).json()
    assert s["steps_history_days"] == 4 and s["typical_daily_steps"] == 7500
    assert (await client.get("/me", headers=h)).json()["member_since"] is not None
