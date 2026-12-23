---
title: Rename a group and move it to another camp
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 4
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

**Not approved yet.** Wait for Gerrit's "Build it". Follow the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) and the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md).

Follow [groups and camps](../docs/plans/stages/2-field-mvp/field-mvp.md#groups-and-camps).

**Failure to prevent.** An animal whose camp differs from its group.

**Outside this task.** Dip, count and the first sorting.
