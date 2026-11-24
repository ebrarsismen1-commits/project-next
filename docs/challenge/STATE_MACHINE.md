# PROJECT NEXT — Challenge & Participant State Machines

| Field | Value |
|---|---|
| Document | `docs/challenge/STATE_MACHINE.md` |
| Phase | C1 |
| Rules version | `rules-1.1.0-draft` |
| Status | **Proposed — awaiting Founder approval** (scope approved by D-018; mechanics need validation) |
| Date | 2026-11-24 |

Rule references (`R-…`) point to `CHALLENGE_RULES.md`.

General invariants:

- **INV-1** Every transition is triggered by exactly one command or one scheduled event. It is recorded as an append-only `challenge_event` (actor, time, from, to, reason) and is idempotent under a caller-supplied idempotency key.
- **INV-2** Time-based transitions are driven by a scheduler that compares `now()` with stored instants. Re-running the scheduler never produces a second transition (compare-and-set on `state` + `version`).
- **INV-3** A command sent from a state that is not a valid source for it is rejected with `INVALID_STATE` and has no side effects.
- **INV-4** Terminal states: challenge `FINAL`, `CANCELLED`; participant `EXPIRED`, `REVOKED`, `LEFT`, `REMOVED`, `WITHDRAWN_HEALTH`, `FINISHED`. `DECLINED` can still move to `JOINED` while the challenge is joinable (R-INV-4) and becomes `EXPIRED` once it is not.

---

## 1. Challenge state machine

```mermaid
stateDiagram-v2
    [*] --> DRAFT: create
    DRAFT --> SCHEDULED: publish
    DRAFT --> CANCELLED: cancel (creator)
    SCHEDULED --> ACTIVE: earliest window start [≥2 READY]
    SCHEDULED --> CANCELLED: creator / <2 READY at start / platform
    ACTIVE --> GRACE: latest window end
    ACTIVE --> CANCELLED: creator ≤24h / nobody left & no contributions / platform
    GRACE --> PROVISIONAL: grace end → compute results
    GRACE --> CANCELLED: platform
    PROVISIONAL --> PROVISIONAL: dispute removal → recompute
    PROVISIONAL --> FINAL: dispute window end & none open / 7-day limit
    PROVISIONAL --> CANCELLED: platform
    FINAL --> FINAL: platform correction (result_version+1)
    FINAL --> [*]
    CANCELLED --> [*]
```

### 1.1 Challenge states

| State | Meaning | Joinable | Activities counted | Board |
|---|---|---|---|---|
| `DRAFT` | Being configured; invisible to Crew | No | No | No |
| `SCHEDULED` | Published; invitations open; setup possible | Yes | No | Participant list only |
| `ACTIVE` | At least one participant window open | Until late-join cutoff | Yes | Live, "in progress" |
| `GRACE` | All windows closed; late syncs/corrections for in-window activities | No | In-window only | Live, "waiting for final syncs" |
| `PROVISIONAL` | Results computed; dispute window open | No | Snapshot; only R-DISP-5 removals | "Provisional" |
| `FINAL` | Immutable result (`result_version ≥ 1`) | No | No | Final |
| `CANCELLED` | Ended without result | No | No | No |

### 1.2 Challenge transitions

