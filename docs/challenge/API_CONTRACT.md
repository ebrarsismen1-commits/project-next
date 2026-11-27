# Arena & Progression API — Behaviour and Error Contract (Phase 2)

| Field | Value |
|---|---|
| Document | `docs/challenge/API_CONTRACT.md` |
| Phase | 2 (D-047). Documents only |
| Status | **Proposed** by Challenge (C). YAML 0.2.0-draft checked 2026-11-26: A-01…A-17 applied and AC-Q1…Q4 answered (pauses split; `previewPar` is a GET; internal `/internal/*` router with audit; notification limits set by C and enforced by E, D-050). A-18 **closed** in 0.3.0-draft (Board `oneOf` IndividualBoard / CrewGoalBoard). A-19 and A-20 **closed** in 0.4.0-draft. **YAML confirmed against this contract.** 2026-11-27: A-20 revised for Brand R2-1 (`contribution` replaces `contribution_share`). The YAML still has `contribution_share` and is to be updated by its owner |
| Scope | Behaviour, guards, visibility and error codes for `/arena/*`, `/progression/*` and the arena-relevant parts of `/track/*`. **Paths and schemas live only in** `docs/engineering/openapi/openapi-v1.draft.yaml` (E). This document refers to operations by `operationId` and does not keep its own path list |
| Sources | `CHALLENGE_RULES.md` rules-1.1.0, `STATE_MACHINE.md`, `SCORING_SPEC.md`, `ANTI_CHEAT.md`, `DATA_MODEL.md`, ADR-0004 |

## 1. Review of `openapi-v1.draft.yaml` (0.1.0-draft)

The YAML is a good base: problem+json, `Idempotency-Key`, a `Metric` enum without nutrition or body metrics, and a `BoardEntry` with `additionalProperties: false`. The findings below are needed for this contract to be complete.

### 1.1 Contradicts an approved rule (must fix)

| ID | Where | Finding | Rule | Fix |
|---|---|---|---|---|
| A-01 | `ParticipationInput.qualifying_threshold` | The user sets the threshold. Since D-039 the threshold **and** `w_i` are system-derived; the participant chooses only the unit | D-039, V-CON-1 | Remove the field. Return the derived `threshold` and `weekly_target_days` in `Participant` |
| A-02 | `BoardEntry.completion` `maximum: 1.1` | Score is capped at 1.0. The 110 % arm existed only in the E3 concierge test, not in the product | D-034, INV-05 | `maximum: 1` |
| A-03 | `BoardEntry.markers` | `LATE_SYNC` belongs to the owner and disputes only, not the board. `SELF_CONFIRMED` must not appear to others on a minor's record. `STARTER`, `COMEBACK` and `LATE_JOIN` are **required** transparency markers and are missing | ANTI_CHEAT Part 5, R-MIN-5, S-2, R-LATE-4, PAR §3.1 | Markers: `STARTER`, `COMEBACK`, `LATE_JOIN`, `SELF_CONFIRMED`, `DISPUTED`, `STEPPED_BACK`. Add `late_join_day` and `paused_days_count` (a count, never a reason) |
| A-04 | `BoardEntry` | No par, target or unit. The Crew must see each participant's metric and par | R-MET-3, §10.10 | Add `par_week`, `unit`, `weekly_target_days` (Consistency) |

### 1.2 Missing to implement the state machines

