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
                "display_name": "Deniz Yıldız",
                "locale": "en",
                "timezone": "Europe/Istanbul",
                "region": "TR",
            },
        )
        r.raise_for_status()
        h = {"Authorization": f"Bearer {r.json()['access_token']}"}
        # The demo account has finished onboarding (S-015..S-018).
        c.patch("/me", headers=h, json={"onboarding_done": True}).raise_for_status()
        for p in ("SENSITIVE_DATA_PROCESSING", "HEALTH_STEPS", "HEALTH_WORKOUTS", "HEALTH_DISTANCE"):
            c.post("/me/consents", headers=h, json={"purpose": p, "granted": True, "notice_version": "demo"})
        today = datetime.now(UTC).astimezone().date()
        # 5 weeks of HealthKit-style history so a personal weekly par exists (CD-043: 28+ days, 4+ recorded in 14).
        # Daily totals vary by weekday; one rest day a week. Older workouts come in as device activities because
        # manual entries are limited to 48 h (D-059).
        pattern = [8400, 9100, 7600, 10200, 8800, 11900, 0]  # Mon..Sun
        workouts = {0: ("running", 32), 2: ("yoga", 45), 3: ("cycling", 50), 5: ("walking", 70)}
        steps, device = [], []
        for back in range(35, -1, -1):
            d = today - timedelta(days=back)
            total = pattern[d.weekday()] + (back * 137) % 900 - 450 if pattern[d.weekday()] else 0
            if back == 0:
                total = 5200  # today, partway through the day
            for i in range(8):
                start = datetime(d.year, d.month, d.day, 6, 0, tzinfo=UTC) + timedelta(hours=i)
                if total:
                    steps.append(
                        {
                            "source": "DEVICE:healthkit",
                            "source_device_key": "healthkit:phone",
                            "source_id": f"demo-{d}-{i}",
                            "started_at": start.isoformat(),
                            "ended_at": (start + timedelta(minutes=25)).isoformat(),
                            "steps": round(total / 8),
                        }
                    )
            w = workouts.get(d.weekday())
            if w and back >= 2:
                start = datetime(d.year, d.month, d.day, 15, 30, tzinfo=UTC)
                device.append(
                    {
                        "source": "DEVICE:healthkit",
                        "source_id": f"demo-w-{d}",
                        "activity_type": w[0],
                        "started_at": start.isoformat(),
                        "ended_at": (start + timedelta(minutes=w[1])).isoformat(),
                        "timezone": "Europe/Istanbul",
                        "has_workout_summary": True,
                        "distance_m": {"running": 5200, "cycling": 18000, "walking": 5600}.get(w[0]),
                    }
                )
        c.post("/track/step-samples/batch", headers=h, json={"items": steps}).raise_for_status()
        c.post("/track/device-activities/batch", headers=h, json={"items": device}).raise_for_status()
        now = datetime.now(UTC)
        for hours_ago, kind, minutes in ((26, "strength_training", 40), (3, "running", 30)):
            start = now - timedelta(hours=hours_ago)
            c.post(
                "/track/activities",
                headers=h,
                json={
                    "activity_type": kind,
                    "started_at": start.isoformat(),
                    "ended_at": (start + timedelta(minutes=minutes)).isoformat(),
                    "timezone": "Europe/Istanbul",
                    "distance_m": 5000 if kind == "running" else None,
                },
            ).raise_for_status()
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
