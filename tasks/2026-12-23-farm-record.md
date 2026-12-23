---
title: Keep the farm in one record on the phone
status: todo
phase: Build
who: Unclaimed
estimate: 6
order: 1
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-record
story: P3
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: Cattle, groups, camps, people and sessions are kept in one place on the phone and survive a restart.
contract: Provide FarmBook, FarmState, FarmEvent, roles, SessionReport and seedSampleFarm from the code design. Reuse journal.dart unchanged.
acceptance: Every action in the interface works, survives a reopen and leaves nothing behind when its save fails. Each role can do only what the table allows. 1,000 events open within a second.
depends: none
owns: stockman/lib/src/farm/farm_events.dart stockman/lib/src/farm/farm_book.dart stockman/lib/src/farm/farm_state.dart stockman/lib/src/farm/roles.dart stockman/lib/src/farm/session_report.dart stockman/lib/src/farm/sample_farm.dart stockman/test/farm_book_test.dart stockman/test/farm_roles_test.dart stockman/pubspec.yaml stockman/pubspec.lock
---

**Draft.** Final after Gerrit has reviewed the design and said "Build it". Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** The [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md) shows the style and flow of the app.

**Not drawn yet:** roles. The link to that design is added here after Gerrit's review. Do not start without it.

**Build.**

- The events, book, state, roles and report exactly as named under Interfaces in the code design.
- The packages `crypto`, `pdf` and `printing` at the versions the code design names. Build the Android Demo once with them before going on.
- An invented farm with 100 cattle in 6 groups and camps, 0017 beside 17, 5 cattle without a group, and one earlier weighing. No real names or records.
- A test for every action: done, reopened from the file, and with a failing save.
- A test where Group 2 moves from Hill to Valley. A result from before the move still says Hill.
- A test of every role against every action in the [roles table](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#sign-in-and-roles).

**Failure to prevent.** A record that is lost, doubled or attached to the wrong animal.

**Outside this task.** Screens, the files themselves, the other 15 jobs, loading lists and sharing.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
