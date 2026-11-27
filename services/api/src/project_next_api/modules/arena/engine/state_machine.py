"""Challenge and participant state machines (STATE_MACHINE.md, approved D-033).

Pure: callers pass the current rows and `now`; functions return the transitions
to persist, or raise EngineError with no side effects (INV-3). Each transition
has a deterministic `transition_key`; E stores it under
UNIQUE (challenge_id, transition_key), so a repeated or concurrent scheduler
tick is a no-op (INV-2, AC-SM-03, CON-03).

Invitation states live in `social.invitations` (R-10); arena participants start
at JOINED.
"""

from __future__ import annotations

from dataclasses import dataclass, replace
from datetime import date, datetime, time, timedelta
from math import ceil, floor
from zoneinfo import ZoneInfo

from .constants import EngineConstants
from .errors import EngineError

PRE_RESULT = ("DRAFT", "SCHEDULED", "ACTIVE", "GRACE")
IN_WINDOW = ("ACTIVE", "PAUSED")
TERMINAL_P = ("EXPIRED", "REVOKED", "LEFT", "REMOVED", "WITHDRAWN_HEALTH", "FINISHED")


@dataclass(frozen=True)
class Challenge:
    id: str
    state: str
    mode: str
    start_date: date
    duration_days: int
    reference_tz: str
    late_join_allowed: bool
    active_started_at: datetime | None = None
    grace_ends_at: datetime | None = None
    provisional_at: datetime | None = None
    dispute_window_ends_at: datetime | None = None
    open_disputes: int = 0
    provisional_revision: int = 0
    result_version: int = 0

    @property
    def end_date(self) -> date:
        return self.start_date + timedelta(days=self.duration_days - 1)  # R-TIME-1


@dataclass(frozen=True)
class Participant:
    id: str
    state: str
    ptz: str
    window_start_date: date | None = None
    state_reason: str | None = None
    pauses: frozenset[date] = frozenset()


@dataclass(frozen=True)
class Transition:
    machine: str  # CHALLENGE / PARTICIPANT
    code: str  # C-T4, P-T8, …
    subject_id: str
    from_state: str
    to_state: str
    transition_key: str
    occurred_at: datetime | None = None
    reason: str | None = None


def local_midnight(d: date, tz: str) -> datetime:
    return datetime.combine(d, time(0), tzinfo=ZoneInfo(tz))


def window_start(p: Participant, ch: Challenge) -> datetime:
    return local_midnight(p.window_start_date or ch.start_date, p.ptz)


def window_end(p: Participant, ch: Challenge) -> datetime:
    return local_midnight(ch.end_date + timedelta(days=1), p.ptz)  # R-TIME-2


def window_days(p: Participant, ch: Challenge) -> int:
    return (ch.end_date - (p.window_start_date or ch.start_date)).days + 1


def late_join_cutoff(ch: Challenge, c: EngineConstants) -> datetime:
    """End of challenge day ⌈0.25·D⌉ in RTZ (R-LATE-1): D=7 → day 2, 14 → 4, 28 → 7."""
    k = ceil(c.late_join_share * ch.duration_days)
    return local_midnight(ch.start_date + timedelta(days=k), ch.reference_tz)


def challenge_start_instant(ch: Challenge, parts: list[Participant]) -> datetime:
    zones = [p.ptz for p in parts if p.state in ("JOINED", "READY")] or [ch.reference_tz]
    return min(local_midnight(ch.start_date, z) for z in zones)  # AC-SM-02: earliest window start


def is_joinable(ch: Challenge, now: datetime, c: EngineConstants) -> bool:
    if ch.state == "SCHEDULED":
        return True
    return ch.state == "ACTIVE" and ch.late_join_allowed and now < late_join_cutoff(ch, c)


def _t(machine, code, sid, frm, to, key, at=None, reason=None) -> Transition:
    return Transition(machine, code, sid, frm, to, key, at, reason)


# ---------------------------------------------------------------- scheduler


