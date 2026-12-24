---
title: Rename a group and move it to another camp
status: done
done: 2026-12-24
actual: 0.7
phase: Build
who: Unclaimed
estimate: 3
order: 13
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-groups-and-camps
story: P1
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The farmer makes and renames groups and moves a whole group to another camp.
contract: Fill the page of one group and the sheets for a new group and a new camp. Show the groups on the farm page. Change groups only through FarmBook.
acceptance: After Group 2 is renamed and moved, its cattle show the new name and camp, and older results keep their old camp. A few cattle can stay behind in another group. Two groups can share a camp. Only an empty group can be removed.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/screens/farm/group_page.dart stockman/lib/screens/farm/farm_page.dart stockman/test/screens/farm/group_page_test.dart stockman/test/screens/farm/farm_page_test.dart docs/build-log/groups-and-camps.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Opens [Two phones disagree](2026-12-24-two-phones-one-herd.md). Can run beside [Farm service](2026-12-24-farm-service.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Groups, camps and adding cattle", "The farm page". That page wins over older design rounds. What it marks as later stays out.

**What you get.** The group and camp actions, and the plain farm page.

**Build.**

- The groups on the farm page, each with its number of cattle and camp. Keep that page clean.
- One group: its cattle, new name, move to a camp, and which cattle stay behind.
- The sheets for **New group** and **New camp**. A new group does not need a camp.

**Fixed.** A group is a lasting set of cattle and a camp is a place. Read [groups and camps](../docs/plans/stages/2-field-mvp/field-mvp.md#groups-and-camps). Every button asks `may` first. The page is tested as farmer and as worker.

**You decide.** How the pages are built. Write down in the build log what you chose and why.

**Failure to prevent.** An animal whose camp differs from its group.

**Outside this task.** A Groups page, dip, count and the first sorting.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/groups-and-camps.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: (groups-2b86e5a0) The farmer opens a group on the farm page and sees its cattle, its camp and what was done with it. From there the whole group moves to another camp, gets a new name, or goes away when it is empty. New group and New camp are sheets. It all stays inside `screens/farm/` and only calls what `farm/groups.dart` already offers, so no saved record changes shape. To prevent: an animal whose camp differs from its group. So no screen ever asks for the camp of an animal, and those that stay behind get their other group in the same save as the move. Proof: widget tests that rename and move Group 2 and look at the page, an old weight and the herd list, as farmer and as worker, at 320 and 360 pixels, with pictures beside the design.
Evidence: `flutter analyze` is clean, `dart format` changes nothing and 364 tests pass with Flutter 3.32.8; the one that needs a local Supabase is skipped. 34 are in test/screens/farm: Group 2 renamed and moved, an old weight that keeps its camp, cattle that stay behind, two groups in one camp, a save that fails, removing only an empty group, a session with the group ticked, farmer and worker, and 320 pixels with letters 1.3 times as large. Three faults put in on purpose were all caught. docs/build-log/pictures/groups-and-camps-beside-design.png compares the app with the design. Time worked is about 0.7 hours. Not tried: a phone.
Next: `pickCattle` and `askNewGroup` in screens/farm are ready for sorting cattle. openAddCattle is called with the group. For two-phones-one-herd: group_page.dart, farm_page.dart and move_group.dart show one camp while two are in question, and group_history.dart says "Update the app to see this" for a kind it does not know, so the answer to a disagreement needs its own words there. The design keeps Farm, Work and Herd at the bottom of a group's page; the app opens it as a page of its own without them. Renaming or removing a camp has no screen, and a new group for those that stay behind says "since today". One placeholder check in test/screens/herd/herd_page_test.dart now expects the real New camp sheet, allowed by the coordinator.
