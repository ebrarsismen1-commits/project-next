"""D-076 in-app GPS recording: the server's own computation from raw points (Challenge GPS_RECORDING.md §2).

Pure functions, no I/O. The client's totals are display-only; this result is what counts. Every constant is a
[C3] placeholder until measured on a real iPhone (OQ-G4).

Point format (§2.1): {t (epoch ms), lat, lon, h_acc (m, < 0 = invalid), alt, speed, simulated, accessory};
simulated / accessory may be null (unknown, never a signal).
"""

from __future__ import annotations

import math
from dataclasses import dataclass, field
from datetime import UTC, datetime
from statistics import mean, pstdev

# [C3] constants (§2.2–§2.6, §3.2)
MAX_H_ACC_M = 25.0
JUMP_CEILING_MPS = {"walk": 4.0, "run": 8.0, "ride": 25.0}
AUTO_PAUSE_BELOW_MPS = {"walk": 0.5, "run": 0.5, "ride": 1.0}
AUTO_PAUSE_AFTER_S = 10
STATIONARY_WINDOW_S = 300  # §2.4: < 50 m displacement in any 5-minute window → paused
STATIONARY_RADIUS_M = 50
SHORT_GAP_MAX_S = 120
MIN_POINTS = 60
BAD_RECORDING_SHARE = 0.5
TOO_SHORT_MOVING_S = 60
TOO_SHORT_DISTANCE_M = 100
WEAK_WINDOW_S = 600  # weak signals need strictly more than 10 minutes of data
P1_MIN_PACE_S_PER_KM = 170  # 2:50 /km over > 3 km
P1_OVER_M = 3000
P2_MAX_KMH = 55
P2_OVER_M = 10000
TRIM_M = 200


