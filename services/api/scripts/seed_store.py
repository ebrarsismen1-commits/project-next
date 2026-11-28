"""Store screenshot seed (Brand, STORE_LISTING_DRAFT): a store-safe account for the EN (US) and TR store images.

Never the review account or its crew. Plain demo names only (no real people):
  EN: crew "Morning Crew", Sam (the viewer) with Lena, Marco and Ana; challenge "Mixed-sport week"; imperial units.
  TR: crew "Sabah Ekibi", Deniz (the viewer) with Ece, Mert and Selin; challenge "Karma spor haftası"; metric.
Members count different things in one challenge (the cross-sport point): steps, active minutes, distance.
There is also a FINAL challenge for S-230 and today's Fuel entries for S-400.

LOCAL ONLY: it signs in through the DEV stub (local/test).
Usage: make seed-store [LOCALE=tr]   (API on 127.0.0.1:8000 with PN_DEV_AUTH_ENABLED=true). Runs once per
locale: if the viewer already has the Crew, it reports the board and changes nothing.
App: --dart-define=DEV_SUBJECT=store-sam (EN) or store-deniz-tr (TR).
"""

from datetime import UTC, datetime, timedelta

import httpx
from seed_demo import BASE, TZ, _history, _member, _past_challenge
from seed_review import _join, _steps

HISTORY_DAYS = 65  # covers the FINAL challenge's pre-start window too
ACTIVE_STARTED_DAYS_AGO = 3
FINAL_STARTED_DAYS_AGO = 30
_MINUTES = [("yoga", 45), ("traditional_strength_training", 40), ("cycling", 50)]
_DISTANCE = [("running", 35), ("walking", 60), ("running", 40)]
NAMES = {
    "en": {
        "viewer": ("store-sam", "Sam"),
        "crew": "Morning Crew",
        "challenge": "Mixed-sport week",
        "final": "October round",
        "units": "imperial",
        "meals": [  # everyday foods from the sample catalogue
            ("BREAKFAST", "oats", "oats-cup", 1),
            ("BREAKFAST", "plain-yogurt", "plain-yogurt-bowl", 1),
            ("LUNCH", "lentil-soup", "lentil-soup-bowl", 1),
            ("LUNCH", "whole-wheat-bread", "wwb-slice", 2),
            ("DINNER", "chicken-breast-grilled", "chicken-breast-portion", 1),
            ("SNACK", "banana", "banana-1", 1),
        ],
        "members": [  # subject, name, metric, history plan
            ("store-lena", "Lena", "STEPS", None),
            ("store-marco", "Marco", "ACTIVE_MINUTES", _MINUTES),
            ("store-ana", "Ana", "DISTANCE_WALK_RUN", _DISTANCE),
        ],
    },
    "tr": {
        "viewer": ("store-deniz-tr", "Deniz"),
        "crew": "Sabah Ekibi",
        "challenge": "Karma spor haftası",
        "final": "Ekim turu",
        "units": "metric",
        "meals": [
            ("BREAKFAST", "simit", "simit-1", 1),
            ("BREAKFAST", "white-cheese", "white-cheese-slice", 2),
            ("LUNCH", "lentil-soup", "lentil-soup-bowl", 1),
            ("LUNCH", "bulgur-pilaf", "bulgur-pilaf-plate", 1),
            ("DINNER", "chicken-breast-grilled", "chicken-breast-portion", 1),
            ("SNACK", "banana", "banana-1", 1),
        ],
        "members": [
            ("store-ece-tr", "Ece", "STEPS", None),
            ("store-mert-tr", "Mert", "ACTIVE_MINUTES", _MINUTES),
            ("store-selin-tr", "Selin", "DISTANCE_WALK_RUN", _DISTANCE),
        ],
    },
}
VIEWER_STEPS, MEMBER_STEPS = 8800, 9600
# Brand (store): the board must not show equal rounded % with different ranks. An extra block of the viewer's steps
# today puts the viewer clearly ahead of the second steps member (both start near 27 %).
VIEWER_EXTRA_TODAY = 2400


def _extra_today(c: httpx.Client, h: dict, subject: str, steps: int) -> None:
    # The device's local day (the shared step helper uses the UTC date, which is yesterday locally just after
    # midnight), so Home's "Steps today" is never empty in a capture.
    now = datetime.now().astimezone()
    today = now.date()
    start = datetime(today.year, today.month, today.day, 7, 0, tzinfo=now.tzinfo)
    item = {
        "source": "DEVICE:healthkit",
        "source_device_key": "healthkit:phone",
        "source_id": f"{subject}-{today}-extra",  # one per day: re-runs replace, never add
        "started_at": start.isoformat(),
        "ended_at": (start + timedelta(minutes=40)).isoformat(),
        "steps": steps,
    }
    c.post("/track/step-samples/batch", headers=h, json={"items": [item]}).raise_for_status()