def scheduler_tick(ch: Challenge, parts: list[Participant], now: datetime, c: EngineConstants) -> list[Transition]:
    """Time-driven transitions due at `now`, participants first (STATE_MACHINE §1.2 ordering).

    At most one challenge transition per tick, so GRACE is never skipped (C-T7 before C-T11).
    """
    out: list[Transition] = []
    if ch.state == "SCHEDULED":
        start = challenge_start_instant(ch, parts)
        if now < start:
            return []
        ready = [p for p in parts if p.state == "READY"]
        if len(ready) < c.min_ready_participants:
            out.append(
                _t("CHALLENGE", "C-T5", ch.id, "SCHEDULED", "CANCELLED", "C-T5", start, "INSUFFICIENT_PARTICIPANTS")
            )
            out += _cancel_participants(ch, parts, "C-T5")
            return out
        for p in sorted(ready, key=lambda p: p.id):
            if now >= window_start(p, ch):
                out.append(_t("PARTICIPANT", "P-T8", p.id, "READY", "ACTIVE", f"P-T8:{p.id}", window_start(p, ch)))
        if not ch.late_join_allowed:
            out += _expire_joined(parts, start)
        out.append(_t("CHALLENGE", "C-T4", ch.id, "SCHEDULED", "ACTIVE", "C-T4", start))
        return out

    if ch.state == "ACTIVE":
        for p in sorted(parts, key=lambda p: p.id):
            if p.state == "READY" and now >= window_start(p, ch):
                out.append(_t("PARTICIPANT", "P-T8", p.id, "READY", "ACTIVE", f"P-T8:{p.id}", window_start(p, ch)))
        cutoff = late_join_cutoff(ch, c) if ch.late_join_allowed else ch.active_started_at
        if cutoff is not None and now >= cutoff:
            out += _expire_joined(parts, cutoff)
        ends = [window_end(p, ch) for p in parts if p.state in ("ACTIVE", "PAUSED", "READY")]
        latest = max(ends) if ends else max(window_end(p, ch) for p in parts) if parts else None
        if latest is not None and now >= latest:
            out.append(_t("CHALLENGE", "C-T7", ch.id, "ACTIVE", "GRACE", "C-T7", latest))
        return out

    if ch.state == "GRACE" and ch.grace_ends_at is not None and now >= ch.grace_ends_at:
        for p in sorted(parts, key=lambda p: p.id):
            if p.state in IN_WINDOW:  # X-3
                out.append(_t("PARTICIPANT", "P-T16", p.id, p.state, "FINISHED", f"P-T16:{p.id}", ch.grace_ends_at))
        out.append(_t("CHALLENGE", "C-T11", ch.id, "GRACE", "PROVISIONAL", "C-T11", ch.grace_ends_at))
        return out

    if ch.state == "PROVISIONAL" and ch.provisional_at is not None and ch.dispute_window_ends_at is not None:
        limit = ch.provisional_at + timedelta(days=c.provisional_max_days)
        if (now >= ch.dispute_window_ends_at and ch.open_disputes == 0) or now >= limit:
            at = ch.dispute_window_ends_at if ch.open_disputes == 0 else limit
            out.append(_t("CHALLENGE", "C-T13", ch.id, "PROVISIONAL", "FINAL", "C-T13", at))
    return out


def timers_after(t: Transition, ch: Challenge, c: EngineConstants) -> Challenge:
    """Apply a challenge transition's timer side effects (C-T4 / C-T7 / C-T11 / C-T13)."""
    if t.code == "C-T13":
        return replace(ch, state="FINAL", result_version=1)
    if t.code == "C-T12":
        return replace(ch, provisional_revision=ch.provisional_revision + 1)
    if t.code == "C-T14":
        return replace(ch, result_version=ch.result_version + 1)
    if t.code not in ("C-T4", "C-T7", "C-T11"):
        return replace(ch, state=t.to_state)
    at = t.occurred_at
    if at is None:
        raise ValueError(f"{t.code} needs occurred_at")
    if t.code == "C-T4":
        return replace(ch, state="ACTIVE", active_started_at=at)
    if t.code == "C-T7":
        return replace(ch, state="GRACE", grace_ends_at=at + timedelta(hours=c.grace_hours))
    return replace(
        ch, state="PROVISIONAL", provisional_at=at, dispute_window_ends_at=at + timedelta(hours=c.dispute_window_hours)
    )


