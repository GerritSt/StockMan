---
title: Check what is typed, find disagreements and sum up a session
status: todo
phase: Build
who: Unclaimed
estimate: 5
order: 8
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-answers
story: P2
design: docs/architecture/farm-record.md
outcome: The app warns when something looks wrong, sees when two phones disagree, and sums up a session once for every output.
contract: Provide checksFor, openQuestions and SessionReport.of from the code design. Read FarmState only. Save and change nothing.
acceptance: Every limit of the unusual weight and every other check is tested on both sides of its limit. The three questions appear in both orders of reconnecting, and never when one phone knew of the other. A report of the known answers holds every weight, dose, skip and correction.
depends: 2026-12-23-farm-record
owns: stockman/lib/src/farm/checks.dart stockman/lib/src/farm/questions.dart stockman/lib/src/farm/session_report.dart stockman/test/farm_checks_test.dart stockman/test/farm_questions_test.dart stockman/test/session_report_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md). Opens [Correct and finish](2026-12-23-correct-and-finish.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md). Can run beside [Look and pages](2026-12-23-look-and-pages.md), [Farm service](2026-12-24-farm-service.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Profiles and joining](2026-12-24-profiles-and-joining.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Nothing to draw here. The rules are in the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md#interfaces) and [when two phones disagree](../docs/architecture/sharing.md#when-two-phones-disagree).

**Build.**

- The checks, with all limits together in one place. Gerrit agreed to the limits for an unusual weight, so use them as written. Test the unusual weight with nine and with ten animals weighed before it.
- The three questions. Bring over every case about disagreeing from the [model](../design-lab/farm-record/model.mjs), except phones that link directly.
- The session report, compared with the [known answers](../docs/design/brief.md#known-answers-for-one-rehearsal).

**Failure to prevent.** A wrong value that passes quietly, or a question that nobody needed to answer.

**Outside this task.** Screens, files and saving.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
