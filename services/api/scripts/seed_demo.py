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
        seed_arena(c, h)


# ---------------------------------------------------------------- Arena demo (Phase 4, D-067)
# Synthetic members only (no real people). Each has 5 weeks of device workouts, so pars come from history.
MEMBERS = [
    ("demo-ece", "Ece Kaya", [("running", 55), ("strength_training", 45), ("cycling", 60), ("walking", 50)]),
    ("demo-mert", "Mert Aydın", [("cycling", 70), ("running", 40), ("walking", 60), ("strength_training", 50)]),
    ("demo-zeynep", "Zeynep Arslan", [("yoga", 40), ("walking", 35), ("pilates", 30)]),
    ("demo-can", "Can Öztürk", [("running", 30), ("walking", 25)]),
    ("demo-defne", "Defne Ak", [("walking", 40), ("cycling", 35), ("yoga", 30)]),  # 16–17: minor projection
]
MINOR_SUBJECTS = {"demo-defne"}
CREW_NAME = "Sabah Ekibi"
PAR_STARTED_DAYS_AGO = 5
TZ = "Europe/Istanbul"


def _member(c: httpx.Client, subject: str, name: str) -> dict:
    minor_birth = f"{datetime.now(UTC).year - 17}-01"
    r = c.post(
        "/auth/dev",
        json={
            "subject": subject,
            "birth_year_month": minor_birth if subject in MINOR_SUBJECTS else "1994-09",
            "display_name": name,
            "locale": "tr",
            "timezone": TZ,
            "region": "TR",
        },
    )
    r.raise_for_status()
    h = {"Authorization": f"Bearer {r.json()['access_token']}"}
    c.patch("/me", headers=h, json={"onboarding_done": True})
    for p in ("SENSITIVE_DATA_PROCESSING", "HEALTH_STEPS", "HEALTH_WORKOUTS", "HEALTH_DISTANCE"):
        c.post("/me/consents", headers=h, json={"purpose": p, "granted": True, "notice_version": "demo"})
    return h


def _history(c: httpx.Client, h: dict, subject: str, plan: list, days: int = 35) -> None:
    today = datetime.now(UTC).date()
    items = []
    for back in range(days, 0, -1):
        d = today - timedelta(days=back)
        if (back + len(subject)) % 7 == 0:
            continue  # one rest day a week
        kind, minutes = plan[back % len(plan)]
        start = datetime(d.year, d.month, d.day, 5, 30, tzinfo=UTC)
        items.append(
            {
                "source": "DEVICE:healthkit",
                "source_id": f"{subject}-{d}",
                "activity_type": kind,
                "started_at": start.isoformat(),
                "ended_at": (start + timedelta(minutes=minutes)).isoformat(),
                "timezone": TZ,
                "has_workout_summary": True,
                "distance_m": {"running": 6000, "cycling": 20000, "walking": 4500}.get(kind),
            }
        )
    c.post("/track/device-activities/batch", headers=h, json={"items": items}).raise_for_status()


def _join(c: httpx.Client, h: dict, cid: str) -> None:
    c.post(f"/arena/challenges/{cid}/invitation/accept", headers=h)  # the creator is already JOINED
    c.put(
        f"/arena/challenges/{cid}/me",
        headers=h,
        json={"metric": "ACTIVE_MINUTES", "planned_active_days": 4, "starter_level": "SOMETIMES_ACTIVE", "ptz": TZ},
    ).raise_for_status()
    c.post(
        f"/arena/challenges/{cid}/me/complete-setup",
        headers=h,
        json={"rules_ack_version": "rules-1.1.0", "sharing_consent_ack": True, "ptz": TZ},
    ).raise_for_status()