| ID | Missing | Rule | Proposed `operationId` |
|---|---|---|---|
| A-05 | Challenge fields in `ChallengeInput`/`Challenge`: `name`, `late_join_allowed`, `max_participants`, Crew `pledge_per_week` + `crew_metric`, `reference_tz` (server-set), `template_version`, `scoring_version`, `cancel_reason`, timers. `Template.template_version` is an integer in the YAML but a semver string elsewhere | §5.1, R-VER-1, R-05 | — |
| A-06 | Edit and cancel a challenge | C-T3/6/8, R-CANC-1/2 | `updateDraftChallenge`, `cancelChallenge` |
| A-07 | Decline a challenge invitation; eligibility errors on accept (only `410` today) | P-T2/P-T3, §5.2 | `declineInvitation`; errors in §3 |
| A-08 | Par preview before confirming, including the D1 "is this a comeback?" prompt and the starter level | D-035, S-1, PAR §3.1 | `previewPar` |
| A-09 | Setup completion (`JOINED` → `READY`) with rule acknowledgement, data-sharing consent and time zone confirmation | P-T6, §5.4 steps 1 and 5 | `completeSetup` (or fields on `setupParticipation`; §2.3) |
| A-10 | Creator removes a participant before start | P-T14, R-REM-1/2 | `removeParticipant` |
| A-11 | Participant-only day detail ("counted 75 of 92 min") | R-PGR-1, §7.5 | `getMyDays` |
| A-12 | Sharing opt-ins (activity list, Crew contribution) | §10.10, R-MIN-2 | `updateMySharing` |
| A-13 | Results (provisional revisions, final versions) and "how this is scored" | R-FIN-1..5, R-VER-4 | `getResults`, `getScoringRules` |
| A-14 | Dispute lifecycle: list, owner keep or remove, flagger withdraw. `openDispute` has no `PAR` target and no `note` | DS-T1..6, R-DISP-1/5 | `listDisputes`, `respondToDispute`, `withdrawDispute` |
| A-15 | Holds: list own, confirm | ANTI_CHEAT Part 4 | `listMyHolds`, `confirmHold` |
| A-16 | Appeals, once per item | Part 7 | `createAppeal` |
| A-17 | `setPauses` replaces the whole set with `PUT`, which would allow removing or adding **past** dates (retroactive pause) | R-PAUSE-1, ADV-15 | `addPauses` (POST, today/future) and `cancelPause` (DELETE, future only), or keep `PUT` with the diff rule in §2.5 |

### 1.2a Found on re-check (0.2.0-draft)