| # | From | To | Trigger | Guard | Side effects |
|---|---|---|---|---|---|
| C-T1 | — | `DRAFT` | `CreateChallenge` | Creator active in Crew; template valid; Crew below limit (R-CRE-4) | Creator participant `JOINED` (R-CRE-2) |
| C-T2 | `DRAFT` | `SCHEDULED` | `PublishChallenge` | §5.1 validations; `start_date ≥ tomorrow` (RTZ) | Pin versions (R-VER-1); create invitations (R-INV-1) |
| C-T3 | `DRAFT` | `CANCELLED` | `CancelChallenge` (creator) | — | — |
| C-T4 | `SCHEDULED` | `ACTIVE` | Scheduler: earliest window start | ≥ 2 `READY` | Participants whose window starts → `ACTIVE`, inputs lock (R-LOCK-1); Crew Goal `p` locks (R-LOCK-3) |
| C-T5 | `SCHEDULED` | `CANCELLED` | Scheduler: earliest window start | < 2 `READY` | `INSUFFICIENT_PARTICIPANTS` (R-CANC-3); notify |
| C-T6 | `SCHEDULED` | `CANCELLED` | Creator / platform | — | `CREATOR_CANCELLED` / `PLATFORM` |
| C-T7 | `ACTIVE` | `GRACE` | Scheduler: latest window end | — | Start 48 h grace timer |
| C-T8 | `ACTIVE` | `CANCELLED` | Creator | `now < active_started_at + 24h` (R-CANC-2) | No ranking; XP unaffected (R-CANC-6) |
| C-T9 | `ACTIVE` | `CANCELLED` | Last active participant leaves | Σ counted = 0 (R-CANC-4) | `NO_PARTICIPANTS` |
| C-T10 | `ACTIVE`/`GRACE`/`PROVISIONAL` | `CANCELLED` | Platform integrity/safety | Platform role; reason code | Audit record |
| C-T11 | `GRACE` | `PROVISIONAL` | Scheduler: grace end | — | Snapshot (R-GRACE-4); compute with pinned `scoring_version`; `ACTIVE`/`PAUSED` → `FINISHED`; open 72 h dispute window |
| C-T12 | `PROVISIONAL` | `PROVISIONAL` | Owner removes disputed activity (R-DISP-5) | Inside dispute window | Recompute; `provisional_revision + 1` |
| C-T13 | `PROVISIONAL` | `FINAL` | Scheduler | (window ended ∧ no open disputes) ∨ `now ≥ provisional_at + 7d` | Remaining disputes → `RESOLVED_EXPIRED` + markers; `result_version = 1`; grant achievements; post XP |
| C-T14 | `FINAL` | `FINAL` | Platform correction | Platform role; reason code | `result_version + 1`; notify; revoke achievements only on confirmed fraud (R-FIN-5) |

**Ordering within one scheduler tick:** C-T5 and C-T4 are mutually exclusive by guard. Participant transitions run before challenge transitions. C-T7 always runs before C-T11: `GRACE` is never skipped.

---

## 2. Participant state machine

```mermaid
stateDiagram-v2
    [*] --> INVITED: invitation created
    INVITED --> JOINED: accept
    INVITED --> DECLINED: decline
    DECLINED --> JOINED: accept (while joinable)
    INVITED --> EXPIRED: no longer joinable
    DECLINED --> EXPIRED: no longer joinable
    INVITED --> REVOKED: left Crew / challenge cancelled
    JOINED --> READY: setup complete
    READY --> JOINED: edit setup (before lock)
    JOINED --> EXPIRED: late-join cutoff, setup incomplete
    JOINED --> LEFT: leave
    READY --> LEFT: leave
    JOINED --> REMOVED: creator (before start)
    READY --> REMOVED: creator (before start)
    READY --> ACTIVE: own window starts (lock)
    ACTIVE --> PAUSED: day is paused
    PAUSED --> ACTIVE: day not paused
    ACTIVE --> LEFT: leave
    PAUSED --> LEFT: leave
    ACTIVE --> WITHDRAWN_HEALTH: step back
    PAUSED --> WITHDRAWN_HEALTH: step back
    ACTIVE --> REMOVED: platform moderation
    PAUSED --> REMOVED: platform moderation
    ACTIVE --> FINISHED: results computed
    PAUSED --> FINISHED: results computed
```

The creator's participant record starts in `JOINED`, skipping `INVITED`.

### 2.1 Participant states

