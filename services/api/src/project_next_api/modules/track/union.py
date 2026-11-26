"""Same-source step time-union (DATABASE_SCHEMA §4.2, DATA_MODEL §3.2, CD-038, CD-039).

Pure functions: no I/O. The same code serves the personal daily cache (profile
timezone) and challenge scoring in the participant's locked timezone (R-03).
"""

from __future__ import annotations

import math
from dataclasses import dataclass
from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo

OVERLAP_THRESHOLD = 0.10  # [C3] placeholder owned by Challenge


@dataclass(frozen=True)
class Sample:
    source_id: str
    start: datetime
    end: datetime
    steps: float


@dataclass(frozen=True)
class UnionResult:
    steps: int  # stored value: floor(union_unrounded)
    raw: float
    union_unrounded: float
    overlap_share: float
    overlap_corrected: bool


def latest_by_source_id(samples: list[Sample]) -> list[Sample]:
    """Keep the last upload per source_id (upsert semantics, TU-9)."""
    by_id: dict[str, Sample] = {}
    for s in samples:
        by_id[s.source_id] = s
    return list(by_id.values())


def _day_bounds(local_date: date, tz: ZoneInfo) -> tuple[datetime, datetime]:
    start = datetime.combine(local_date, time.min, tzinfo=tz)
    end = datetime.combine(local_date + timedelta(days=1), time.min, tzinfo=tz)
    return start, end


def step_union(samples: list[Sample], tz: ZoneInfo, local_date: date) -> UnionResult:
    day_start, day_end = _day_bounds(local_date, tz)
    # Deterministic order (PROP-06): the result depends only on the sample set.
    ordered = sorted(samples, key=lambda s: (s.start, s.source_id))

    points: dict[str, float] = {}
    clipped: list[tuple[float, float, float]] = []  # (start_ts, end_ts, rate)
    raw = 0.0
    for s in ordered:
        dur = (s.end - s.start).total_seconds()
        if dur <= 0:
            if day_start <= s.start < day_end:
                points[s.source_id] = s.steps  # de-duplicated only by source_id
            continue
        cs, ce = max(s.start, day_start), min(s.end, day_end)
        if ce <= cs:
            continue
        rate = s.steps / dur
        clipped.append((cs.timestamp(), ce.timestamp(), rate))
        raw += rate * (ce - cs).total_seconds()  # pro rata share for this day

    point_total = float(sum(points.values()))
    raw += point_total

    bounds = sorted({b for c in clipped for b in (c[0], c[1])})
    union = 0.0
    for a, b in zip(bounds, bounds[1:], strict=False):
        rates = [r for (cs, ce, r) in clipped if cs <= a and ce >= b]
        if rates:
            union += max(rates) * (b - a)
    union += point_total

    raw = _clean(raw)
    union = _clean(union)
    share = 0.0 if raw == 0 else _clean((raw - union) / raw)
    return UnionResult(
        steps=math.floor(union + 1e-9),
        raw=raw,
        union_unrounded=union,
        overlap_share=share,
        overlap_corrected=share > OVERLAP_THRESHOLD,
    )


def steps_by_day(samples: list[Sample], tz: ZoneInfo, dates: list[date]) -> dict[date, UnionResult]:
    return {d: step_union(samples, tz, d) for d in dates}


def _clean(x: float) -> float:
    """Remove float noise so exact fixtures compare equal (e.g. 599.9999999 → 600)."""
    r = round(x, 9)
    return float(int(r)) if r == int(r) else r
