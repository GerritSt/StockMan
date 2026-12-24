---
title: Find one animal and review its local activity history
status: in_progress
phase: Build
who: Codex, reviewed by Gerrit
estimate: 5
actual: 1
review: 0.2
created: 2026-12-19
from: Continue the cattle MVP while reviewing the database and application boundaries
---

Give the operator a searchable camp list and individual activity card, accessible during capture. Show the effective weight, skipped work, vaccine details and earlier corrections after reopening the local journal. Preserve stable identity across tag and camp changes within the same farm. Keep farm boundaries, distinguish live lists from historical snapshots and never infer a vaccination from a selected job.

Test same-tag animals, cross-farm scope, corrected and skipped readings, offline recovery and a small screen. Keep the journal and backend unchanged. Record the database decisions that would change the next step.

The [walkthrough](../docs/features/activity-mvp.md#look-up-an-animal) covers the two entry points. Both Flutter bundles built locally. The first widget run exposed a retry callback returning a future, an off-screen template control and a test counting the search field as a third animal. The updated suite exercises the corrected retry, scopes the tag count to results and scrolls to the control. Review the [database questions](../docs/architecture/mvp-review.md) before implementing shared writes. Physical phone checks remain open.
