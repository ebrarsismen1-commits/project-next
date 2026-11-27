"""Daily credit, the three modes, ranking and XP eligibility (SCORING_SPEC §4–§6, §10; R-PGR, R-CON, R-CREW).

Inputs are per-record rows in the participant's unit with the record's PTZ
start date already attributed (`attribute_date`, R-TIME-3/5). Nutrition never
enters this module: there is no field for it (D-017, R-XP-6).
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import date, datetime, timedelta
from decimal import ROUND_FLOOR, ROUND_HALF_UP, Decimal
from statistics import median
from zoneinfo import ZoneInfo

from .constants import COUNT_METRICS, EngineConstants, round_half_up

# Contribution statuses (DATA_MODEL §2.4, R-11)
COUNTED, HELD, MERGED, PAUSED_DAY, OUT_OF_WINDOW, WRONG_FAMILY = (
    "COUNTED",
    "HELD",
    "MERGED",
    "PAUSED_DAY",
    "OUT_OF_WINDOW",
    "WRONG_FAMILY",
)
METRIC_FAMILY = {"DISTANCE_WALK_RUN": "WALK_RUN", "DISTANCE_CYCLE": "CYCLE", "DISTANCE_SWIM": "SWIM"}


def attribute_date(started_at: datetime, ptz: str) -> date:
    """Challenge day of a record = PTZ date of its start instant, never split (R-TIME-3/5, CD-013)."""
    return started_at.astimezone(ZoneInfo(ptz)).date()


@dataclass(frozen=True)
class Record:
    """One canonical track record (or one steps day) as the arena sees it."""

    id: str
    local_date: date  # PTZ start date (attribute_date) or the steps date
    family: str | None = None  # activity family; None for a steps day
    minutes: float = 0.0
    distance_km: float = 0.0
    steps: int = 0
    merged: bool = False  # O-2: has merged_into_id
    held: bool = False  # open hold (Part 4, O-5)
    o6_shorter: bool = False  # O-6: shorter of a different-family overlap → 0 ACTIVE_MINUTES
    o6_non_overlap_minutes: float | None = None  # O-6: set when flagged OVERLAP_DIFFERENT_TYPE
    markers: tuple[str, ...] = ()


def metric_amount(metric: str, r: Record, c: EngineConstants) -> tuple[str, Decimal]:
    """(status, amount) of a record before windows, pauses and caps."""
    if r.merged:
        return MERGED, Decimal(0)
    if metric == "STEPS":
        amount = Decimal(r.steps) if r.family is None else None
        if amount is None:
            return WRONG_FAMILY, Decimal(0)
    elif metric in METRIC_FAMILY:
        if r.family != METRIC_FAMILY[metric]:
            return WRONG_FAMILY, Decimal(0)  # E-PGR-9
        amount = Decimal(str(r.distance_km))
    elif metric == "ACTIVE_MINUTES":
        if r.family is None:
            return WRONG_FAMILY, Decimal(0)
        amount = Decimal(0) if r.o6_shorter else Decimal(str(r.minutes))
    elif metric == "SESSIONS":
        if r.family is None:
            return WRONG_FAMILY, Decimal(0)
        long_enough = r.minutes >= c.session_min_minutes
        if r.o6_non_overlap_minutes is not None:
            long_enough = long_enough and r.o6_non_overlap_minutes >= c.session_min_minutes
        amount = Decimal(1 if long_enough else 0)
    else:
        return WRONG_FAMILY, Decimal(0)
    return (HELD if r.held else COUNTED), amount


@dataclass(frozen=True)
class Window:
    start_date: date  # first counted day (late join: day after setup, R-LATE-2)
    days: int  # D_i
    pauses: frozenset[date] = frozenset()
    end_before: date | None = None  # Crew Goal leaver: first day no longer counted (R-CREW-2)

    def day_index(self, d: date) -> int | None:
        i = (d - self.start_date).days + 1
        if 1 <= i <= self.days and (self.end_before is None or d < self.end_before):
            return i
        return None

    @property
    def dates(self) -> list[date]:
        return [self.start_date + timedelta(days=i) for i in range(self.days)]

    @property
    def effective_days(self) -> int:
        return sum(1 for d in self.dates if self.day_index(d) is not None and d not in self.pauses)


@dataclass(frozen=True)
class ContributionRow:
    record_id: str
    local_date: date
    challenge_day: int | None
    amount: Decimal
    status: str
    markers: tuple[str, ...]


@dataclass(frozen=True)
class DailyCredit:
    challenge_day: int
    local_date: date
    raw_amount: Decimal
    held_amount: Decimal
    counted_amount: Decimal
    is_paused: bool
    qualifies: bool = False


def classify(metric: str, records: list[Record], w: Window, c: EngineConstants) -> list[ContributionRow]:
    rows = []
    for r in sorted(records, key=lambda r: (r.local_date, r.id)):  # PROP-06: order-independent
        status, amount = metric_amount(metric, r, c)
        idx = w.day_index(r.local_date)
        if status in (COUNTED, HELD) and idx is None:
            status = OUT_OF_WINDOW
        elif status == COUNTED and r.local_date in w.pauses:
            status = PAUSED_DAY  # R-PAUSE-3, R-CON-7
        rows.append(ContributionRow(r.id, r.local_date, idx, amount, status, r.markers))
    return rows


def daily_credits(
    rows: list[ContributionRow], w: Window, cap: Decimal | None, threshold: Decimal | None = None
) -> list[DailyCredit]:
    """One row per window day. `cap` = PGR daily cap (None: uncapped); `threshold` = qualifying-day rule."""
    out = []
    for d in w.dates:
        idx = w.day_index(d)
        if idx is None:
            continue
        paused = d in w.pauses
        day = [r for r in rows if r.local_date == d]
        raw = sum((r.amount for r in day if r.status in (COUNTED, PAUSED_DAY)), Decimal(0))
        held = sum((r.amount for r in day if r.status == HELD), Decimal(0))
        eligible = Decimal(0) if paused else sum((r.amount for r in day if r.status == COUNTED), Decimal(0))
        counted = eligible if cap is None else min(eligible, cap)
        qualifies = threshold is not None and not paused and eligible >= threshold  # R-CON-2: summed, no cap
        out.append(DailyCredit(idx, d, raw, held, counted, paused, qualifies))
    return out


# ---------------------------------------------------------------- ranking


def rank_value(score: Decimal, c: EngineConstants) -> Decimal:
    return score.quantize(Decimal(1).scaleb(-c.rank_decimals), rounding=ROUND_HALF_UP)


def competition_ranks(values: dict[str, Decimal]) -> dict[str, int]:
    """Standard competition ranking '1, 1, 3' (R-PGR-5, PROP-10). Ties shared, no tiebreak."""
    ordered = sorted(values.values(), reverse=True)
    return {pid: ordered.index(v) + 1 for pid, v in values.items()}


@dataclass(frozen=True)
class Standing:
    participant_id: str
    score: Decimal
    score_rank_value: Decimal
    rankable: bool
    rank: int | None
    outcome: str
    counted_total: Decimal = Decimal(0)
    detail: dict = field(default_factory=dict)


def rank_standings(prelim: list[Standing], c: EngineConstants) -> tuple[list[Standing], str | None]:
    """Assign ranks among rankable participants; fewer than 2 rankable → NO_RESULT (R-PGR-7)."""
    rankable = {s.participant_id: s.score_rank_value for s in prelim if s.rankable}
    if len(rankable) < c.min_ready_participants:
        return [_with_rank(s, None) for s in prelim], "NO_RESULT"
    ranks = competition_ranks(rankable)
    return [_with_rank(s, ranks.get(s.participant_id)) for s in prelim], None


def _with_rank(s: Standing, rank: int | None) -> Standing:
    return Standing(
        s.participant_id, s.score, s.score_rank_value, s.rankable, rank, s.outcome, s.counted_total, s.detail
    )


# ---------------------------------------------------------------- Par Challenge


def pgr_standing(pid: str, credits: list[DailyCredit], target: Decimal, c: EngineConstants) -> Standing:
    counted = sum((d.counted_amount for d in credits), Decimal(0))
    score = min(c.dec("completion_cap"), counted / target) if target > 0 else Decimal(0)
    if counted <= 0:
        outcome = "NO_ACTIVITY"
    elif score >= c.dec("completion_cap"):
        outcome = "GOAL_MET"
    else:
        outcome = "GOAL_PARTIAL"
    met_day = None
    if outcome == "GOAL_MET":
        run = Decimal(0)
        for d in sorted(credits, key=lambda d: d.challenge_day):
            run += d.counted_amount
            if run >= target:
                met_day = d.challenge_day
                break
    return Standing(
        pid,
        score,
        rank_value(score, c),
        counted > 0 and target > 0,
        None,
        outcome,
        counted,
        {"goal_met_on_day": met_day},
    )


# ---------------------------------------------------------------- Consistency (days-par, D-039)


def consistency_threshold(metric: str, par: Decimal, a: int, c: EngineConstants) -> Decimal:
    if metric in COUNT_METRICS:
        return Decimal(1)
    return round_half_up(c.dec("consistency_threshold_share") * par / a, c.precision(metric))


def weekly_qualifying_counts(daily: dict[date, float], join_date: date, n: int, first: date | None, thr: Decimal):
    """Qualifying days per rolling 7-day block before join, oldest first (same blocks as par)."""
    out = []
    for k in range(n):
        end = join_date - timedelta(days=1 + 7 * k)
        days = [end - timedelta(days=i) for i in range(7)]
        if first is None or days[-1] < first:
            break
        out.append(sum(1 for d in days if Decimal(str(daily.get(d, 0))) >= thr))
    return list(reversed(out))


@dataclass(frozen=True)
class DaysPar:
    threshold: Decimal
    w: int
    w_raw: int | None
    w_floor: int | None
    kind: str  # HISTORY / STARTER / COMEBACK / RESTORED_D1


def days_par(
    *,
    threshold: Decimal,
    daily: dict[date, float],
    first_data_date: date | None,
    join_date: date,
    calibrated: bool,
    d1_flagged: bool,
    comeback: bool,
    previous_w: int | None,
    is_minor: bool,
    c: EngineConstants,
) -> DaysPar:
    lo, hi = c.consistency_w_range
    if is_minor:
        hi = min(hi, c.consistency_w_max_minor)  # R-MIN-3

    def clamp(x: int) -> int:
        return max(lo, min(hi, x))

    if not calibrated:
        return DaysPar(threshold, clamp(c.consistency_starter_w), None, None, "STARTER")
    q4 = weekly_qualifying_counts(daily, join_date, c.par_base_weeks, first_data_date, threshold)
    q13 = weekly_qualifying_counts(daily, join_date, c.par_long_weeks, first_data_date, threshold)
    w_raw = int(median(q4)) if q4 else 0  # ⌊median⌋; median of ints is an int or x.5
    if comeback:
        return DaysPar(threshold, clamp(w_raw), w_raw, None, "COMEBACK")
    if d1_flagged:  # S-4
        return DaysPar(threshold, clamp(int(median(q13))), w_raw, None, "RESTORED_D1")
    w_floor = (
        int((c.dec("consistency_floor_share") * Decimal(str(median(q13)))).to_integral_value(rounding=ROUND_FLOOR))
        if len(q13) >= c.par_floor_min_weeks
        else None
    )
    w = clamp(max(w_raw, w_floor or 0))
    if previous_w is not None:
        w = clamp(max(w, previous_w - 1))  # at most 1 day down vs the previous challenge
    return DaysPar(threshold, w, w_raw, w_floor, "HISTORY")


def consistency_standing(pid: str, credits: list[DailyCredit], w: Window, w_i: int, c: EngineConstants) -> Standing:
    by_day = {d.local_date: d for d in credits}
    weeks = []
    for k in range((w.days + 6) // 7):
        week_dates = [w.start_date + timedelta(days=7 * k + i) for i in range(7) if 7 * k + i < w.days]
        available = sum(1 for d in week_dates if d not in w.pauses)
        required = int(Decimal(w_i * available) / 7 + Decimal("0.5"))  # R-CON-3, half-up
        qualifying = sum(1 for d in week_dates if d in by_day and by_day[d].qualifies)
        weeks.append(
            {"week": k + 1, "required": required, "qualifying": qualifying, "credited": min(qualifying, required)}
        )
    req = sum(x["required"] for x in weeks)
    cred = sum(x["credited"] for x in weeks)
    any_activity = any(d.counted_amount > 0 for d in credits)
    detail = {
        "weeks": weeks,
        "weeks_on_target": sum(1 for x in weeks if x["required"] > 0 and x["credited"] >= x["required"]),
        "extra_days": sum(max(0, x["qualifying"] - x["required"]) for x in weeks),  # participant only
    }
    if req == 0:
        return Standing(pid, Decimal(0), Decimal(0), False, None, "NOT_RANKABLE", Decimal(cred), detail)
    score = Decimal(cred) / Decimal(req)
    if not any_activity:
        outcome = "NO_ACTIVITY"
    elif cred >= req:
        outcome = "ON_TARGET"
    else:
        outcome = "PARTIAL"
    return Standing(pid, score, rank_value(score, c), any_activity, None, outcome, Decimal(cred), detail)


# ---------------------------------------------------------------- Crew Goal (§9)


@dataclass(frozen=True)
class CrewMember:
    participant_id: str
    window: Window  # end_before set for leavers / step-backs / removals (R-CREW-2)
    credits: list[DailyCredit]
    is_minor: bool
    finished: bool  # still in the challenge at results (FINISHED), not LEFT/WITHDRAWN/REMOVED


@dataclass(frozen=True)
class CrewMemberResult:
    participant_id: str
    share: Decimal
    counted: Decimal
    member_cap: Decimal
    counted_days: int


@dataclass(frozen=True)
class CrewResult:
    goal: Decimal
    progress: Decimal
    outcome: str  # REACHED / NOT_REACHED / NO_RESULT
    reached_on: date | None
    members: list[CrewMemberResult]


def crew_pledge(metric: str, p: Decimal, is_minor: bool, c: EngineConstants) -> Decimal:
    if metric == "QUALIFYING_DAYS" and is_minor:
        return min(p, Decimal(c.crew_pledge_max_minor_days))  # R-MIN-3 (interpretation I-1)
    return p


def crew_goal(metric: str, p: Decimal, members: list[CrewMember], c: EngineConstants) -> CrewResult:
    out: list[CrewMemberResult] = []
    goal = Decimal(0)
    daily_series: dict[date, Decimal] = {}
    for m in members:
        pm = crew_pledge(metric, p, m.is_minor, c)
        share = pm * m.window.effective_days / 7
        goal += share
        cap_c = c.dec("crew_member_cap_c_minor" if m.is_minor else "crew_member_cap_c")
        member_cap = cap_c * share
        per_day: list[tuple[date, Decimal]] = []
        if metric == "QUALIFYING_DAYS":
            weeks: dict[int, int] = {}
            for d in sorted(m.credits, key=lambda d: d.challenge_day):
                if not d.qualifies:
                    continue
                k = (d.challenge_day - 1) // 7
                if weeks.get(k, 0) < c.crew_max_days_per_week:
                    weeks[k] = weeks.get(k, 0) + 1
                    per_day.append((d.local_date, Decimal(1)))
        else:
            ceil_u = c.ceiling(metric)
            per_day = [(d.local_date, min(d.counted_amount, ceil_u)) for d in m.credits if d.counted_amount > 0]
        counted, left = Decimal(0), member_cap
        for d, amt in sorted(per_day):
            take = min(amt, left)
            if take > 0:
                daily_series[d] = daily_series.get(d, Decimal(0)) + take
                counted += take
                left -= take
        out.append(CrewMemberResult(m.participant_id, share, counted, member_cap, sum(1 for _, a in per_day if a > 0)))
    total = sum((x.counted for x in out), Decimal(0))
    if goal <= 0 or not any(m.finished for m in members):
        return CrewResult(goal, Decimal(0), "NO_RESULT", None, out)  # R-CREW-3, E-CREW-3
    progress = min(Decimal(1), total / goal)
    reached_on = None
    if progress >= 1:
        run = Decimal(0)
        for d in sorted(daily_series):
            run += daily_series[d]
            if run >= goal:
                reached_on = d
                break
    return CrewResult(goal, progress, "REACHED" if progress >= 1 else "NOT_REACHED", reached_on, out)


# ---------------------------------------------------------------- XP eligibility (D-040, D-048)


@dataclass(frozen=True)
class XpAward:
    participant_id: str
    source: str  # CHALLENGE_FINISHED / PAR_MET / CONSISTENCY_ON_TARGET / CREW_GOAL_REACHED


def xp_awards(
    mode: str, standings: list[Standing] | None = None, crew: CrewResult | None = None, finished: set[str] | None = None
) -> list[XpAward]:
    """Challenge XP at FINAL. Placement earns nothing (S-3). Cancelled challenges call nothing (R-CANC-6)."""
    awards: list[XpAward] = []
    if mode in ("PERSONAL_GOAL_RACE", "CONSISTENCY"):
        goal = "GOAL_MET" if mode == "PERSONAL_GOAL_RACE" else "ON_TARGET"
        src = "PAR_MET" if mode == "PERSONAL_GOAL_RACE" else "CONSISTENCY_ON_TARGET"
        for s in sorted(standings or [], key=lambda s: s.participant_id):
            awards.append(XpAward(s.participant_id, "CHALLENGE_FINISHED"))
            if s.outcome == goal:
                awards.append(XpAward(s.participant_id, src))
    elif mode == "CREW_GOAL" and crew is not None:
        fin = finished or set()
        for m in sorted(crew.members, key=lambda m: m.participant_id):
            if m.participant_id not in fin:
                continue  # leavers keep contributions, not achievements (R-LEAVE-2; interpretation I-2)
            awards.append(XpAward(m.participant_id, "CHALLENGE_FINISHED"))
            if crew.outcome == "REACHED" and m.counted_days >= 1:
                awards.append(XpAward(m.participant_id, "CREW_GOAL_REACHED"))
    return awards
