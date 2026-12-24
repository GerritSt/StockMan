---
title: Weigh and vaccinate groups in one session
status: todo
phase: Build
who: Unclaimed
estimate: 7
order: 5
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-group-session
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: A session starts from groups and records a weight and a dose for each animal.
contract: Provide session setup, products, the session table and the record popup. Fill the work page with open sessions.
acceptance: The bottle is compared before the start. Save names 348.5 kg and 0017. Two fast taps save one weight and no dose at 320, 360, 390 and 412 pixels, also with text enlarged 1.3 times. A weight far from expected must be typed again. Reopening the app continues the session.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/session_setup.dart stockman/lib/src/app/products.dart stockman/lib/src/app/session_page.dart stockman/lib/src/app/record_popup.dart stockman/lib/src/app/work_page.dart stockman/test/session_page_test.dart stockman/test/products_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Opens [Correct and finish](2026-12-23-correct-and-finish.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Start a session", "Record in a session", "The order of the list", "An unusual weight", "Medicine used before", "Checks that fit the animal". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- Setup on one page: groups, jobs and the bottle.
- The list of vaccines used before. A new one asks its name, the dose on the label, the youngest age and the days no slaughter, where 0 is typed when the label has none. A new bottle asks only batch and expiry.
- The session table with the tag column fixed, one column per job, listed by tag, and **To do** that hides those that are done.
- The popup for one animal with the number pad. Accept a comma or a point.
- The dose in its own sheet with tag, product and batch. A dose by weight shows the weight and its date, and is offered as a button.
- Whatever `checksFor` returns, each as one short line with its reason. The [checks](2026-12-24-farm-answers.md) are built at the same time, so test with invented ones. Do not write a check inside a screen.
- On Work, the places for `WhatChanged` and `QuestionCards`, which stay empty for now.
- Ask `may` before showing a button, and test the page as farmer and as worker.
- A test that taps the Save position several times and counts one weight and no dose.

**Failure to prevent.** A dose recorded by accident, or a value saved to the next animal.

**Outside this task.** Corrections, skips, finishing and the other jobs. Do not show those jobs.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
