---
title: Build the first local Flutter activity session
status: done
done: 2026-12-19
phase: Build
who: Codex, reviewed by Gerrit
estimate: 10
actual: 2
review: 0.5
created: 2026-12-19
from: Gerrit authorised foundational MVP work while the page review is deferred
---

Deliver one testable phone workflow. Choose a farm and camp, confirm a selection, weigh and record independent job results, pause, recover local records and review corrections. Support reusable activity definitions. Keep data local to the signed-in user, show that it is unsynced, and provide a separate synthetic entry point for review. Preserve the existing preview and live schema. Capture scheduling, AI and other optional work in a separate note.

Check identity boundaries, local recovery and failed writes, duplicate actions, progress and corrections, a small-screen widget journey and the Flutter build. Narrow MVP authorisation does not approve a production migration, release, full architecture or any change to main.

[Review guide](../docs/features/activity-mvp.md) · [Device store](../docs/architecture/activities.md) · [Later work](../docs/plans/nice-to-haves.md).

The [first client checks](https://github.com/GerritSt/StockMan/actions/runs/50498433845) passed analysis with informational lints, 25 tests, a debug bundle, hub and design checks. The branch is merged into [development](https://github.com/GerritSt/StockMan/tree/development). This milestone ends with one-device capture and separate worksheet export. It leaves real phone testing, existing Excel formats, access policy, backup and shared writes unverified.

The [workbook check](https://github.com/GerritSt/StockMan/actions/runs/50499076181) verified the exported sample through an independent XLSX reader. It includes four synthetic tags, two activities and a correction. The final widget suite also exercises creating a template from the Activities tab.
