---
title: Review the application and data design against a farm job
status: in_progress
phase: Design
who: Codex, reviewed by Gerrit
estimate: 5
actual: 1
review: 0.5
created: 2026-12-18
from: Founder request for a consolidated foundation and paired architecture drafts
---

Keep the wider design in review. The [local Activities build](2026-12-19-activity-mvp.md) has separate approval. Use the combined foundations and offline lab as the reference. Work from the job on a phone to the application boundaries, data model and reporting rules. Trace a real design example through all three. Preserve the mock-up, current product and deployment settings.

Acceptance requires a farmer-readable walkthrough, two linked designs, a worked forecast with evidence limits, explicit open decisions and a handoff. Include what remains a proposal. Physical trials are deferred. No database migration or feature implementation in this review.

## Progress

The [farm example](../docs/product/field-decisions.md), [application proposal](../docs/architecture/overview.md) and [database proposal](../docs/architecture/data-model.md) are on development. The [decision index](../docs/adr/README.md) records the business account and managed cattle scope. Implementation details remain open.

**20 December 2026.** Traced the [camp move](../docs/architecture/mvp-review.md#a-camp-move-before-weighing) through the camp loader, saved roster and local animal history. All four [register tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/activity_register_test.dart) passed locally on development at `dd719a5`. A simulated change of camp and tag preserves outstanding work after restart. The table describes proposed behaviour for a real move.

**20 December 2026, design review.** Gerrit chose [group movements](../docs/adr/0004-group-movements.md) and [family trees](../docs/adr/0005-cattle-parentage.md). Updated the phone and data drafts, transition checks and [worked examples](../docs/architecture/mvp-review.md#a-camp-move-before-weighing). Review one group per animal, one camp per group, parent confirmation and access as proposed rules. The existing Flutter tests cover only the legacy client. No movement or pedigree implementation is included.

**20 December 2026, shared work.** Gerrit chose numbered groups and concurrent recording in a joinable session containing one or more activities. [Decision 0006](../docs/adr/0006-shared-activity-sessions.md) records the scope. The [two-phone example](../docs/features/activities.md#one-session-on-two-phones) and [technical design](../docs/architecture/activities.md) propose four input formats, offline preparation and reconciliation. Multi-device joins and conflict handling still need implementation and device tests.

**20 December 2026, joining and formats.** [Decision 0007](../docs/adr/0007-online-joining.md) confirms online joining, offline continuation and four starting input formats that can evolve during implementation. Moved [offline joining](../docs/plans/nice-to-haves.md) to later ideas. Added review cases for a failed join, a partial download and an offline restart.

**21 December 2026.** Gerrit chose [one recorder at a time](../docs/adr/0008-single-recorder.md) across all jobs in a session. Moved simultaneous recording to [nice-to-haves](../docs/plans/nice-to-haves.md). The existing local journal already belongs to one user.

**21 December 2026, error prevention.** Review [prevention options](../docs/research/recording-errors.md) before deciding correction rights. The photo idea is a candidate. No image requirement, threshold or implementation has been approved.

**21 December 2026, verification settings.** Gerrit chose a default per activity and an owner setting that applies to everyone on that farm. Individual exceptions are deferred. Compare [verification methods in development order](../docs/features/verification.md) by likely benefit, time and difficulty. See [0009](../docs/adr/0009-farm-verification.md). The methods and proposed defaults still need review.

## Remaining review

- Walk through a wrong tag, a plausible mistyped weight, an accidental confirmation and a batch change. Decide which should stop entry, warn or allow a pending record.

- Rehearse [one recorder with two jobs](../docs/architecture/mvp-review.md#one-recorder-two-jobs) and check the owner reports.
- Settle corrections, transfer visibility and offline access using the [four-animal example](../docs/architecture/mvp-review.md#start-at-the-crush). Trace one correction into totals and the forecast.
- Record agreed outcomes and unresolved risks in the relevant designs. Check the [transition plan](../docs/architecture/transition.md) before proposing a separate migration task.
