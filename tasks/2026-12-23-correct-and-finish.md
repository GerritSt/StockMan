---
title: Skip, correct and finish a session
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 13
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-correct-and-finish
story: P4
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: A mistake is corrected with a reason, and a session finishes with nothing hidden.
contract: Add skip, correct, unknown tag, discard and finish to the session. Show SessionFiles after finishing.
acceptance: A correction keeps the old value and reason. A dose ticked by mistake goes back to not given and is not counted. Finishing names what is left and skips it with one reason. A tag under Check and finish opens that animal. An unknown tag can be added to the session.
depends: 2026-12-23-group-session 2026-12-24-farm-answers 2026-12-23-session-files 2026-12-23-add-by-tag
owns: stockman/lib/src/app/session_finish.dart stockman/lib/src/app/session_page.dart stockman/lib/src/app/record_popup.dart stockman/test/session_finish_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [A session](2026-12-23-group-session.md), [Checks and report](2026-12-24-farm-answers.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md). Opens [Take over a session](2026-12-24-take-over.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Skip, correct and finish", "Finish with cattle not done", "A dose ticked by mistake", "A tag that is not in the herd". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- Skip and correct inside the popup, with listed reasons and a free one.
- Finish with the count per job, one reason for what is left, then Excel, Word and print.
- Days no slaughter count from the dose, and disappear again when the dose is taken back.
- Discard an open session, with a reason. Its records stay in history as discarded.
- An unknown tag found during a session, added through the page from [adding by tag](2026-12-23-add-by-tag.md).
- One test of a whole session with the real [checks and report](2026-12-24-farm-answers.md).
- A test that corrects a weight twice and still shows both older values.

**Failure to prevent.** A finished session that hides unfinished work.

**Outside this task.** Changing the jobs of an open session.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
