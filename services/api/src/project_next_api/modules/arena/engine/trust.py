"""Trust layer: plausibility holds, late-sync marker, disputes (ANTI_CHEAT Parts 2, 4, 5, 7; R-DISP; R-MIN-5).

Trust level never changes a score (no device bonus); it only decides holds and
markers. Device records get the same plausibility rules as manual ones (ADV-09).
`origin_app` is never an input here (CD-035 Q3).
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date, datetime, timedelta
from decimal import Decimal

from .constants import EngineConstants
from .errors import EngineError

LATE_SYNC = "LATE_SYNC"
SELF_CONFIRMED = "SELF_CONFIRMED"
DISPUTED = "DISPUTED"


@dataclass(frozen=True)
class ActivityFacts:
    id: str
    family: str
    source: str  # MANUAL / DEVICE:<provider>
    started_at: datetime
    ended_at: datetime
    distance_km: float = 0.0
    first_seen_at: datetime | None = None


def hold_rules(a: ActivityFacts, c: EngineConstants) -> list[str]:
    """P-1…P-4 for one session. Empty list = no hold."""
    rules: list[str] = []
    seconds = Decimal(str((a.ended_at - a.started_at).total_seconds()))
    km = Decimal(str(a.distance_km))
    if seconds > c.hold("max_session_hours") * 3600:
        rules.append("P-4")
    if seconds <= 0 or km <= 0:
        return rules
    if (
        a.family == "WALK_RUN"
        and km > c.hold("walk_run_min_km")
        and seconds / km < c.hold("walk_run_min_pace_s_per_km")
    ):
        rules.append("P-1")
    if a.family == "CYCLE" and km > c.hold("cycle_min_km") and km / (seconds / 3600) > c.hold("cycle_max_kmh"):
        rules.append("P-2")
    if a.family == "SWIM" and km * 1000 > c.hold("swim_min_m") and seconds / (km * 10) < c.hold("swim_min_s_per_100m"):
        rules.append("P-3")
    return rules


def steps_hold(daily_steps: int, max_minute_window_steps: int | None, c: EngineConstants) -> bool:
    """P-5: > 60,000 a day, or > 250 steps/min sustained over a 30-min window (steps in the busiest window)."""
    if daily_steps > c.hold("max_daily_steps"):
        return True
    win = c.hold("steps_per_min_window_min")
    return max_minute_window_steps is not None and max_minute_window_steps > c.hold("max_steps_per_min") * win


def day_overlap_holds(day_sessions: list[ActivityFacts], c: EngineConstants) -> set[str]:
    """P-6: non-merged session time > 20 h in a day → hold that day's manual entries."""
    total = sum((s.ended_at - s.started_at).total_seconds() for s in day_sessions)
    if total > float(c.hold("max_daily_session_hours")) * 3600:
        return {s.id for s in day_sessions if s.source == "MANUAL"}
    return set()


def late_sync(a: ActivityFacts, c: EngineConstants) -> bool:
    """Part 5: device record first seen more than 72 h after it started (user + disputes only)."""
    return (
        a.source.startswith("DEVICE:")
        and a.first_seen_at is not None
        and a.first_seen_at - a.started_at > timedelta(hours=c.late_sync_hours)
    )


def attachment_required(confirmations: list[date], today: date) -> date | None:
    """Two confirmed holds within 30 days → attachments needed for 30 days from the second (Part 4)."""
    recent = sorted(d for d in confirmations if today - d < timedelta(days=30))
    return recent[-1] + timedelta(days=30) if len(recent) >= 2 else None


# ---------------------------------------------------------------- disputes


@dataclass(frozen=True)
class DisputeRequest:
    flagger_participant_id: str
    flagger_state: str
    owner_participant_id: str
    owner_is_minor: bool
    challenge_state: str
    now: datetime
    dispute_window_ends_at: datetime | None
    flags_by_flagger: int  # already opened in this challenge
    flags_received_by_owner: int


@dataclass(frozen=True)
class DisputeDecision:
    route: str  # OPEN / MODERATION
    notify_creator: bool
    hide_flagger_identity: bool


def open_dispute(r: DisputeRequest, c: EngineConstants) -> DisputeDecision:
    if r.flagger_participant_id == r.owner_participant_id:
        raise EngineError("cannot_flag_self")
    if r.flagger_state not in ("ACTIVE", "PAUSED", "FINISHED"):
        raise EngineError("invalid_state", r.flagger_state)
    if r.challenge_state not in ("ACTIVE", "GRACE", "PROVISIONAL"):
        raise EngineError("dispute_window_closed")
    if r.challenge_state == "PROVISIONAL" and (r.dispute_window_ends_at is None or r.now >= r.dispute_window_ends_at):
        raise EngineError("dispute_window_closed")
    if r.flags_by_flagger >= c.max_flags_per_flagger:
        raise EngineError("flag_limit_reached")  # ADV-20
    if r.owner_is_minor:
        route = "MODERATION" if r.flags_received_by_owner >= c.max_flags_received_minor else "OPEN"
        return DisputeDecision(route, notify_creator=False, hide_flagger_identity=True)  # R-MIN-5
    return DisputeDecision("OPEN", notify_creator=True, hide_flagger_identity=False)


def resolve_at_window_end(state: str) -> str:
    """DS-T5 / DS-T6 when the dispute window or the 7-day limit ends."""
    return {"OPEN": "RESOLVED_EXPIRED", "OWNER_RESPONDED": "RESOLVED_KEPT_BY_OWNER"}.get(state, state)
