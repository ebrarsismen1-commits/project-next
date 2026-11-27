# Phase 4 End Report — Challenge Engine and Crews

- **Prepared by:** Governance session
- **Date:** 2026-11-27
- **Status:** Approved by the Founder 2026-11-27 ("Şartı kaldır"). The E1 evidence condition for this gate (D-056) is **waived** (D-070). Phase 4 is closed and Phase 5 is open. The items in §4 carry forward.

## 1. Summary

Arena now runs end to end on the iOS simulator against the local backend:
- **Challenges:** Par Challenge, Consistency Challenge and Crew Goal per rules-1.1.0. They cover create, invite, join (including the starter-par path for users without history), daily credit, caps, ranking, provisional and final results, and personal XP.
- **Crews:** create, invite (system share sheet), join, leave, roles, and report/block. There is no chat (R-022).
- **Engine:** the C4 engine is made of pure functions (par, caps, scoring, state machine, trust) and is wired to the API. A real concurrent test (CON-01) found a daily-credit race, which is fixed with a participant row lock.
- **Minors (16–17):** other viewers get an allowlisted row: name, initials, %, rank, outcome and markers. Nothing else is sent on boards or results (R-MIN-2, D-069).
- **Arena UI:** built in v1.2 Night track. Brand ran 3 review rounds and closed with no P0 or P1.

Evidence is in [../engineering/HANDOVER.md](../engineering/HANDOVER.md) (rounds 1c–3d) and the captures in [../engineering/screenshots/phase4/](../engineering/screenshots/phase4/).

## 2. Deliverables against acceptance criteria

| # | Deliverable | Result | Met? |
|---|---|---|---|
| 1 | Arena schema migration | 0004 + 0005; C accepted M-1…M-6 | Yes |
| 2 | Challenge engine (C4) | C accepted; XP-12 unskipped | Yes |
| 3 | Trust layer | Engine and integration IDs C listed pass; CON-01/03/04 | Yes |
| 4 | Crews | No chat; minor rules; report/block | Yes |
| 5 | Arena API | Contract tests; ADV-23 no-nutrition scan; OpenAPI draft validator OK | Yes |
| 6 | Arena app screens | Brand Round 3 sign-off; tr dark/light, AX5 and ar captures | Yes (demo); before-beta items in §4 |
| 7 | Phase 4 end report | This document | Yes |

## 3. Actual test results (governance re-runs, commit fce136e)

| Command | Result |
|---|---|
| `services/api: uv run pytest -q` | 210 passed |
| Two full pytest runs in parallel (per-run DB isolation) | 209 passed each, with no leftover DB (round 3) |
| `ruff check` / `ruff format --check` | Clean |
| `app: flutter analyze` | No issues found |
| `app: flutter test` | 28 passed |
| OpenAPI draft | `openapi-spec-validator` OK |

Phase 4 commits are 2e1f032 through fce136e, plus the earlier 41d2848 and 72cfe72.

## 4. Partial items carried forward

| Item | Blocked on |
|---|---|
| E1 interview evidence (D-018 validation of Cross-Sport Challenges and Crews) | Waived for this gate only (D-070). Still required before the Free Private Beta opens (Phase 6) |
| Arabic copy (still 0 keys translated; ar falls back to English) | Founder: native copywriter (spend) |
| Counsel-approved legal texts | Founder (D-053/D-054) |
| Real Sign in with Apple / Google | Founder: console setup (D-057) |
| Health Connect / Android run | Founder: emulator image approval |
| Food data source; adult calorie reference | Founder (RK-006, D-059) |
| Hosting and CI (ADR-0008) | Founder (D-052) |
| All Phase 3 carried items | See [PHASE_3_END_REPORT.md](PHASE_3_END_REPORT.md) §3 |

## 5. Handoff to Phase 5 (Compliance and quality hardening)

- **Engineering:**
  - Apple App Store and Google Play compliance matrices verified against the running app (privacy manifest, HealthKit usage strings, Health apps declaration, Data safety);
  - account deletion and export re-checked with Arena/Crews data;
  - accessibility and RTL sweep;
  - a hosted-CI plan, run only after the Founder's ADR-0008 decision.
- **Challenge:** an anti-cheat and fairness audit of the full TEST_MATRIX against the built system, plus minors and moderation rules.
- **Brand & Design:** review of store-facing screens and copy, AX5/RTL golden coverage, and a final copy review in tr and en.
- **Growth:** the E1 plan stays ready. Store listing drafts are text only, with nothing published (D-022).
