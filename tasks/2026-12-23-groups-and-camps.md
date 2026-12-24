---
title: Rename a group and move it to another camp
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 12
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-groups-and-camps
story: P1
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The farmer makes and renames groups and moves a whole group to another camp.
contract: Provide the page of one group. It opens from the farm page. New groups and camps are made in this task's own sheets, which the herd page opens. Change groups only through FarmBook.
acceptance: After Group 2 is renamed and moved, its cattle show the new name and camp, and older results keep their old camp. A few cattle can stay behind in another group. Two groups can share a camp. Only an empty group can be removed.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/group_page.dart stockman/lib/src/app/farm_page.dart stockman/test/group_page_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Opens [Two phones disagree](2026-12-24-two-phones-one-herd.md). Can run beside [Farm service](2026-12-24-farm-service.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Groups, camps and adding cattle", "The farm page". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- The groups on the farm page, each with its number of cattle and camp. Keep that page clean.
- One group: its cattle, new name, move to a camp, and which cattle stay behind.
- The sheets for **New group** and **New camp**. A new group does not need a camp.
- Ask `may` before showing a button, and test the page as farmer and as worker.

**Failure to prevent.** An animal whose camp differs from its group. A group is a lasting set of cattle and a camp is a place. Read [groups and camps](../docs/plans/stages/2-field-mvp/field-mvp.md#groups-and-camps).

**Outside this task.** A Groups page, dip, count and the first sorting.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
