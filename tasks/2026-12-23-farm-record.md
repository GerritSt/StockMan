---
title: Keep the farm in one record on the phone
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 1
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-record
story: P3
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: Cattle, groups, camps and sessions are kept in one place on the phone and survive a restart.
contract: Provide FarmBook, FarmState, FarmEvent and seedSampleFarm from the code design. Reuse the journal unchanged.
acceptance: Every action in the interface works, survives a reopen and leaves nothing behind when its save fails. A moved group takes its cattle along while old results keep the old camp. 1,000 events open within a second.
depends: none
owns: stockman/lib/src/farm/farm_events.dart stockman/lib/src/farm/farm_book.dart stockman/lib/src/farm/farm_state.dart stockman/lib/src/farm/sample_farm.dart stockman/test/farm_book_test.dart
---

**Not approved yet.** Wait for Gerrit's "Build it". Follow the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) and the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md).

**Failure to prevent.** A record that is lost, doubled or attached to the wrong animal. Write the rules as tests first. The invented farm has 100 cattle, 6 groups, 0017 beside 17, a few cattle without a group and one earlier weighing.

**Outside this task.** Screens, the other jobs, loading files and sharing.
