"""Engine constants, read from the pinned `arena.scoring_versions.constants` row (R-16, R-VER-1).

`ARENA_SEED` is the arena part of the registry payload that the Phase 4 migration
writes. It is the only place these numbers appear in code; engine functions read
them from an `EngineConstants` object, never as literals. Values marked [C2]/[C3]
are placeholders (CHALLENGE_RULES §0), not medical limits.
"""

from __future__ import annotations

from dataclasses import dataclass
from decimal import Decimal
from typing import Any

METRICS = (
    "ACTIVE_MINUTES",
    "SESSIONS",
    "STEPS",
    "DISTANCE_WALK_RUN",
    "DISTANCE_CYCLE",
    "DISTANCE_SWIM",
    "QUALIFYING_DAYS",
)
COUNT_METRICS = frozenset({"SESSIONS"})

ARENA_SEED: dict[str, Any] = {
    "arena": {
        "daily_cap_m": 2.0,  # D-038
        "daily_cap_h": 0.75,  # D-042
        "completion_cap": 1.0,  # D-034
        "rank_decimals": 4,  # R-PGR-4
        # Absolute per-day ceilings [C2] (SCORING_SPEC §7)
        "ceilings": {
            "ACTIVE_MINUTES": 180,
            "SESSIONS": 4,
            "STEPS": 35000,
            "DISTANCE_WALK_RUN": 30,
            "DISTANCE_CYCLE": 120,
            "DISTANCE_SWIM": 6,
        },
        # Hard par bounds per WEEK [C2] (CHALLENGE_RULES §7.2: per-day averages × 7; sessions per week)
        "par_bounds_week": {
            "ACTIVE_MINUTES": [35, 630],
            "SESSIONS": [1, 6],
            "STEPS": [7000, 140000],
            "DISTANCE_WALK_RUN": [3.5, 105],
            "DISTANCE_CYCLE": [7, 350],
            "DISTANCE_SWIM": [0.7, 21],
        },
        "unit_precision": {
            "ACTIVE_MINUTES": 1,
            "SESSIONS": 1,
            "STEPS": 100,
            "DISTANCE_WALK_RUN": 0.1,
            "DISTANCE_CYCLE": 0.1,
            "DISTANCE_SWIM": 0.1,
        },
        "session_min_minutes": 10,  # §4.1 SESSIONS
        "planned_days_range": [2, 7],  # CD-027
        # Par derivation [C2] (PAR_BASELINE_PROPOSAL §1, §3)
        "par_base_weeks": 4,
        "par_long_weeks": 13,
        "par_floor_min_weeks": 8,
        "par_floor_share": 0.8,
        "calibration_days": 14,
        "calibration_min_active_days": 4,
        "band_down": 0.85,
        "band_up": 1.25,
        "band_down_count_share": 0.15,
        "d1_ratio": 0.7,  # CD-034 S-1 [C3]
        "d1_restore_share": 1.0,
        "comeback_cooldown_days": 90,  # S-2
        "starter_par": {
            "STEPS": {"GETTING_STARTED": 28000, "SOMETIMES_ACTIVE": 42000, "REGULARLY_ACTIVE": 56000},
            "SESSIONS": {"GETTING_STARTED": 1, "SOMETIMES_ACTIVE": 2, "REGULARLY_ACTIVE": 3},
            "ACTIVE_MINUTES": {"GETTING_STARTED": 60, "SOMETIMES_ACTIVE": 120, "REGULARLY_ACTIVE": 180},
            "DISTANCE_WALK_RUN": {"GETTING_STARTED": 5, "SOMETIMES_ACTIVE": 10, "REGULARLY_ACTIVE": 20},
            "DISTANCE_CYCLE": {"GETTING_STARTED": 15, "SOMETIMES_ACTIVE": 30, "REGULARLY_ACTIVE": 60},
            "DISTANCE_SWIM": {"GETTING_STARTED": 0.5, "SOMETIMES_ACTIVE": 1.5, "REGULARLY_ACTIVE": 3},
        },
        "starter_max_races": 2,  # PAR §3.1 [C3]
        "starter_max_days": 28,
        "minor_upper_factor": 0.75,  # R-MIN-3 [C2]
        # Consistency days-par (SCORING_SPEC §5, D-039)
        "consistency_threshold_share": 0.8,
        "consistency_floor_share": 0.8,  # CD-030, provisional
        "consistency_w_range": [1, 6],
        "consistency_w_max_minor": 5,
        "consistency_starter_w": 2,
        # Crew Goal (§9)
        "crew_member_cap_c": 1.5,
        "crew_member_cap_c_minor": 1.25,
        "crew_max_days_per_week": 6,
        "crew_pledge_max_minor_days": 5,
        # Time model and lifecycle [C3]
        "late_join_share": 0.25,
        "pause_share": 0.3,
        "grace_hours": 48,
        "dispute_window_hours": 72,
        "provisional_max_days": 7,
        "creator_cancel_hours": 24,
        "min_ready_participants": 2,
        "max_flags_per_flagger": 5,
        "max_flags_received_minor": 3,
        "late_sync_hours": 72,
        # Plausibility holds P-1..P-6 [C3] (ANTI_CHEAT Part 4)
        "holds": {
            "walk_run_min_pace_s_per_km": 170,
            "walk_run_min_km": 3,
            "cycle_max_kmh": 55,
            "cycle_min_km": 10,
            "swim_min_s_per_100m": 55,
            "swim_min_m": 400,
            "max_session_hours": 6,
            "max_daily_steps": 60000,
            "max_steps_per_min": 250,
            "steps_per_min_window_min": 30,
            "max_daily_session_hours": 20,
        },
    }
}


