# Screen Review — iOS vertical slice

- **Maintainer:** Brand & Product Design workstream
- **Status:** **Waiting for screenshots.** `docs/engineering/screenshots/` did not exist on 2026-11-26.
- **Reviews against:** [../DESIGN_SYSTEM.md](../DESIGN_SYSTEM.md) (final), [FLUTTER_COMPONENT_SPECS.md](FLUTTER_COMPONENT_SPECS.md) §6 checklist, [UX_COPY_PHASE3.md](UX_COPY_PHASE3.md).
- **Slice scope (governance):** onboarding, the 5 tabs, Track, Fuel, Profile, deletion.
- **Routing:** the fix list goes to Engineering directly, with a copy to governance.

## How findings are ranked

| Priority | Meaning | Examples |
|---|---|---|
| **P0 — blocking** | Breaks an approved rule or blocks a user | Fuel uses par amber, brand green as data, error red, a target or "remaining/over" (D-017, D-043). Text or controls under contrast minimums, under 44 pt targets, unlabeled controls. Overflow or clipping at large text. RTL layout not mirrored, or numbers flipped. Consent toggles on by default. Deletion > 3 taps or guilt copy. A logo or app name shown (D-032). |
| **P1 — fix before release** | Wrong component, token or copy | Raw colours, ad-hoc buttons, strings not from the ARB, a disabled button without a reason, the wrong empty state, a missing privacy line on Fuel. |
| **P2 — polish** | Spacing, alignment, motion, type details | Off-scale spacing, radius, weight, icon mirroring of non-directional icons. |

## Screenshots needed to check the blocking rules

Without these variants, the P0 checks for dark mode, RTL and large text can't be done from screenshots.

| Screen | light · en · default | dark · en | light · **ar** (RTL) | light · en · **AX5 / largest text** | light · **tr** |
|---|---|---|---|---|---|
| S-001 Welcome | ✓ | | | | ✓ |
| S-011 Age gate (unset + set) | ✓ | | ✓ | ✓ | |
| S-014 Consents | ✓ | ✓ | | ✓ | ✓ |
| S-100 Home (adult; and the minor fixture if built) | ✓ | ✓ | ✓ | ✓ | ✓ |
| S-300 Track | ✓ | ✓ | ✓ | ✓ | |
| S-310 Log activity | ✓ | | | ✓ | ✓ |
| S-400 Fuel today (with entries + empty) | ✓ | ✓ | ✓ | ✓ | ✓ |
| S-412 Portion sheet | ✓ | ✓ | | | |
| S-500 Profile | ✓ | ✓ | | | |
| S-531 → S-534 Delete flow (each step) | ✓ | ✓ | | ✓ | ✓ |
| Any offline or error state built | ✓ | | | | |

Suggested file names: `S-400__dark_en_1.0.png`, `S-400__light_ar_1.0.png`, `S-400__light_en_ax5.png`.

## Findings

_None yet. This section is filled in after the first batch of screenshots._
