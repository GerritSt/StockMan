---
title: Rename a group and move it to another camp
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 5
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-groups-and-camps
story: P1
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: The farmer makes and renames groups and moves a whole group to another camp.
contract: Fill the groups page and provide the page of one group. Change groups only through FarmBook.
acceptance: After Group 2 is renamed and moved, its cattle show the new name and camp, and older results keep their old camp. A few cattle can stay behind in another group. Two groups can share a camp.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/groups_page.dart stockman/lib/src/app/group_page.dart stockman/test/groups_page_test.dart
---

**Draft.** Final after Gerrit has reviewed the design and said "Build it". Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** Open the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md) and its `index.html` in a browser. Go through part 8.

**Build.**

- The groups list with number of cattle and camp.
- One group: its cattle, new name, move to a camp, and which cattle stay behind.
- Making a group and a camp.
- Leave out what the signed-in role may not do.

**Failure to prevent.** An animal whose camp differs from its group. A group is a lasting set of cattle and a camp is a place. Read [groups and camps](../docs/plans/stages/2-field-mvp/field-mvp.md#groups-and-camps).

**Outside this task.** Dip, count and the first sorting.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
