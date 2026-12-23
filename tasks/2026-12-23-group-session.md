---
title: Weigh and vaccinate groups in one session
status: todo
phase: Build
who: Unclaimed
estimate: 6
order: 6
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-group-session
story: P2
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: A session starts from groups and records a weight and a dose for each animal.
contract: Provide session setup, the session table and the record popup. Fill the work page with open sessions.
acceptance: The bottle is compared before the start. Save names 348.5 kg and 0017. Two fast taps save one weight and no dose at 320, 360, 390 and 412 pixels, also with text enlarged 1.3 times. An unusual weight must be typed again. Reopening the app continues the session.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/session_setup.dart stockman/lib/src/app/session_page.dart stockman/lib/src/app/record_popup.dart stockman/lib/src/app/work_page.dart stockman/test/session_page_test.dart
---

**Draft.** Final after Gerrit has reviewed the design and said "Build it". Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** Open the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md) and its `index.html` in a browser. Go through parts 2 and 3.

**Build.**

- Setup on one page: groups, jobs, and the bottle with product, batch and expiry.
- The session table with the tag column fixed and one column per job.
- The popup for one animal with the number pad. Accept a comma or a point.
- The dose in its own sheet with tag, product and batch.
- A test that taps the Save position several times and counts one weight and no dose.

**Failure to prevent.** A dose recorded by accident, or a value saved to the next animal.

**Outside this task.** Corrections, skips, finishing and the other five jobs. Do not show those jobs.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
