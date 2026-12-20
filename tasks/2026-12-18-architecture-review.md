---
title: Review the application and data design against a farm job
status: in_progress
phase: Design
who: Codex, reviewed by Gerrit
estimate: 5
created: 2026-12-18
from: Founder request for a consolidated foundation and paired architecture drafts
---

Keep the wider design in review. The [local Activities build](2026-12-19-activity-mvp.md) has separate approval. Use the combined foundations and offline lab as the reference. Work from the job on a phone to the application boundaries, data model and reporting rules. Trace a real design example through all three. Preserve the mock-up, current product and deployment settings.

Acceptance requires a farmer-readable walkthrough, two linked designs, a worked forecast with evidence limits, explicit open decisions and a handoff. Include what remains a proposal. Physical trials are deferred. No database migration or feature implementation in this review.

## Progress

The [farm example](../docs/product/field-decisions.md), [application proposal](../docs/architecture/overview.md) and [database proposal](../docs/architecture/data-model.md) are on development. The [decision index](../docs/adr/README.md) records the business account and managed cattle scope. Implementation details remain open.

**20 December 2026.** Traced the [camp move](../docs/architecture/mvp-review.md#a-camp-move-before-weighing) through the camp loader, saved roster and local animal history. All four [register tests](../stockman/test/activity_register_test.dart) passed locally on development at `dd719a5`. A simulated change of camp and tag preserves outstanding work after restart. The table describes proposed behaviour for a real move. The farmer's choice of reusable lists remains open.

## Remaining review

- Follow an animal through the [camp move](../docs/architecture/mvp-review.md#a-camp-move-before-weighing) and the mixed-owner session. Establish which lists the farmer needs.
- Settle session writers, corrections, transfer visibility and offline access using the [four-animal example](../docs/architecture/mvp-review.md#start-at-the-crush). Trace one correction into totals and the forecast.
- Record agreed outcomes and unresolved risks in the relevant designs. Check the [transition plan](../docs/architecture/transition.md) before proposing a separate migration task.
