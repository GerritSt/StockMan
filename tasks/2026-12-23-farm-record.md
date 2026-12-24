---
title: Keep the farm in one record on the phone
status: todo
phase: Build
who: Unclaimed
estimate: 7
order: 2
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-record
story: P3
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: Cattle, groups, camps, products, people and sessions are kept in one place on the phone and survive a restart.
contract: Fill FarmBook, FarmState, FarmEvent, PhoneStore, Breed, the profile rules and seedSampleFarm from the code design. Reuse journal.dart unchanged.
acceptance: Every action in the interface works, survives a reopen and leaves nothing behind when its save fails. Every record names the farm and person. 1,000 events open within a second.
depends: 2026-12-24-farm-frame
owns: stockman/lib/src/farm/farm_events.dart stockman/lib/src/farm/farm_book.dart stockman/lib/src/farm/farm_state.dart stockman/lib/src/farm/breed.dart stockman/lib/src/farm/profile.dart stockman/lib/src/farm/sample_farm.dart stockman/lib/src/store/phone_store.dart stockman/test/farm_book_test.dart stockman/test/farm_breed_test.dart stockman/test/phone_store_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Frame](2026-12-24-farm-frame.md). Opens [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md). Can run beside [Look and pages](2026-12-23-look-and-pages.md), [Farm service](2026-12-24-farm-service.md), [Excel, Word and print](2026-12-23-session-files.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Nothing to draw here. The [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) shows how the records are used.

**Build.**

- The events, storage, book, state, breed and profile rules exactly as named under Interfaces in the code design. Read [how StockMan is built](../docs/architecture/farm-record.md) for the reasons.
- A sample farm with 100 made-up cattle in 6 groups and camps, 0017 beside 17, 5 cattle without a group, two earlier weighings, one vaccine used before and pure, mixed and unknown breeds. No real names or records.
- A test for every action: done, reopened from the file, and with a failing save. Also with the last line cut off, and with a record from a newer version.
- A test where Group 2 moves from Hill to Valley. A result from before the move still says Hill.
- Tests for breeds: eighths that make one whole, a part that is not known, no breed against "not sure", and a calf of two mixed parents.
- A test that two farms on one phone never share a record.
- Receiving records from another phone, in the order of the service, and the effect of an answered question. Use the [model](../design-lab/farm-record/model.mjs) as a guide.
- A test of every profile against every action in the [profiles table](../docs/architecture/sharing.md#profiles).

**Failure to prevent.** A record that is lost, doubled or attached to the wrong animal.

**Outside this task.** Screens, the files themselves, the checks, finding disagreements and the session report, which are [a task of their own](2026-12-24-farm-answers.md), the other 15 jobs, loading lists, and sending or fetching records.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