def _fuel(c: httpx.Client, h: dict, meals: list) -> None:
    today = datetime.now(UTC).astimezone().date()
    for meal, food, serving, qty in meals:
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


def _workouts(c: httpx.Client, h: dict, subject: str) -> None:
    """A few recent device workouts so Track and Home show more than steps (older than the 48 h manual limit)."""
    today = datetime.now(UTC).date()
    items = []
    for back, kind, minutes, dist in ((2, "running", 32, 5200), (4, "yoga", 45, None), (6, "cycling", 50, 18000)):
        d = today - timedelta(days=back)
        start = datetime(d.year, d.month, d.day, 15, 30, tzinfo=UTC)
        items.append(
            {
                "source": "DEVICE:healthkit",
                "source_id": f"{subject}-w-{d}",
                "activity_type": kind,
                "started_at": start.isoformat(),
                "ended_at": (start + timedelta(minutes=minutes)).isoformat(),
                "timezone": TZ,
                "has_workout_summary": True,
                "distance_m": dist,
            }
        )
    c.post("/track/device-activities/batch", headers=h, json={"items": items}).raise_for_status()


def _board(c: httpx.Client, h: dict, cid: str, label: str) -> None:
    board = c.get(f"/arena/challenges/{cid}/board", headers=h).json()
    print(f"{label} ({cid})  state: {board.get('state', '?')}")
    for e in board.get("entries", []):
        print(f"  {e['rank_group']} {e['display_name']:<8} {e.get('metric', ''):<18} {e['completion']:.3f}")


def main(locale: str = "en") -> None:
    n = NAMES[locale]
    subject, name = n["viewer"]
    with httpx.Client(base_url=BASE, timeout=30) as c:
        viewer = _member(c, subject, name)
        c.patch("/me", headers=viewer, json={"units": n["units"]}).raise_for_status()
        existing = [x for x in c.get("/crews", headers=viewer).json() if x.get("name") == n["crew"]]
        _extra_today(c, viewer, subject, VIEWER_EXTRA_TODAY)
        if existing:
            crew = existing[0]
            listed = c.get(f"/crews/{crew['id']}/challenges", headers=viewer).json()
            listed = listed if isinstance(listed, list) else listed.get("items", [])
            by_name = {x.get("name"): x for x in listed}
            active, final = by_name.get(n["challenge"]), by_name.get(n["final"])
            print("Already seeded; nothing changed.")
        else:
            _steps(c, viewer, subject, VIEWER_STEPS, days=HISTORY_DAYS)
            _workouts(c, viewer, subject)
            members = []
            for m_subject, m_name, metric, plan in n["members"]:
                h = _member(c, m_subject, m_name)
                if metric == "STEPS":
                    _steps(c, h, m_subject, MEMBER_STEPS, days=HISTORY_DAYS)
                else:
                    _history(c, h, m_subject, plan, days=HISTORY_DAYS)
                members.append((h, metric))
            crew = c.post("/crews", headers=viewer, json={"name": n["crew"]}).json()
            code = c.post(f"/crews/{crew['id']}/invitations", headers=viewer, json={}).json()["code"]
            for h, _ in members:
                c.post(f"/invitations/{code}/accept", headers=h).raise_for_status()
            # Join right after scheduling: the scheduler activates a past-dated challenge on its next tick.
            final = _past_challenge(c, viewer, crew["id"], n["final"], FINAL_STARTED_DAYS_AGO)
            active = _past_challenge(c, viewer, crew["id"], n["challenge"], ACTIVE_STARTED_DAYS_AGO)
            for cid in (final["id"], active["id"]):
                _join(c, viewer, cid, "STEPS")
                for h, metric in members:
                    _join(c, h, cid, metric)
            print("Arena tick:", c.post("/internal/arena/tick", json={}).json())
            _fuel(c, viewer, n["meals"])
        c.post("/internal/arena/tick", json={}).raise_for_status()
        print(f"Viewer subject: {subject} ({name})  Crew: {n['crew']} ({crew['id']})  units: {n['units']}")
        if active:
            _board(c, viewer, active["id"], f"Active: {n['challenge']}")
        if final:
            _board(c, viewer, final["id"], f"Final: {n['final']}")


if __name__ == "__main__":
    import argparse

    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--locale", choices=sorted(NAMES), default="en", help="store language of the names and units")
    main(ap.parse_args().locale)