def haversine_m(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    r = 6_371_008.8
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(min(1.0, math.sqrt(a)))


def sport_kind(activity_type: str) -> str:
    """RUN/WALK/RIDE (client) or the server activity type (running, walking, hiking, cycling …)."""
    t = activity_type.lower()
    if t in ("ride", "cycling", "biking"):
        return "ride"
    if t in ("walk", "hike", "walking", "hiking"):
        return "walk"
    return "run"


@dataclass
class Result:
    distance_m: float = 0.0
    moving_s: int = 0
    elapsed_s: int = 0
    started_at: datetime | None = None
    ended_at: datetime | None = None
    accepted: int = 0
    accepted_points: list[dict] = field(default_factory=list)
    hold: str | None = None
    weak_signals: set[str] = field(default_factory=set)
    jumps: int = 0
    too_short: bool = False

    @property
    def counted_distance_m(self) -> float:
        return 0.0 if self.too_short else self.distance_m

    @property
    def counted_moving_s(self) -> int:
        return 0 if self.too_short else self.moving_s


def _dt(ms: int) -> datetime:
    return datetime.fromtimestamp(ms / 1000, tz=UTC)


def _in_pause(t0: int, t1: int, pauses: list[list[int | None]]) -> bool:
    for a, b in pauses:
        if a is None:
            continue
        end = b if b is not None else 2**62
        if t0 >= a and t1 <= end:
            return True
    return False


def compute(points: list[dict], activity_type: str, pauses: list[list[int | None]]) -> Result:
    """§2.2–§2.6 and G-P1..G-P3 on the raw, untrimmed points."""
    kind = sport_kind(activity_type)
    res = Result()
    # G-P1: invalid accuracy and duplicate timestamps are dropped, then inaccurate points.
    valid = sorted(
        (p for p in points if (p.get("h_acc") if p.get("h_acc") is not None else -1) >= 0), key=lambda p: p["t"]
    )
    dedup: list[dict] = []
    for p in valid:
        if dedup and p["t"] == dedup[-1]["t"]:
            continue
        dedup.append(p)
    acc = [p for p in dedup if p["h_acc"] <= MAX_H_ACC_M]
    res.accepted = len(acc)
    res.accepted_points = acc
    if len(acc) < 2:
        res.too_short = True
        res.hold = "GPS_LOW_QUALITY"
        if acc:
            res.started_at = res.ended_at = _dt(acc[0]["t"])
        return res
    res.started_at, res.ended_at = _dt(acc[0]["t"]), _dt(acc[-1]["t"])
    elapsed = (acc[-1]["t"] - acc[0]["t"]) / 1000
    res.elapsed_s = round(elapsed)

    ceiling, slow_below = JUMP_CEILING_MPS[kind], AUTO_PAUSE_BELOW_MPS[kind]
    segs: list[tuple[float, float, str]] = []  # (seconds, metres, kind) per consecutive pair
    bad_s = 0.0
    for a, b in zip(acc, acc[1:], strict=False):
        dt = (b["t"] - a["t"]) / 1000
        d = haversine_m(a["lat"], a["lon"], b["lat"], b["lon"])
        v = d / dt if dt > 0 else math.inf
        if v > ceiling:
            segs.append((dt, 0.0, "jump"))
            res.jumps += 1
            bad_s += dt
        elif dt > SHORT_GAP_MAX_S:
            segs.append((dt, 0.0, "long_gap"))
            bad_s += dt
        elif _in_pause(a["t"], b["t"], pauses):
            segs.append((dt, 0.0, "paused"))
        else:
            segs.append((dt, d, "slow" if v < slow_below else "move"))

    # §2.4 auto-pause: a run of slow segments lasting ≥ 10 s counts as paused (no time, no distance).
    i = 0
    while i < len(segs):
        if segs[i][2] != "slow":
            i += 1
            continue
        j, run = i, 0.0
        while j < len(segs) and segs[j][2] == "slow":
            run += segs[j][0]
            j += 1
        if run >= AUTO_PAUSE_AFTER_S:
            for k in range(i, j):
                segs[k] = (segs[k][0], 0.0, "auto_paused")
        i = j

    # §2.4 stationary recording (GPS-15, Challenge GB-1): GPS drift on a phone lying still can look like 1–3 m/s,
    # which the speed rule counts as moving. Any 5-minute window whose points all stay within 50 m of its first
    # point counts as paused. Measured from the window start (not start-to-end), so laps of a small loop still
    # count as moving.
    for k in _stationary_segments(acc):
        if segs[k][2] in ("move", "slow"):
            segs[k] = (segs[k][0], 0.0, "auto_paused")

    counted = [s for s in segs if s[2] in ("move", "slow")]
    res.distance_m = sum(s[1] for s in counted)
    res.moving_s = round(sum(s[0] for s in counted))
    res.too_short = res.moving_s < TOO_SHORT_MOVING_S or res.distance_m < TOO_SHORT_DISTANCE_M

    # G-P3 strong signal: any accepted point the OS reports as simulated (null is never a signal).
    if any(p.get("simulated") is True for p in acc):
        res.hold = "GPS_SIMULATED"
        return res

    # G-P3 weak signals, each over more than 10 minutes of data.
    if elapsed > WEAK_WINDOW_S:
        if len({b["t"] - a["t"] for a, b in zip(acc, acc[1:], strict=False)}) == 1:
            res.weak_signals.add("S-TICK")
        if len({p["h_acc"] for p in acc}) == 1 and len({p.get("alt") for p in acc}) == 1:
            res.weak_signals.add("S-ACC")
        speeds = [s[1] / s[0] for s in segs if s[2] == "move" and s[0] > 0]
        if kind != "ride" and res.moving_s > WEAK_WINDOW_S and len(speeds) > 2 and mean(speeds) > 0:
            if pstdev(speeds) / mean(speeds) < 0.03:
                res.weak_signals.add("S-CONST")
    if _straight_km(acc):
        res.weak_signals.add("S-LINE")

    if len(res.weak_signals) >= 2:
        res.hold = "GPS_PATTERN"
    elif res.accepted < MIN_POINTS or (elapsed > 0 and bad_s / elapsed > BAD_RECORDING_SHARE):
        res.hold = "GPS_LOW_QUALITY"
    elif (
        kind != "ride" and res.distance_m > P1_OVER_M and res.moving_s / (res.distance_m / 1000) < P1_MIN_PACE_S_PER_KM
    ):
        res.hold = "P-1"
    elif (
        kind == "ride"
        and res.distance_m > P2_OVER_M
        and res.moving_s > 0
        and (res.distance_m / 1000) / (res.moving_s / 3600) > P2_MAX_KMH
    ):
        res.hold = "P-2"
    return res


def _stationary_segments(acc: list[dict]) -> set[int]:
    """Indexes of segments (acc[k] → acc[k+1]) inside a stationary window (§2.4)."""
    n = len(acc)
    if n < 2:
        return set()
    k_lon = math.cos(math.radians(acc[0]["lat"])) * 111_320
    xy = [((p["lon"] - acc[0]["lon"]) * k_lon, (p["lat"] - acc[0]["lat"]) * 110_540) for p in acc]
    window_ms = STATIONARY_WINDOW_S * 1000
    r2 = STATIONARY_RADIUS_M**2
    out: set[int] = set()
    j = 0
    i = 0
    while i < n:
        j = max(j, i)
        while j + 1 < n and acc[j + 1]["t"] - acc[i]["t"] <= window_ms:
            j += 1
        if acc[j]["t"] - acc[i]["t"] < window_ms - 5000:  # not a full 5-minute window
            break
        x0, y0 = xy[i]
        if all((xy[m][0] - x0) ** 2 + (xy[m][1] - y0) ** 2 < r2 for m in range(i + 1, j + 1)):
            out.update(range(i, j))
            i += max(1, (j - i) // 10)  # overlapping windows; stride keeps 6 h at 1 Hz fast
        else:
            i += 1
    return out


def _straight_km(acc: list[dict]) -> bool:
    """S-LINE: some ≥ 1 km stretch where every point lies within 2 m of the line between its ends."""
    n, i = len(acc), 0
    while i < n - 2:
        j, dist = i + 1, 0.0
        while j < n and dist < 1000:
            dist += haversine_m(acc[j - 1]["lat"], acc[j - 1]["lon"], acc[j]["lat"], acc[j]["lon"])
            j += 1
        if dist < 1000:
            return False
        a, b = acc[i], acc[j - 1]
        if all(_off_line_m(a, b, p) <= 2 for p in acc[i:j]):
            return True
        i += max(1, (j - i) // 2)
    return False


def _off_line_m(a: dict, b: dict, p: dict) -> float:
    kx = math.cos(math.radians(a["lat"])) * 111_320
    ky = 110_540
    bx, by = (b["lon"] - a["lon"]) * kx, (b["lat"] - a["lat"]) * ky
    px, py = (p["lon"] - a["lon"]) * kx, (p["lat"] - a["lat"]) * ky
    length = math.hypot(bx, by)
    if length == 0:
        return math.hypot(px, py)
    return abs(bx * py - by * px) / length


def trim(points: list[dict], metres: float = TRIM_M) -> list[dict]:
    """§4.3: drop the first and last [metres] of the route, after distance has been computed."""
    if len(points) < 2:
        return []

    def cut(order: range) -> int:
        idx = list(order)
        run = 0.0
        for k in range(1, len(idx)):
            a, b = points[idx[k - 1]], points[idx[k]]
            run += haversine_m(a["lat"], a["lon"], b["lat"], b["lon"])
            if run >= metres - 1e-6:
                return idx[k]
        return -1

    lo = cut(range(len(points)))
    hi = cut(range(len(points) - 1, -1, -1))
    if lo < 0 or hi < 0 or lo >= hi:
        return []
    return points[lo : hi + 1]
