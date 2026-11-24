# Project Next — Documentation Index

This folder is the shared source of truth for all workstreams (Engineering E1–E4, Brand & Product Design B1–B4, Challenge Engine C1–C4, Growth & Launch G1–G4).

Read the approved documents before making any decision. If two workstreams conflict, stop the conflicting work and request Founder resolution.

## Shared documents

| Document | Purpose |
|---|---|
| [product/PRD.md](product/PRD.md) | Product requirements and scope |
| [product/MASTER_ROADMAP.md](product/MASTER_ROADMAP.md) | Phases, milestones, dependencies |
| [product/DECISION_LOG.md](product/DECISION_LOG.md) | Every product, technical and governance decision |
| [product/PHASE_STATUS.md](product/PHASE_STATUS.md) | Current phase, gate status, handoffs |
| [product/RISK_REGISTER.md](product/RISK_REGISTER.md) | Risks, owners, mitigations |
| [compliance/APPLE_COMPLIANCE_MATRIX.md](compliance/APPLE_COMPLIANCE_MATRIX.md) | App Store requirements mapped to features |
| [governance/CHANGE_REQUEST_TEMPLATE.md](governance/CHANGE_REQUEST_TEMPLATE.md) | Template for material changes |

## Decision status lifecycle

Every decision, requirement and compliance item carries exactly one status:

| Status | Meaning | Who can set it |
|---|---|---|
| `Proposed` | Suggested by a workstream; not binding | Any workstream |
| `Approved` | Accepted by the Founder; binding | Founder only |
| `Implemented` | Built in code/design; not yet independently checked | Owning workstream |
| `Verified` | Checked with recorded evidence (test run, review, screenshot) | Owning workstream + reviewer |
| `Open` | Question or conflict awaiting Founder resolution | Any workstream |
| `Rejected` / `Superseded` | No longer valid; keep the entry, link the replacement | Founder only |

Rules:

- Never delete or silently rewrite an `Approved` entry. Supersede it with a new entry and a Change Request.
- `Verified` requires an evidence link. No evidence, no `Verified`.
- Do not record unverified research, interviews, statistics or test results as facts.

## Ownership of shared documents

To avoid concurrent-edit conflicts between agents, each shared document has one maintainer (see the header of each file). Other workstreams propose changes by adding entries with status `Proposed`, never by editing `Approved` content.
