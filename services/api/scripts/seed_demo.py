"""Seed a demo account with sample data through the LOCAL API (DEV-ONLY sign-in).

Usage: make seed-demo   (API must be running on 127.0.0.1:8000)
"""

from datetime import UTC, datetime, timedelta

import httpx

BASE = "http://127.0.0.1:8000/api/v1"
SUBJECT = "demo-founder"

MEALS = [
    ("BREAKFAST", "simit", "simit-1", 1),
    ("BREAKFAST", "white-cheese", "white-cheese-slice", 2),
    ("LUNCH", "lentil-soup", "lentil-soup-bowl", 1),
    ("LUNCH", "bulgur-pilaf", "bulgur-pilaf-plate", 1),
    ("DINNER", "chicken-breast-grilled", "chicken-breast-portion", 1),
    ("SNACK", "banana", "banana-1", 1),
]


def main() -> None:
    with httpx.Client(base_url=BASE, timeout=10) as c:
        r = c.post(
            "/auth/dev",
            json={
                "subject": SUBJECT,
                "birth_year_month": "1996-04",
                "display_name": "Demo",
                "locale": "en",
                "timezone": "Europe/Istanbul",
                "region": "TR",
            },
        )
        r.raise_for_status()
        h = {"Authorization": f"Bearer {r.json()['access_token']}"}
        for p in ("SENSITIVE_DATA_PROCESSING", "HEALTH_STEPS", "HEALTH_WORKOUTS", "HEALTH_DISTANCE"):
            c.post("/me/consents", headers=h, json={"purpose": p, "granted": True, "notice_version": "demo"})
        today = datetime.now(UTC).astimezone().date()
        for back in range(5):
            d = today - timedelta(days=back)
            start = datetime(d.year, d.month, d.day, 6, 30, tzinfo=UTC)
            c.post(
                "/track/activities",
                headers=h,
                json={
                    "activity_type": "running" if back % 2 == 0 else "yoga",
                    "started_at": start.isoformat(),
                    "ended_at": (start + timedelta(minutes=30 + back * 5)).isoformat(),
                    "timezone": "Europe/Istanbul",
                    "distance_m": 5000 if back % 2 == 0 else None,
                },
            )
            c.post(
                "/track/step-samples/batch",
                headers=h,
                json={
                    "items": [
                        {
                            "source": "DEVICE:healthkit",
                            "source_device_key": "healthkit:phone",
                            "source_id": f"demo-{d}-{i}",
                            "started_at": (start + timedelta(hours=i)).isoformat(),
                            "ended_at": (start + timedelta(hours=i, minutes=20)).isoformat(),
                            "steps": 900 + 50 * i,
                        }
                        for i in range(8)
                    ]
                },
            )
        for meal, food, serving, qty in MEALS:
            c.post(
                "/fuel/logs",
                headers=h,
                json={
                    "local_date": today.isoformat(),
                    "meal": meal,
                    "food_id": food,
                    "serving_id": serving,
                    "quantity": qty,
                },
            ).raise_for_status()
        print("Seeded demo user:", SUBJECT)
        print(c.get(f"/home/summary?day={today}", headers=h).json())


if __name__ == "__main__":
    main()