def _expire_joined(parts: list[Participant], at: datetime) -> list[Transition]:
    return [
        _t("PARTICIPANT", "P-T9", p.id, "JOINED", "EXPIRED", f"P-T9:{p.id}", at)
        for p in sorted(parts, key=lambda p: p.id)
        if p.state == "JOINED"
    ]


def _cancel_participants(ch: Challenge, parts: list[Participant], code: str) -> list[Transition]:
    """X-2: everyone not terminal → LEFT(CHALLENGE_CANCELLED); this never blocks joining other challenges."""
    return [
        _t("PARTICIPANT", "X-2", p.id, p.state, "LEFT", f"X-2:{p.id}", None, "CHALLENGE_CANCELLED")
        for p in sorted(parts, key=lambda p: p.id)
        if p.state not in TERMINAL_P
    ]


# ---------------------------------------------------------------- commands


def cancel_by_creator(ch: Challenge, parts: list[Participant], now: datetime, c: EngineConstants) -> list[Transition]:
    if ch.state == "DRAFT":
        code = "C-T3"
    elif ch.state == "SCHEDULED":
        code = "C-T6"
    elif ch.state == "ACTIVE":
        if ch.active_started_at is None or now >= ch.active_started_at + timedelta(hours=c.creator_cancel_hours):
            raise EngineError("cancel_window_closed")  # R-CANC-2, AC-SM-04
        code = "C-T8"
    else:
        raise EngineError("invalid_state", ch.state)
    return [_t("CHALLENGE", code, ch.id, ch.state, "CANCELLED", code, now, "CREATOR_CANCELLED")] + _cancel_participants(
        ch, parts, code
    )


def platform_cancel(ch: Challenge, parts: list[Participant], now: datetime, reason: str) -> list[Transition]:
    if ch.state not in ("SCHEDULED", "ACTIVE", "GRACE", "PROVISIONAL"):
        raise EngineError("invalid_state", ch.state)
    code = "C-T6" if ch.state == "SCHEDULED" else "C-T10"
    return [_t("CHALLENGE", code, ch.id, ch.state, "CANCELLED", code, now, reason)] + _cancel_participants(
        ch, parts, code
    )


def dispute_removal(ch: Challenge, now: datetime) -> Transition:
    """C-T12 (R-DISP-5): owner removes a disputed item inside the window → recompute, revision + 1.

    Repeatable, so the key carries the new revision (DATA_MODEL R-06: "C-T12#<revision>").
    """
    if ch.state != "PROVISIONAL" or ch.dispute_window_ends_at is None or now >= ch.dispute_window_ends_at:
        raise EngineError("dispute_window_closed")
    rev = ch.provisional_revision + 1
    return _t("CHALLENGE", "C-T12", ch.id, "PROVISIONAL", "PROVISIONAL", f"C-T12#{rev}", now, "DISPUTE_REMOVAL")


def platform_correction(ch: Challenge, now: datetime, reason: str) -> Transition:
    """C-T14 (R-FIN-5): platform integrity correction of a FINAL result → result_version + 1."""
    if ch.state != "FINAL":
        raise EngineError("invalid_state", ch.state)
    if not reason:
        raise EngineError("validation_failed", "reason code required")
    ver = ch.result_version + 1
    return _t("CHALLENGE", "C-T14", ch.id, "FINAL", "FINAL", f"C-T14#{ver}", now, reason)


def accept(ch: Challenge, previous: Participant | None, now: datetime, c: EngineConstants) -> None:
    """Guard for P-T2. Eligibility (age, consent, crew) and capacity are checked by E (§5.2)."""
    if previous is not None and previous.state in ("LEFT", "REMOVED", "WITHDRAWN_HEALTH"):
        if previous.state_reason != "CHALLENGE_CANCELLED":
            raise EngineError("rejoin_not_allowed")  # R-LEAVE-3, AC-SM-05
    if not is_joinable(ch, now, c):
        raise EngineError("not_joinable")