def _past_challenge(
    c: httpx.Client,
    demo: dict,
    crew_id: str,
    name: str,
    days_ago: int,
    template: str = "pgr.move_your_way",
    pledge: float | None = None,
) -> dict:
    """DEV-ONLY: a demo can't wait days for a start. While the challenge is still a DRAFT (INV-01 allows
    edits), its dates move into the past and it is scheduled with one invitation per member, as publish
    would do. The scheduler then runs the normal lifecycle (C-T4 ... C-T13) and the daily credit."""
    from sqlalchemy import create_engine, text

    from project_next_api.core.config import get_settings

    tomorrow = (datetime.now(UTC) + timedelta(days=1)).date()
    ch = c.post(
        f"/crews/{crew_id}/challenges",
        headers=demo,
        json={
            "template_id": template,
            "name": name,
            "start_date": tomorrow.isoformat(),
            "duration_days": 14,
            **({"pledge_per_week": pledge} if pledge else {}),
        },
    ).json()
    start = datetime.now(UTC).date() - timedelta(days=days_ago)
    eng = create_engine(get_settings().database_url)
    with eng.begin() as conn:
        conn.execute(
            text("update arena.challenges set start_date=:s, end_date=:e, state='SCHEDULED' where id=:i"),
            {"s": start, "e": start + timedelta(days=13), "i": ch["id"]},
        )
        conn.execute(
            text(
                "insert into social.invitations (id, kind, crew_id, challenge_id, inviter_id, invitee_id, expires_at)"
                " select gen_random_uuid(), 'CHALLENGE', crew_id, :ch,"
                " (select created_by from arena.challenges where id=:ch), user_id, now() + interval '20 days'"
                " from social.crew_members where crew_id=:c and left_at is null"
                " and user_id <> (select created_by from arena.challenges where id=:ch)"
            ),
            {"c": crew_id, "ch": ch["id"]},
        )
    eng.dispose()
    return ch


def seed_arena(c: httpx.Client, demo: dict) -> None:
    """A demo Crew: one ACTIVE Par Challenge (started 5 days ago), one FINAL one (30 days ago, results and
    XP through the normal scheduler) and one upcoming Crew Goal invitation."""
    members = []
    for subject, name, plan in MEMBERS:
        h = _member(c, subject, name)
        _history(c, h, subject, plan)
        members.append(h)
    crew = c.post("/crews", headers=demo, json={"name": CREW_NAME}).json()
    code = c.post(f"/crews/{crew['id']}/invitations", headers=demo, json={}).json()["code"]
    for h in members:
        c.post(f"/invitations/{code}/accept", headers=h).raise_for_status()

    ch = _past_challenge(c, demo, crew["id"], "Kasım finali", PAR_STARTED_DAYS_AGO)
    done = _past_challenge(c, demo, crew["id"], "Ekim turu", 30)
    crew_goal = _past_challenge(c, demo, crew["id"], "Birlikte dakikalar", 3, "crew.minutes_together", 150)
    for cid in (ch["id"], done["id"], crew_goal["id"]):
        for h in (demo, *members):
            _join(c, h, cid)
    # Ece and Mert opt in to show their Crew Goal contribution; the minor's toggles stay locked off (R-MIN-2)
    for h in members[:2]:
        c.put(f"/arena/challenges/{crew_goal['id']}/me/sharing", headers=h, json={"share_crew_contribution": True})
    print("Arena tick:", c.post("/internal/arena/tick", json={}).json())

    # An upcoming Par Challenge created by Ece: the demo user sees "Ece Kaya seni davet etti" under Invitations.
    up = c.post(
        f"/crews/{crew['id']}/challenges",
        headers=members[0],
        json={
            "template_id": "pgr.move_your_way",
            "name": "Aralık turu",
            "start_date": (datetime.now(UTC) + timedelta(days=3)).date().isoformat(),
            "duration_days": 14,
        },
    ).json()
    c.post(f"/arena/challenges/{up['id']}/publish", headers=members[0]).raise_for_status()
    board = c.get(f"/arena/challenges/{ch['id']}/board", headers=demo).json()
    for e in board["entries"]:
        print(f"  {e['rank_group']} {e['display_name']:<14} {e['completion']:.2f} {e['markers']}")


if __name__ == "__main__":
    main()
