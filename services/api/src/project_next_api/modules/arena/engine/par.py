"""Par snapshot at join (D-035, PAR_BASELINE_PROPOSAL §3, ANTI_CHEAT S-1/S-2).

Order of operations (deterministic):
  comeback      → par_raw = base (no floor, no D1, no band); starter level if not calibrated
  starter       → par_raw = starter table value for the chosen level (limit after 2 races / 28 days)
  history       → par_raw = max(base, floor); if D1 flags: max(base, 1.0 × long median) (RESTORED_D1)
                  then the change band vs. the previous par
  all           → round half-up to unit precision, then clamp to hard bounds (minor upper × 0.75)

Weekly totals are rolling 7-day blocks ending the day before join, in the PTZ.
Days that are excluded (paused / declared comeback days) are removed and the
block is pro-rated to 7 days; a block with no available day is dropped.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import date, timedelta
from decimal import Decimal
from statistics import median

from .constants import COUNT_METRICS, EngineConstants, round_half_up
from .errors import EngineError

STARTER_LEVELS = ("GETTING_STARTED", "SOMETIMES_ACTIVE", "REGULARLY_ACTIVE")


@dataclass(frozen=True)
class History:
    """Daily totals in the chosen unit, keyed by PTZ local date (track.daily_history)."""

    daily: dict[date, float]
    first_data_date: date | None
    excluded: frozenset[date] = frozenset()


@dataclass(frozen=True)
class ParRequest:
    metric: str
    join_date: date  # PTZ date the par is computed on (setup completion)
    history: History
    is_minor: bool
    previous_par: Decimal | None = None
    comeback: bool = False
    last_comeback_on: date | None = None
    starter_level: str | None = None
    starter_races_used: int = 0
    starter_first_used_on: date | None = None


@dataclass(frozen=True)
class ParResult:
    par: Decimal
    par_kind: str  # HISTORY / STARTER / COMEBACK / RESTORED_D1
    starter_level: str | None
    d1_flagged: bool
    comeback_prompt: bool  # show "Is this a comeback?" (S-1)
    band_applied: bool
    bound_clamped: bool
    trace: dict[str, str] = field(default_factory=dict)  # owner-only par_inputs


def weekly_blocks(h: History, join_date: date, n: int) -> list[Decimal]:
    """Up to `n` rolling 7-day blocks ending the day before `join_date`, oldest first.

    Blocks before the first data date are not history and are dropped; missing
    days after it count as 0.
    """
    out: list[Decimal] = []
    for k in range(n):
        end = join_date - timedelta(days=1 + 7 * k)
        days = [end - timedelta(days=i) for i in range(7)]
        if h.first_data_date is None or days[-1] < h.first_data_date:
            break
        avail = [d for d in days if d not in h.excluded and d >= h.first_data_date]
        if not avail:
            continue
        total = sum((Decimal(str(h.daily.get(d, 0))) for d in avail), Decimal(0))
        out.append(total * 7 / len(avail))
    return list(reversed(out))


def _median(xs: list[Decimal]) -> Decimal:
    return Decimal(str(median(xs))) if xs else Decimal(0)


def is_calibrated(h: History, join_date: date, c: EngineConstants) -> bool:
    if h.first_data_date is None:
        return False
    span = (join_date - h.first_data_date).days
    window = [join_date - timedelta(days=i) for i in range(1, c.calibration_days + 1)]
    active = sum(1 for d in window if h.daily.get(d, 0) > 0)
    return span >= c.calibration_days and active >= c.calibration_min_active_days


def comeback_available(last_comeback_on: date | None, today: date, c: EngineConstants) -> bool:
    return last_comeback_on is None or (today - last_comeback_on).days >= c.comeback_cooldown_days


def allowed_starter_levels(races_used: int, first_used_on: date | None, today: date, c: EngineConstants) -> tuple:
    exhausted = races_used >= c.starter_max_races or (
        first_used_on is not None and (today - first_used_on).days >= c.starter_max_days
    )
    return STARTER_LEVELS[1:] if exhausted else STARTER_LEVELS


def d1_flag(base_blocks: list[Decimal], long_blocks: list[Decimal], c: EngineConstants) -> bool:
    if len(long_blocks) < c.par_floor_min_weeks or not base_blocks:
        return False
    return _median(base_blocks) < c.dec("d1_ratio") * _median(long_blocks)


def _band(par_raw: Decimal, prev: Decimal, metric: str, c: EngineConstants) -> Decimal:
    hi = prev * c.dec("band_up")
    if metric in COUNT_METRICS:
        lo = prev - max(Decimal(1), (c.dec("band_down_count_share") * prev).to_integral_value(rounding="ROUND_FLOOR"))
    else:
        lo = prev * c.dec("band_down")
    return min(max(par_raw, lo), hi)


def _starter_value(metric: str, level: str, c: EngineConstants) -> Decimal:
    return Decimal(str(c.starter_par[metric][level]))


def compute_par(req: ParRequest, c: EngineConstants) -> ParResult:
    if req.metric == "QUALIFYING_DAYS" or req.metric not in c.par_bounds_week:
        raise EngineError("metric_not_allowed", req.metric)
    today = req.join_date
    trace: dict[str, str] = {}
    calibrated = is_calibrated(req.history, today, c)
    base_blocks = weekly_blocks(req.history, today, c.par_base_weeks) if calibrated else []
    long_blocks = weekly_blocks(req.history, today, c.par_long_weeks) if calibrated else []
    base = _median(base_blocks)
    flagged = calibrated and d1_flag(base_blocks, long_blocks, c)
    band_applied = False
    starter_level = None

    if req.comeback:
        if not comeback_available(req.last_comeback_on, today, c):
            raise EngineError("comeback_not_available")
        kind = "COMEBACK"
        if calibrated:
            par_raw = base
        else:
            starter_level = _check_starter(req, today, c)
            par_raw = _starter_value(req.metric, starter_level, c)
    elif not calibrated:
        kind = "STARTER"
        starter_level = _check_starter(req, today, c)
        par_raw = _starter_value(req.metric, starter_level, c)
    else:
        floor = (
            c.dec("par_floor_share") * _median(long_blocks) if len(long_blocks) >= c.par_floor_min_weeks else Decimal(0)
        )
        par_raw = max(base, floor)
        kind = "HISTORY"
        trace["floor"] = str(floor)
        if flagged:
            restored = max(base, c.dec("d1_restore_share") * _median(long_blocks))
            if restored > par_raw:
                par_raw = restored
            kind = "RESTORED_D1"
        if req.previous_par is not None:
            banded = _band(par_raw, req.previous_par, req.metric, c)
            band_applied = banded != par_raw
            par_raw = banded

    trace.update(base=str(base), base_weeks=str(len(base_blocks)), long_weeks=str(len(long_blocks)))
    par = round_half_up(par_raw, c.precision(req.metric))
    lo, hi = c.par_bounds(req.metric, minor=req.is_minor)
    clamped = min(max(par, lo), hi)
    return ParResult(
        par=clamped,
        par_kind=kind,
        starter_level=starter_level,
        d1_flagged=flagged,
        comeback_prompt=flagged and not req.comeback,
        band_applied=band_applied,
        bound_clamped=clamped != par,
        trace=trace,
    )


def _check_starter(req: ParRequest, today: date, c: EngineConstants) -> str:
    if req.starter_level is None:
        raise EngineError("setup_incomplete", "starter_level required")
    allowed = allowed_starter_levels(req.starter_races_used, req.starter_first_used_on, today, c)
    if req.starter_level not in allowed:
        raise EngineError("starter_level_not_allowed", req.starter_level)
    return req.starter_level