def _d(x: Any) -> Decimal:
    return Decimal(str(x))


@dataclass(frozen=True)
class EngineConstants:
    raw: dict[str, Any]

    @classmethod
    def from_registry(cls, constants: dict[str, Any]) -> EngineConstants:
        """Build from a `scoring_versions.constants` payload. Missing arena keys fail loudly."""
        arena = constants.get("arena")
        if not isinstance(arena, dict):
            raise KeyError("scoring_versions.constants has no 'arena' section")
        missing = set(ARENA_SEED["arena"]) - set(arena)
        if missing:
            raise KeyError(f"arena constants missing: {sorted(missing)}")
        return cls(arena)

    def __getattr__(self, name: str) -> Any:  # simple keys: m, h, …
        try:
            return self.raw[name]
        except KeyError as e:
            raise AttributeError(name) from e

    def dec(self, name: str) -> Decimal:
        return _d(self.raw[name])

    def ceiling(self, metric: str) -> Decimal:
        return _d(self.raw["ceilings"][metric])

    def precision(self, metric: str) -> Decimal:
        return _d(self.raw["unit_precision"][metric])

    def par_bounds(self, metric: str, *, minor: bool) -> tuple[Decimal, Decimal]:
        lo, hi = (_d(v) for v in self.raw["par_bounds_week"][metric])
        if minor:
            hi = hi * self.dec("minor_upper_factor")
        p = self.precision(metric)
        return round_up(lo, p), round_down(hi, p)

    def hold(self, name: str) -> Decimal:
        return _d(self.raw["holds"][name])


def round_half_up(x: Decimal, step: Decimal) -> Decimal:
    from decimal import ROUND_HALF_UP

    return (x / step).quantize(Decimal(1), rounding=ROUND_HALF_UP) * step


def round_down(x: Decimal, step: Decimal) -> Decimal:
    from decimal import ROUND_FLOOR

    return (x / step).quantize(Decimal(1), rounding=ROUND_FLOOR) * step


def round_up(x: Decimal, step: Decimal) -> Decimal:
    from decimal import ROUND_CEILING

    return (x / step).quantize(Decimal(1), rounding=ROUND_CEILING) * step


def default_constants() -> EngineConstants:
    """The seed values. Tests and previews only; production reads the pinned registry row."""
    return EngineConstants.from_registry(ARENA_SEED)