| ID | Missing | Rule | Fix |
|---|---|---|---|
| A-18 | The `Board` schema has no Crew Goal fields: `crew_progress`, `crew_target_g`, `reached_on_day`, `outcome` (`REACHED`/`NOT_REACHED`/`NO_RESULT`), and per-member status (participating / paused / stepped back / left) without contribution amounts | §9.5, R-CREW-3/4, §4 below | Add a Crew Goal variant of `Board` (e.g. `oneOf` by mode), with `rank_group` always omitted — **Closed (0.3.0-draft)** |
| A-19 | `CrewGoalBoard.crew_progress` has `minimum: 0` but no maximum | R-CREW-3 `min(1, Σ counted / G)` | `maximum: 1` |
| A-20 | `CrewGoalBoard.members[]` has `additionalProperties: false` and no contribution field, so a member who opted in (`updateMySharing`) can't have their contribution shown | §10.10, CD-017 | **Revised 2026-11-27 (Brand R2-1: no per-member percentages on the Crew Goal).** Optional `contribution` = the member's counted amount in the goal's unit (engine `CrewMemberResult.counted`). Present on the viewer's own row, and on another member's row only when that member opted in (`share_crew_contribution`) and is not a minor. Otherwise omitted. The viewer's own row also carries `share` (`CrewMemberResult.share`, in the goal's unit) and `capped` (counted ≥ `member_cap`, which drives `crewGoalCapNote`). Neither is ever sent for another member. `contribution_share` (0–1) is removed. The YAML (`openapi-v1.draft.yaml`) needs the same change |

### 1.3 Fine as is

- No XP write endpoint. XP is posted only by services (T14).
- `XpSummary.today_behaviour` matches CD-036 (D-048).
- `StepSampleInput.source_device_key` is nullable with a platform fallback (CD-037, D-046 Q3).
- `answerSameWorkout` covers O-5. It resolves an `arena.activity_holds` row through the service.

## 2. Operation behaviour

These rules apply to every arena command:
- **Authorization:** the caller must be an active member of the challenge's Crew, checked via the `social` service. Non-members get `404 not_found`, never `403`, so a challenge's existence isn't revealed.
- **Idempotency:** every `POST`/`PUT`/`PATCH`/`DELETE` accepts `Idempotency-Key`. A replay within 24 h returns the original status and body. The same key with a different body gets `422 idempotency_key_reused`.
- **Locking:** challenge row → participant rows by id → per-user locks (DATA_MODEL §2). Conflicting commands are serialised, never merged. Concurrent leave + pause has a deterministic winner (CON-04).
- **After PROVISIONAL:** participant commands other than dispute and sharing actions get `409 challenge_closed` (X-4).
- **Time:** "today" is the participant's PTZ date. Challenge-level guards (start ≥ tomorrow, late-join cutoff) use the RTZ.

### 2.1 Challenges

| `operationId` | Guards (in order) | Effect | Errors |
|---|---|---|---|
| `listTemplates` | — | Active templates allowed in the caller's region | — |
| `createChallenge` | Crew member; Crew has < 3 in `SCHEDULED`/`ACTIVE` (R-CRE-4); template active in the region; `duration_days` in the template set; name 3–40 chars, no URL, moderated; minor creator rule R-MIN-7 | `DRAFT`; creator participant `JOINED` (R-CRE-2); RTZ = creator's zone | `crew_challenge_limit`, `template_not_allowed`, `duration_not_allowed`, `name_invalid`, `minor_create_not_allowed` |
| `updateDraftChallenge` | Creator; `DRAFT` | Edits fields | `invalid_state`, `not_creator` |
| `publishChallenge` | Creator; `DRAFT`; `start_date` ≥ tomorrow and ≤ 30 days ahead (RTZ) | `SCHEDULED`; versions pinned; invitations created | `start_date_invalid`, `invalid_state` |
| `cancelChallenge` | Creator. `DRAFT`/`SCHEDULED`: always. `ACTIVE`: only while `now < active_started_at + 24 h` | `CANCELLED`; participants per X-2; XP unchanged | `cancel_window_closed`, `invalid_state` |
| `getChallenge`, `listCrewChallenges` | Crew member | `DRAFT` visible to the creator only | — |

### 2.2 Invitations and joining

| `operationId` | Guards | Effect | Errors |
|---|---|---|---|
| `acceptInvitation` (challenge invitation) | Joinable (`SCHEDULED`, or `ACTIVE` before the late-join cutoff with `late_join_allowed`); §5.2 eligibility; below `max_participants`; user below 3 concurrent challenges; never `LEFT`/`REMOVED` from this challenge | `JOINED`; PTZ captured from the device zone and confirmed in setup | `not_joinable` (410), `challenge_full`, `concurrent_challenge_limit`, `rejoin_not_allowed`, `not_eligible` with `errors[].code` ∈ `age`, `consent_required`, `not_crew_member`. `consent_required` covers only §5.2 item 7: a regional or guardian consent for sharing health-derived progress (`consent_status ≠ SATISFIED` where a region requires it; no region is configured in v1). It is never the Fuel purpose `SENSITIVE_DATA_PROCESSING` (D-072). The sharing acknowledgement is checked at `completeSetup` (`setup_incomplete`) |
| `declineInvitation` | `PENDING` | `DECLINED`; reminders stop; can still be accepted later (R-INV-4) | `not_joinable` |

### 2.3 Setup, par and lock

| `operationId` | Guards | Effect | Errors |
|---|---|---|---|
| `previewPar` (read-only) | Participant `JOINED`/`READY`; unit allowed by the template | Returns: par, `T_i`, `cap_day` for the given `planned_active_days`, `par_kind` and the derivation trace (owner only); `comeback_prompt: true` when D1 flags; whether a comeback is available; the starter levels allowed for this user (no "Getting started" after 2 starter races or 28 days) | `metric_not_allowed`, `comeback_not_available` |
| `setupParticipation` | Before own lock; `JOINED`/`READY` | Stores metric, `declared_step_source` (required for `STEPS`: a key the user has samples for, or the platform default), `planned_active_days` 2–7, `comeback` (bool), `starter_level`, `ptz`. Par is computed server-side; the client **never** sends a target. An edit while `READY` returns the participant to `JOINED` (P-T7) | `target_locked`, `metric_not_allowed`, `planned_days_out_of_range`, `step_source_required`, `comeback_not_available`, `starter_level_not_allowed` |
| `completeSetup` | All setup fields valid; `rules_ack_version` = pinned `rules_version`; sharing-consent acknowledgement | `READY`. A comeback is recorded here and counts toward the 1-per-90-days limit | `setup_incomplete`, `rules_version_mismatch` |
| (scheduler, P-T8) | Own window start | Locks inputs; later setup calls get `target_locked` | — |

Minors (`MINOR_16_17`): the server applies bounds × 0.75, `w`/`p` ≤ 5 and `c` = 1.25 (R-MIN-3). Responses show the resulting par without mentioning age.

### 2.4 During the challenge

| `operationId` | Guards | Effect | Errors |
|---|---|---|---|
| `getBoard` | Crew member in the challenge (other Crew members: final outcome only, OD-12) | Projection per §4 | — |
| `getMyDays` | Own participant | Per day: raw, counted, held, paused, qualifies, overlap marker; items with status (DATA_MODEL §2.2) | — |
| `leaveChallenge` | Before `PROVISIONAL`. `health_withdrawal: true` only from `ACTIVE`/`PAUSED` | `LEFT` or `WITHDRAWN_HEALTH`; Crew Goal `G` reduced for remaining days; no negative XP | `invalid_state`, `challenge_closed` |
| `removeParticipant` | Creator; challenge `SCHEDULED` | `REMOVED` | `invalid_state` (after start, R-REM-2), `not_creator` |
| `updateMySharing` | Own participant | Sets opt-ins; always false for minors | `sharing_not_allowed_for_minor` |

### 2.5 Pauses

Each date is evaluated in the participant's PTZ at request time.

**Adding a pause**
- Each date must be today or later, and inside the window.
- Today is allowed only if today's `counted_amount = 0`.
- Total non-cancelled pauses ≤ `floor(0.3 × D_i)`.

**Cancelling a pause**
- Future dates only. Today and past pauses can't be changed.

**If `PUT setPauses` is kept**
- The server diffs the request against the stored set.
- Any change to a date before today gets `retroactive_pause_not_allowed`.

**Errors**
- `retroactive_pause_not_allowed` (422)
- `pause_after_activity` (409)
- `pause_limit_exceeded` (422)
- `pause_outside_window` (422)

### 2.6 Disputes, holds, appeals

| `operationId` | Guards | Effect | Errors |
|---|---|---|---|
| `openDispute` | Flagger `ACTIVE`/`PAUSED`/`FINISHED`; challenge `ACTIVE`…`PROVISIONAL`, inside the dispute window; target `CONTRIBUTION` (item id) or `PAR`; ≤ 5 per flagger; a minor receives ≤ 3, further flags go to moderation (response `202`) | `OPEN`; notifies the owner, and the creator unless the target is a minor. The flagger's identity is hidden from a minor target | `flag_limit_reached` (429), `dispute_window_closed`, `invalid_target`, `cannot_flag_self` |
| `respondToDispute` | Owner; `action` ∈ `keep` (with note) or `remove` (contribution only) | `OWNER_RESPONDED`, or `RESOLVED_WITHDRAWN_BY_OWNER` + recompute. A `remove` in `PROVISIONAL` increments `provisional_revision` (C-T12) | `not_owner`, `dispute_window_closed` |
| `withdrawDispute` | Flagger | `RESOLVED_DISMISSED_BY_FLAGGER` | `not_flagger` |
| `listMyHolds` | Owner | Open holds with neutral copy keys | — |
| `confirmHold` | Owner; hold `OPEN` | `CONFIRMED_BY_OWNER`; the record counts with `SELF_CONFIRMED`. A 2nd confirmation within 30 days sets the attachment requirement | `invalid_state` |
| `createAppeal` | Owner; the object is their own hold or a platform action; no earlier appeal on it | `OPEN` | `appeal_exists` |

While the attachment requirement is active, manual entries without an attachment reference are rejected with `attachment_required` (track). Attachment storage is E's decision (EQ-5).

### 2.7 Track behaviour arena relies on

| `operationId` | Contract |
|---|---|
| `createManualActivity` | Backdating ≤ 48 h from server time. Entries before the window start are stored in the personal log but not counted. 10/day limit, then `rate_limited` (429). The response may carry a hold; that is never an error |
| `updateActivity` | 20 edits/day. Creates a new version; arena recomputes the affected days until the snapshot |
| `deleteActivity` | Soft delete. A challenge is affected only until its snapshot (R-GRACE-4) |
| `importDeviceActivities`, `importStepSamples` | Idempotent upserts. A late record counts if it starts in the window and arrives before grace end. `first_seen_at − started_at > 72 h` adds `LATE_SYNC` (owner and disputes only) |
| `answerSameWorkout` | `same: true` merges the manual record into the device record; `false` releases the hold and both count (O-5) |

### 2.8 Progression

| `operationId` | Contract |
|---|---|
| `getXp` | Owner only. Reversals appear as negative amounts that reference the original. `NUTRITION_LOG_DAY` appears only here, never in arena responses (R-XP-6), and never exists for minors (R-MIN-4) |
| `listBadges` | Owner only. Crew-visible badges come later via profile, without nutrition badges |

XP awards and deterministic keys are defined in DATA_MODEL §2.3. Behaviour XP is capped at 50/day; challenge XP is never cut (D-048).

## 3. Error code catalogue

Codes are lowercase snake case (ADR-0004). The rule documents write the same codes in upper case, e.g. `TARGET_LOCKED` ⇔ `target_locked`. Clients map `code` to localised copy, and `detail` is never shown to users. User-facing copy follows R-COPY: neutral and never accusatory.

| `code` | HTTP | Rule | Typical operation |
|---|---|---|---|
| `not_found` | 404 | Deny by default | any |
| `invalid_state` | 409 | State machines | many |
| `challenge_closed` | 409 | X-4 | participant commands after `PROVISIONAL` |
| `not_creator` / `not_owner` / `not_flagger` | 403 | R-CRE, R-DISP | — |
| `crew_challenge_limit` | 409 | R-CRE-4 | `createChallenge` |
| `concurrent_challenge_limit` | 409 | R-CRE-4 | `acceptInvitation` |
| `template_not_allowed` / `duration_not_allowed` | 422 | R-TPL, D-025 | `createChallenge` |
| `name_invalid` | 422 | §5.1 | `createChallenge` |
| `minor_create_not_allowed` | 403 | R-MIN-7 | `createChallenge` |
| `start_date_invalid` | 422 | CD-006 | `publishChallenge` |
| `cancel_window_closed` | 409 | R-CANC-2 | `cancelChallenge` |
| `not_joinable` | 410 | R-INV-3, R-LATE-1 | invitations |
| `challenge_full` | 409 | §5.1 | `acceptInvitation` |
| `rejoin_not_allowed` | 409 | R-LEAVE-3 | `acceptInvitation` |
| `not_eligible` (+ `errors[].code`) | 403 | §5.2 | `acceptInvitation` |
| `metric_not_allowed` | 422 | V-PGR-2 | setup |
| `planned_days_out_of_range` | 422 | CD-027 | setup |
| `step_source_required` | 422 | R-MET-4 | setup |
| `comeback_not_available` | 409 | S-2 | setup |
| `starter_level_not_allowed` | 422 | PAR §3.1 | setup |
| `target_locked` | 409 | V-PGR-3 | setup after lock |
| `setup_incomplete` / `rules_version_mismatch` | 422 | P-T6 | `completeSetup` |
| `retroactive_pause_not_allowed` | 422 | R-PAUSE-1 | pauses |
| `pause_after_activity` | 409 | R-PAUSE-1 | pauses |
| `pause_limit_exceeded` / `pause_outside_window` | 422 | R-PAUSE-2 | pauses |
| `sharing_not_allowed_for_minor` | 403 | R-MIN-2 | `updateMySharing` |
| `flag_limit_reached` | 429 | R-DISP-2 | `openDispute` |
| `dispute_window_closed` | 409 | R-FIN-2 | disputes |
| `invalid_target` / `cannot_flag_self` | 422 | R-DISP-1 | `openDispute` |
| `appeal_exists` | 409 | Part 7 | `createAppeal` |
| `attachment_required` | 422 | Part 4 | `createManualActivity` |
| `backdate_limit` | 422 | R-ACT-3 | `createManualActivity` |
| `rate_limited` | 429 | Part 6 | track writes |
| `idempotency_key_reused` | 422 | ARCHITECTURE §4 | any write |

## 4. Visibility projections (§10.10, R-MIN-*)

The server builds every response for the specific viewer; nothing is filtered on the client. All viewers get the same `BoardEntry` schema. Fields the viewer may not see are **omitted**, not set to null.

| Field | Self | Same-challenge Crew member | Crew member not in the challenge |
|---|---|---|---|
| `completion`, `rank_group`, outcome | ✅ | ✅ | Final outcome only |
| `metric`, `par_week`, `unit`, `weekly_target_days` | ✅ | ✅, except on a minor's record (R-MIN-2) | ❌ |
| `paused_days_count`, `late_join_day` | ✅ | ✅, except on a minor's record (R-MIN-2, D-069) | ❌ |
| Markers `STARTER`, `COMEBACK`, `LATE_JOIN`, `DISPUTED`, `STEPPED_BACK` | ✅ | ✅ | ❌ |
| Marker `SELF_CONFIRMED` | ✅ | ✅, except on a minor's record | ❌ |
| Activity list | ✅ | Only if opted in; never for minors | ❌ |
| Crew Goal own contribution | ✅ | Only if opted in; never for minors | ❌ |
| Counted vs uncounted, holds, `LATE_SYNC`, `STEPS_OVERLAP_CORRECTED`, par trace | ✅ | ❌ | ❌ |
| Anything about nutrition; XP; level | ❌ in arena | ❌ | ❌ |

**Minor's record, seen by others (R-MIN-2, D-069):** only `completion`, `rank_group`, outcome, participation `state` and the markers in the table (never `SELF_CONFIRMED`). Every other field is omitted. The `LATE_JOIN` marker stays; the day number does not.

Crew Goal board: `rank_group` is always omitted. The board shows `crew_progress`, `G`, each member's status and `reached_on_day`.

Contract tests:
- Each viewer role (self, same-challenge member, other Crew member, stranger, blocked user) × each arena response, checked against this table (PRIVACY §6).
- A schema test that no arena schema contains a field from any `fuel` schema (ADV-23).

## 5. Open items

| ID | Item | Owner |
|---|---|---|
| AC-Q1 | Keep `PUT setPauses` with the diff rule, or split it into add and cancel (A-17)? C prefers the split | E |
| AC-Q2 | `previewPar` as a separate GET, or as a dry-run flag on `setupParticipation`? | E |
| AC-Q3 | Platform operations (moderation removal, platform cancel, post-final correction C-T14) are internal and not in the public YAML. Confirm an internal router with audit | E |
| AC-Q4 | Notification limits (R-INV-5, R-MIN-6) are enforced by the notification service. That is not part of the API contract, but it needs an owner | E / governance |
