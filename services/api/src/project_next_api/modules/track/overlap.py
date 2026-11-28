"""Activity overlap grouping and counting (ANTI_CHEAT O-1…O-6, DATA_MODEL §3.1).

Pure functions. Storage keeps every raw row; this module only decides which
row is canonical, which are merged, held or flagged.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime

RULE_VERSION = "families-1"
HOLD_SAME_WORKOUT = "SAME_WORKOUT_QUESTION"
OVERLAP_DIFFERENT_TYPE = "OVERLAP_DIFFERENT_TYPE"
MERGE_THRESHOLD = 0.5  # O-1, [C3]
SESSION_MIN_MINUTES = 10  # SESSIONS rule

_FAMILY_MAP: dict[str, str] = {
    **dict.fromkeys(
        ["walking", "running", "hiking", "treadmill", "running_treadmill", "walking_treadmill"], "WALK_RUN"
    ),
    **dict.fromkeys(["cycling", "biking", "indoor_cycling", "biking_stationary"], "CYCLE"),
    **dict.fromkeys(["swimming", "swimming_pool", "swimming_open_water"], "SWIM"),
    **dict.fromkeys(
        [
            "traditional_strength_training",
            "functional_strength_training",
            "strength_training",
            "pilates",
            "yoga",
            "core_training",
            "flexibility",
            "mind_and_body",
            "barre",
            "dance",
            "hiit",
        ],
        "STRENGTH_MOBILITY",
    ),
}


def family_of(activity_type: str) -> str:
    return _FAMILY_MAP.get(activity_type.lower(), "OTHER")


@dataclass(frozen=True)
class Rec:
    id: str
    family: str
    start: datetime
    end: datetime
    device: bool
    has_summary: bool
    first_seen_at: datetime
    distance_m: float | None = None
    app_gps: bool = False  # D-076 in-app GPS recording (Challenge GPS_RECORDING O-3(a′))
    moving_s: float | None = None  # APP:gps counts moving time, not elapsed (GPS_RECORDING §4.1)

    @property
    def minutes(self) -> float:
        if self.moving_s is not None:
            return self.moving_s / 60
        return self.span_minutes

    @property
    def span_minutes(self) -> float:
        return (self.end - self.start).total_seconds() / 60


@dataclass
class Decision:
    merged_into: str | None = None
    hold: str | None = None
    flags: set[str] = field(default_factory=set)


def _overlap_min(a: Rec, b: Rec) -> float:
    s, e = max(a.start, b.start), min(a.end, b.end)
    return max(0.0, (e - s).total_seconds() / 60)


def _same_workout(a: Rec, b: Rec) -> bool:
    return a.family == b.family and _overlap_min(a, b) >= MERGE_THRESHOLD * min(a.span_minutes, b.span_minutes)


def canonical_key(r: Rec):
    # O-3: DEVICE over manual → (O-3(a′)) APP:gps over DEVICE:* → workout summary → earliest first_seen_at
    # → lowest id
    return (not r.device, not r.app_gps, not r.has_summary, r.first_seen_at, r.id)


def group(recs: list[Rec], answers: dict[str, bool] | None = None) -> dict[str, Decision]:
    """answers: manual record id → user's answer to "is this the same workout?" (O-5)."""
    answers = answers or {}
    out = {r.id: Decision() for r in recs}

    # O-5: a manual record overlapping a device record is held unless answered.
    excluded: set[str] = set()
    for m in (r for r in recs if not r.device):
        partners = [d for d in recs if d.device and _same_workout(m, d)]
        if not partners:
            continue
        if m.id not in answers:
            out[m.id].hold = HOLD_SAME_WORKOUT
            excluded.add(m.id)
        elif answers[m.id] is False:
            excluded.add(m.id)  # user said different workout: counts on its own

    # O-1/O-2 with star grouping (CD-042, D-060): take the best remaining record by O-3,
    # merge only the records that overlap it by O-1, repeat with the rest.
    remaining = sorted((r for r in recs if r.id not in excluded), key=canonical_key)
    while remaining:
        canon = remaining.pop(0)
        rest = []
        for r in remaining:
            if _same_workout(canon, r):
                out[r.id].merged_into = canon.id
            else:
                rest.append(r)
        remaining = rest

    # O-6: different-family overlaps are both kept and flagged.
    counted = [r for r in recs if out[r.id].merged_into is None and out[r.id].hold is None]
    for i, a in enumerate(counted):
        for b in counted[i + 1 :]:
            if a.family != b.family and _overlap_min(a, b) > 0:
                out[a.id].flags.add(OVERLAP_DIFFERENT_TYPE)
                out[b.id].flags.add(OVERLAP_DIFFERENT_TYPE)
    return out


def _counted(recs: list[Rec], d: dict[str, Decision]) -> list[Rec]:
    return [r for r in recs if d[r.id].merged_into is None and d[r.id].hold is None]


def active_minutes(recs: list[Rec], d: dict[str, Decision]) -> float:
    """ACTIVE_MINUTES: for different-family overlaps only the longer counts (tie → O-3 order)."""
    counted = sorted(_counted(recs, d), key=lambda r: (-r.minutes, canonical_key(r)))
    dropped: set[str] = set()
    for i, a in enumerate(counted):
        if a.id in dropped:
            continue
        for b in counted[i + 1 :]:
            if b.id not in dropped and a.family != b.family and _overlap_min(a, b) > 0:
                dropped.add(b.id)
    return sum(r.minutes for r in counted if r.id not in dropped)


def sessions(recs: list[Rec], d: dict[str, Decision]) -> int:
    """SESSIONS: each counted record needs ≥ 10 min of time not overlapped by other counted records."""
    counted = _counted(recs, d)
    n = 0
    for a in counted:
        overlap = sum(_overlap_min(a, b) for b in counted if b.id != a.id)
        if a.minutes - overlap >= SESSION_MIN_MINUTES:
            n += 1
    return n


def counted_distance_m(recs: list[Rec], d: dict[str, Decision]) -> float:
    """O-4: canonical values as is — never max or sum across a merge group."""
    return sum(r.distance_m or 0 for r in _counted(recs, d))