| State | Meaning | Activity counts | On board |
|---|---|---|---|
| `INVITED` | Invitation pending | No | No |
| `DECLINED` | Declined; re-acceptable while joinable | No | No |
| `JOINED` | Accepted, setup incomplete | No | "Setting up" |
| `READY` | Setup complete, editable until lock | No | Metric + target shown |
| `ACTIVE` | Window open, today not paused | Yes | Yes |
| `PAUSED` | Window open, today paused | No (R-PAUSE-3) | "Paused" |
| `FINISHED` | Outcome assigned (§10.8) | No | Yes |
| `LEFT` | Left voluntarily, or challenge cancelled | No | No (Crew Goal contributions retained) |
| `WITHDRAWN_HEALTH` | Stepped back | No | "Stepped back", unranked |
| `REMOVED` | Creator (pre-start) or platform removal | No | No |
| `EXPIRED` | Did not finish joining in time | No | No |
| `REVOKED` | Invitation void | No | No |

> `PAUSED` is a **derived daily state**. Pauses are stored as a set of dates, and the state is the projection "today ∈ paused_dates". This keeps recalculation deterministic and makes "no retroactive pause" (R-PAUSE-1) a simple date check.

### 2.2 Participant transitions

| # | From | To | Trigger | Guard | Side effects |
|---|---|---|---|---|---|
| P-T1 | — | `INVITED` | Publish / user joins Crew | Challenge joinable | Notification (R-INV-5) |
| P-T2 | `INVITED`/`DECLINED` | `JOINED` | `AcceptInvitation` | Eligibility §5.2; below `max_participants` | Capture PTZ |
| P-T3 | `INVITED` | `DECLINED` | `DeclineInvitation` | — | Stop reminders |
| P-T4 | `INVITED`/`DECLINED` | `EXPIRED` | Scheduler | Not joinable anymore | — |
| P-T5 | `INVITED` | `REVOKED` | Left Crew / challenge cancelled | — | — |
| P-T6 | `JOINED` | `READY` | `CompleteSetup` | V-PGR / V-CON / V-CREW pass; consent acknowledged | — |
| P-T7 | `READY` | `JOINED` | `EditSetup` | Before own lock | Re-validate on completion |
| P-T8 | `READY` | `ACTIVE` | Scheduler: own window start | Challenge becoming/being `ACTIVE` | **Lock inputs** (R-LOCK-1) |
| P-T9 | `JOINED` | `EXPIRED` | Scheduler: late-join cutoff | Setup incomplete | One reminder beforehand (R-JOIN-3) |
| P-T10 | `ACTIVE` ↔ `PAUSED` | | PTZ day boundary | `today ∈ paused_dates` | — |
| P-T11 | `ACTIVE` | `ACTIVE` | `AddPause(dates)` | All dates ≥ today; today only if nothing counted today; total ≤ `floor(0.3·D_i)` | Recompute `T_eff` / `available_k` / `G`; if today is included → `PAUSED` |
| P-T12 | `JOINED`/`READY`/`ACTIVE`/`PAUSED` | `LEFT` | `LeaveChallenge` | Challenge before `PROVISIONAL` | Off board; Crew Goal `G` reduced (R-CREW-2); no rejoin (R-LEAVE-3) |
| P-T13 | `ACTIVE`/`PAUSED` | `WITHDRAWN_HEALTH` | `StepBack` | Before `PROVISIONAL` | As P-T12 with neutral label; no negative XP |
| P-T14 | `JOINED`/`READY` | `REMOVED` | Creator `RemoveParticipant` | Challenge `SCHEDULED` | — |
| P-T15 | `ACTIVE`/`PAUSED` | `REMOVED` | Platform moderation | Platform role; reason | Audit; Crew Goal treated as leave |
| P-T16 | `ACTIVE`/`PAUSED` | `FINISHED` | C-T11 | — | Outcome assigned |
| P-T17 | any non-terminal | `LEFT` | Leaves Crew / deletes account | — | Account deletion → anonymise (E-CREW-5, OD-10) |

---

## 3. Invitation projection

| Invitation | Participant state |
|---|---|
| `PENDING` | `INVITED` |
| `ACCEPTED` | `JOINED` or later |
| `DECLINED` | `DECLINED` |
| `EXPIRED` | `EXPIRED` (before accepting) |
| `REVOKED` | `REVOKED` |

---

## 4. Dispute state machine

