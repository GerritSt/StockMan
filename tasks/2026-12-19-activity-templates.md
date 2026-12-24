---
title: Design a reusable cattle activity
status: done
done: 2026-12-19
phase: Design
who: Codex, reviewed by Gerrit
estimate: 5
actual: 0.6
review: 0.4
created: 2026-12-19
from: Gerrit wants activities to be easy to change and extend without waiting for a workbook
---

In Shape, design the phone flow from a printed list to a reviewed result. Try weighing and vaccination on the same animal with independent outcomes. Demonstrate a third activity and editing a template without changing past records. Test the reusable rules and phone interaction with synthetic data. No change to the reviewed mock-up, live records, spreadsheet format or release.

The [walkthrough](../docs/features/activities.md), [research](../docs/research/activity-templates.md) and [extension rules](../docs/architecture/activities.md) are ready to review. The [sample](../design-lab/activities/stockman-activities.html) uses invented records only. [Browser checks](https://github.com/GerritSt/StockMan/actions/runs/50470224423/job/155729371372) passed at 360 and 1100 pixels, including a custom activity, separate results, editing, corrections and reusing a session in a different order. Field timings, workbook mapping and product implementation remain open.
