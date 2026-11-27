"""Par Challenge target and daily counting cap (SCORING_SPEC §4, R-PGR-1, D-038, D-042, CD-033)."""

from __future__ import annotations

from decimal import ROUND_CEILING, Decimal

from .constants import COUNT_METRICS, EngineConstants, round_down
from .errors import EngineError


def _ceil(x: Decimal) -> Decimal:
    return x.to_integral_value(rounding=ROUND_CEILING)


def check_planned_days(a: int, c: EngineConstants) -> None:
    lo, hi = c.planned_days_range
    if not (lo <= a <= hi):
        raise EngineError("planned_days_out_of_range", str(a))  # ADV-17


def cap_day(metric: str, par: Decimal, a: int, c: EngineConstants) -> Decimal:
    """Most that one challenge day can count. Continuous units are exact; sessions are whole."""
    check_planned_days(a, c)
    m, h, ceil_u = c.dec("daily_cap_m"), c.dec("daily_cap_h"), c.ceiling(metric)
    if metric in COUNT_METRICS:
        if par <= 1:
            return min(Decimal(1), ceil_u)
        return min(max(Decimal(1), min(_ceil(m * par / a), _ceil(h * par), par - 1)), ceil_u)
    return min(m * par / a, h * par, ceil_u)


def display_cap(metric: str, cap: Decimal, c: EngineConstants) -> Decimal:
    """User-facing value, rounded down to display precision (R-PGR-1)."""
    return round_down(cap, c.precision(metric))


def target_total(par: Decimal, window_days: int, paused_days: int) -> Decimal:
    """T_i_eff = par · (D_i − |P_i|) / 7 (R-PAUSE-3)."""
    return par * (window_days - paused_days) / 7