def complete_setup(p: Participant, ch: Challenge, setup_local_date: date) -> Participant:
    """P-T6. On time while SCHEDULED; otherwise the window starts the next day (R-LATE-2, CD-007)."""
    if p.state != "JOINED":
        raise EngineError("invalid_state", p.state)
    if ch.state == "SCHEDULED":
        start = ch.start_date
    elif ch.state == "ACTIVE":
        start = max(ch.start_date, setup_local_date + timedelta(days=1))
    else:
        raise EngineError("invalid_state", ch.state)
    if start > ch.end_date:
        raise EngineError("not_joinable")
    return replace(p, state="READY", window_start_date=start)


def edit_setup(p: Participant) -> Participant:
    if p.state in IN_WINDOW or p.state in TERMINAL_P:
        raise EngineError("target_locked" if p.state in IN_WINDOW else "invalid_state")  # AC-SM-07
    return replace(p, state="JOINED")  # P-T7 (no-op for JOINED)


def leave(p: Participant, ch: Challenge, *, health: bool) -> Transition:
    if ch.state not in PRE_RESULT:
        raise EngineError("challenge_closed")  # X-4
    if health:
        if p.state not in IN_WINDOW:
            raise EngineError("invalid_state", p.state)
        return _t("PARTICIPANT", "P-T13", p.id, p.state, "WITHDRAWN_HEALTH", f"P-T13:{p.id}", reason="STEP_BACK")
    if p.state not in ("JOINED", "READY", *IN_WINDOW):
        raise EngineError("invalid_state", p.state)
    return _t("PARTICIPANT", "P-T12", p.id, p.state, "LEFT", f"P-T12:{p.id}", reason="USER_LEFT")


def cancels_for_no_participants(
    ch: Challenge, parts_after: list[Participant], total_counted: float
) -> Transition | None:
    """C-T9 / R-CANC-4: nobody left in a window and nothing counted → cancel; otherwise run to the end."""
    if ch.state == "ACTIVE" and not any(p.state in (*IN_WINDOW, "READY") for p in parts_after) and total_counted <= 0:
        return _t("CHALLENGE", "C-T9", ch.id, "ACTIVE", "CANCELLED", "C-T9", reason="NO_PARTICIPANTS")
    return None


def remove_by_creator(p: Participant, ch: Challenge) -> Transition:
    if ch.state != "SCHEDULED" or p.state not in ("JOINED", "READY"):
        raise EngineError("invalid_state")  # R-REM-2, ADV-21
    return _t("PARTICIPANT", "P-T14", p.id, p.state, "REMOVED", f"P-T14:{p.id}", reason="CREATOR_REMOVED")


def derived_state(p: Participant, today: date) -> str:
    """P-T10: PAUSED is a projection of today ∈ pauses."""
    if p.state in IN_WINDOW:
        return "PAUSED" if today in p.pauses else "ACTIVE"
    return p.state


def pause_limit(window_days_i: int, c: EngineConstants) -> int:
    return floor(c.pause_share * window_days_i)  # R-PAUSE-2: 14 → 4, 28 → 8


def add_pauses(
    p: Participant, ch: Challenge, dates: set[date], today: date, counted_today: bool, c: EngineConstants
) -> frozenset[date]:
    """P-T11 guards (R-PAUSE-1/2). Returns the new pause set."""
    if p.state not in IN_WINDOW:
        raise EngineError("invalid_state", p.state)
    if any(d < today for d in dates):
        raise EngineError("retroactive_pause_not_allowed")  # ADV-15, AC-SM-08
    if today in dates and counted_today:
        raise EngineError("pause_after_activity")  # ADV-16, AC-SM-09
    start = p.window_start_date or ch.start_date
    if any(d < start or d > ch.end_date for d in dates):
        raise EngineError("pause_outside_window")
    new = frozenset(p.pauses | dates)
    if len(new) > pause_limit(window_days(p, ch), c):
        raise EngineError("pause_limit_exceeded")
    return new


def cancel_pause(p: Participant, d: date, today: date) -> frozenset[date]:
    if d <= today:
        raise EngineError("retroactive_pause_not_allowed")  # only future pauses can be cancelled
    return frozenset(p.pauses - {d})