```mermaid
stateDiagram-v2
    [*] --> OPEN: flag (reason)
    OPEN --> OWNER_RESPONDED: owner keeps + note
    OPEN --> RESOLVED_WITHDRAWN_BY_OWNER: owner removes/edits
    OWNER_RESPONDED --> RESOLVED_WITHDRAWN_BY_OWNER: owner removes/edits
    OPEN --> RESOLVED_DISMISSED_BY_FLAGGER: flagger withdraws
    OWNER_RESPONDED --> RESOLVED_DISMISSED_BY_FLAGGER: flagger withdraws
    OWNER_RESPONDED --> RESOLVED_KEPT_BY_OWNER: window ends
    OPEN --> RESOLVED_EXPIRED: window ends / 7-day limit
```

| # | Transition | Guard | Effect |
|---|---|---|---|
| DS-T1 | create `OPEN` | Flagger `ACTIVE`/`PAUSED`/`FINISHED`; ≤ 5 flags/challenge; challenge `ACTIVE`…`PROVISIONAL` | Notify owner + creator |
| DS-T2 | `OPEN → OWNER_RESPONDED` | Owner only | — |
| DS-T3 | → `RESOLVED_WITHDRAWN_BY_OWNER` | Owner removes/edits | Recompute (C-T12 if `PROVISIONAL`) |
| DS-T4 | → `RESOLVED_DISMISSED_BY_FLAGGER` | Flagger only | — |
| DS-T5 | `OWNER_RESPONDED → RESOLVED_KEPT_BY_OWNER` | Window end | "Disputed" marker |
| DS-T6 | `OPEN → RESOLVED_EXPIRED` | Window end / 7-day limit | "Disputed" marker |

---

## 5. Cross-machine consistency

| ID | Rule |
|---|---|
| X-1 | A participant can be `ACTIVE`/`PAUSED` only while the challenge is `ACTIVE`. |
| X-2 | On challenge `CANCELLED`: pre-join participants → `REVOKED`; others → `LEFT(CHALLENGE_CANCELLED)`. This reason does not trigger the rejoin block (it applies to a dead challenge only) and is not a user-initiated leave. |
| X-3 | Entering `PROVISIONAL` moves every `ACTIVE`/`PAUSED` participant to `FINISHED` in the same transaction. |
| X-4 | After `PROVISIONAL`, participant commands are rejected except dispute actions and visibility opt-ins. |
| X-5 | Challenge and participant changes caused by one event commit atomically (one DB transaction; lock challenge row first, then participants by id to avoid deadlocks — detail in C4). |

---

## 6. Acceptance criteria

- **AC-SM-01** Given `SCHEDULED` with 1 `READY` at start, then C-T5 fires (`INSUFFICIENT_PARTICIPANTS`) and C-T4 does not.
- **AC-SM-02** Given participants in UTC+3 and UTC−5, then `ACTIVE` begins at `start_date 00:00 UTC+3` and `GRACE` at `end_date+1 00:00 UTC−5`.
- **AC-SM-03** Given the scheduler processes the same tick twice, then exactly one `challenge_event` exists per transition.
- **AC-SM-04** Given `ACTIVE` for 25 h, when the creator cancels, then rejected `CANCEL_WINDOW_CLOSED`.
- **AC-SM-05** Given a participant `LEFT` by their own choice, when they accept again, then rejected `REJOIN_NOT_ALLOWED`.
- **AC-SM-06** Given `PROVISIONAL` with an `OPEN` dispute after 7 days, then the challenge is `FINAL` and the dispute `RESOLVED_EXPIRED`.
- **AC-SM-07** Given a participant became `ACTIVE`, then `EditSetup` returns `TARGET_LOCKED`.
- **AC-SM-08** Given `AddPause` for yesterday, then rejected `RETROACTIVE_PAUSE_NOT_ALLOWED`.
- **AC-SM-09** Given `AddPause` for today after a counted contribution today, then rejected `PAUSE_AFTER_ACTIVITY`.
- **AC-SM-10** Given a cancelled challenge, then formerly `ACTIVE` participants are `LEFT(CHALLENGE_CANCELLED)` and can join other challenges normally.
