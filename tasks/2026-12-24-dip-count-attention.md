---
title: Dip, count and what needs attention
status: done
done: 2026-12-25
phase: Build
who: Unclaimed
estimate: 3
actual: 1
time: measured
order: 23
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to add the other activities to Ignus's version
branch: feature/team-dip-count-attention
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The farmer dips and counts whole groups, and sees in one place what is waiting.
contract: openDip and openCount, which save through farm/whole_group.dart, the tiles on the Work page, and one list that reads farm.attention.
acceptance: A dip of two groups names the number of cattle, leaves out who was not dipped, and never makes a slaughter date earlier. A count shows the expected number only after saving. When it is short the farmer ticks who is there and the rest is marked missing after a yes. When there are too many, the ones that don't belong are put in the group. The Work page lists checks, reminders, missing cattle, cattle without a tag and wrong counts, and the number on its button is the same.
depends: 2026-12-24-other-jobs-record
owns: stockman/lib/screens/work/work_page.dart stockman/lib/screens/work/worker_page.dart stockman/lib/screens/work/count_waiting.dart stockman/lib/screens/work/attention_list.dart stockman/lib/screens/work/work_tiles.dart stockman/lib/screens/farm/dip.dart stockman/lib/screens/farm/count.dart stockman/lib/screens/farm/group_page.dart stockman/lib/screens/farm/group_history.dart stockman/lib/screens/together/question_cards.dart stockman/test/screens/work/work_page_test.dart stockman/test/screens/work/worker_page_test.dart docs/build-log/dip-count-attention.md stockman/test/screens/farm/dip_test.dart stockman/test/screens/farm/count_test.dart stockman/test/screens/farm/group_page_test.dart
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. After trying it, Gerrit wrote: "I am not seeing the other activities in the ignus mvp, can you add those as wel".

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then [The other common jobs](../docs/plans/stages/2-field-mvp/mvp-code-design.md#the-other-common-jobs) in the code design.

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Dip and count", "What needs attention" and "Groups and camps". The words, order and forms there are what Gerrit reviewed. Its source is in `src/2-app.js` and `src/6-medicine.js`. The [common jobs](../docs/design/common-activities.md) say what each job asks and changes.

**Build.**

- The tiles on the Work page: Move a group, Dip, Count, Birth, Buy cattle and Sell cattle. A worker sees Dip, Count and Birth.
- Dip and Count on the group page.
- The list of what needs attention, five first and then all. A row only opens the animal or the group.

**Fixed.** Tag with colour wherever an animal is named, and the button repeats the tag or the number of cattle. Every button asks `may` first. Records are only written through `FarmBook`. Nothing typed is lost when saving fails.

**You decide.** How each page is built. Write down in the build log what you chose and why.

**Failure to prevent.** A count changes the herd by itself.

**Outside this task.** The vet's visit.

**Before you finish.** In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Make pictures at 360 pixels and look at them beside the design. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/dip-count-attention.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: The farmer dips whole groups at once and counts a group, from the Work page or from the page of the group. Everything that waits stands in one list on the Work page, and the number on its button is the length of that same list. To prevent: a count that changes the herd by itself. So a count is only written down. An animal is marked missing or put in another group only after its tag was ticked and the farmer said yes, and that can be undone. Not part of it: the vet's visit, answering on the animal's card, and the pages for birth, buying and selling. Proof: widget tests of a dip of two groups, a short count, one too many, a missing animal that came back, a phone that can't write, and a worker, at 320 and 360 pixels, with pictures beside the design.

Evidence: All tests that run on the computer pass with Flutter 3.32.8, one is left out because it needs a local online service. `dart format` changes nothing and `flutter analyze` is clean. `test/screens/farm/dip_test.dart`, `test/screens/farm/count_test.dart` and `test/screens/work/attention_list_test.dart` cover the acceptance at 320 and 360 pixels, with normal and larger text. Three faults put in on purpose were caught: forgetting who was not dipped, a count that marks an animal as missing by itself, and the list shown to a worker. Pictures were compared with the design. [Build log](../docs/build-log/dip-count-attention.md). Not tried on a phone.

Next: Task 24 walks a whole farm day through it.
