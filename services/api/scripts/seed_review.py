"""T-11: App Review seed: a reviewer account with a Crew, an invite code and an ACTIVE mixed-sport challenge.

Members count different things in one challenge (the product's cross-sport point):
  reviewer → STEPS, Ece → STEPS, Mert → ACTIVE_MINUTES, Selin → DISTANCE_WALK_RUN.
Each has 35 days of matching history, so a personal par exists for their metric.

LOCAL ONLY: it signs in through the DEV stub (local/test). A production reviewer signs in with Sign in with
Apple (ADR-0006 §7); the review notes (T-8) say how the demo Crew is attached then.

Usage: make seed-review [LOCALE=tr]   (API running on 127.0.0.1:8000 with PN_DEV_AUTH_ENABLED=true). Runs
once per locale: if the reviewer already has the Crew, it reports it and changes nothing.
"""

from datetime import UTC, datetime, timedelta

import httpx
from seed_demo import BASE, TZ, _history, _member, _past_challenge

STARTED_DAYS_AGO = 3
# User-entered names per store locale (`--locale`): the app shows them as typed, so the TR store image needs a
# Turkish challenge name. TR accounts use their own subjects, so both seeds can live side by side.
NAMES = {
    "en": {"reviewer": "App Review", "crew": "Review Crew", "challenge": "Mixed-sport week"},
    "tr": {"reviewer": "Ada Yılmaz", "crew": "İnceleme Ekibi", "challenge": "Karma spor haftası"},
}
MEMBERS = [  # subject, name, metric, history plan
    ("review-ece", "Ece", "STEPS", None),
    ("review-mert", "Mert", "ACTIVE_MINUTES", [("yoga", 45), ("traditional_strength_training", 40), ("cycling", 50)]),
    ("review-selin", "Selin", "DISTANCE_WALK_RUN", [("running", 35), ("walking", 60), ("running", 40)]),
]


def _subject(base: str, locale: str) -> str:
    return base if locale == "en" else f"{base}-{locale}"


def _steps(c: httpx.Client, h: dict, subject: str, base: int, days: int = 35) -> None:
    """HealthKit-style step samples: 8 samples a day, one rest day a week, today partway through."""
    today = datetime.now(UTC).date()
    items = []
    for back in range(days, -1, -1):
        d = today - timedelta(days=back)
        if back and (back + len(subject)) % 7 == 0:
            continue
        total = 4200 if back == 0 else base + (back * 211) % 2400 - 1200
        for i in range(8):
            start = datetime(d.year, d.month, d.day, 6, 0, tzinfo=UTC) + timedelta(hours=i)
            items.append(
                {
                    "source": "DEVICE:healthkit",
                    "source_device_key": "healthkit:phone",
                    "source_id": f"{subject}-{d}-{i}",
                    "started_at": start.isoformat(),
                    "ended_at": (start + timedelta(minutes=25)).isoformat(),
                    "steps": round(total / 8),
                }
            )
    c.post("/track/step-samples/batch", headers=h, json={"items": items}).raise_for_status()


def _join(c: httpx.Client, h: dict, cid: str, metric: str) -> None:
    c.post(f"/arena/challenges/{cid}/invitation/accept", headers=h)  # the creator is already JOINED
    setup = {"metric": metric, "planned_active_days": 4, "starter_level": "SOMETIMES_ACTIVE", "ptz": TZ}
    if metric == "STEPS":
        setup["declared_step_source"] = "healthkit:phone"  # the device key of the seeded step samples
    c.put(f"/arena/challenges/{cid}/me", headers=h, json=setup).raise_for_status()
    done = c.post(
        f"/arena/challenges/{cid}/me/complete-setup",
        headers=h,
        json={"rules_ack_version": "rules-1.1.0", "sharing_consent_ack": True, "ptz": TZ},
    )
    if done.status_code not in (200, 201, 409):  # 409: already set up (a resumed run)
        done.raise_for_status()


def main(locale: str = "en") -> None:
    n = NAMES[locale]
    reviewer_subject = _subject("review-app", locale)
    with httpx.Client(base_url=BASE, timeout=20) as c:
        reviewer = _member(c, reviewer_subject, n["reviewer"])
        existing = [x for x in c.get("/crews", headers=reviewer).json() if x.get("name") == n["crew"]]
        if existing:  # already seeded: report it, change nothing (an ACTIVE challenge can't be set up again)
            crew = existing[0]
            listed = c.get(f"/crews/{crew['id']}/challenges", headers=reviewer).json()
            listed = listed if isinstance(listed, list) else listed.get("items", [])
            ch = next(x for x in listed if x.get("name") == n["challenge"])
            print("Already seeded; nothing changed.")
        else:
            _steps(c, reviewer, reviewer_subject, 8800)
            members = []
            for base, name, metric, plan in MEMBERS:
                subject = _subject(base, locale)
                h = _member(c, subject, name)
                if metric == "STEPS":
                    _steps(c, h, subject, 9600)
                else:
                    _history(c, h, subject, plan)
                members.append((h, metric))
            crew = c.post("/crews", headers=reviewer, json={"name": n["crew"]}).json()
            code = c.post(f"/crews/{crew['id']}/invitations", headers=reviewer, json={}).json()["code"]
            for h, _ in members:
                c.post(f"/invitations/{code}/accept", headers=h).raise_for_status()
            # Join right after scheduling: the API's scheduler activates a past-dated challenge on its next tick,
            # after which nobody can join.
            ch = _past_challenge(c, reviewer, crew["id"], n["challenge"], STARTED_DAYS_AGO)
            _join(c, reviewer, ch["id"], "STEPS")
            for h, metric in members:
                _join(c, h, ch["id"], metric)
            print("Arena tick:", c.post("/internal/arena/tick", json={}).json())
        # An unused invite for the reviewer to show.
        review_code = c.post(f"/crews/{crew['id']}/invitations", headers=reviewer, json={}).json()["code"]

        board = c.get(f"/arena/challenges/{ch['id']}/board", headers=reviewer).json()
        print(f"Reviewer subject: {reviewer_subject}  Crew: {n['crew']} ({crew['id']})  Invite code: {review_code}")
        print(f"Challenge: {n['challenge']} ({ch['id']})  state: {board.get('state', '?')}")
        for e in board["entries"]:
            print(f"  {e['rank_group']} {e['display_name']:<12} {e.get('metric', ''):<18} {e['completion']:.2f}")


if __name__ == "__main__":
    import argparse

    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--locale", choices=sorted(NAMES), default="en", help="language of the user-entered names")
    main(ap.parse_args().locale)
