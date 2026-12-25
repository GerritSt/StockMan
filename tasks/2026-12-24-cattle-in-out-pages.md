---
title: Cattle in and out: birth, buy and sell
status: done
done: 2026-12-25
phase: Build
who: Unclaimed
estimate: 3
actual: 0.6
time: measured
order: 22
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to add the other activities to Ignus's version
branch: feature/team-cattle-in-out-pages
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: A calf, a purchase and a sale change the herd, and the history stays.
contract: openBirth, openBuy and openSell, each one page that saves through farm/in_and_out.dart and undoes through farm/undo.dart.
acceptance: A birth with up to three calves, alive or born dead, with a tag or without one yet, joins the group of the mother with half of each parent's breed. Cattle that were bought join with their seller. Cattle that are sold leave with their buyer, and the page shows their slaughter dates. An abattoir before that date needs a tick. Each names the number of cattle before saving and can be undone.
depends: 2026-12-24-other-jobs-record
owns: stockman/lib/screens/herd/herd_page.dart stockman/lib/screens/herd/herd_filter.dart stockman/lib/screens/herd/herd_list.dart stockman/lib/screens/herd/add_cattle.dart stockman/lib/screens/herd/typed_tag.dart stockman/lib/screens/farm/pick_cattle.dart stockman/test/screens/herd/herd_page_test.dart stockman/test/screens/herd/add_cattle_test.dart docs/build-log/cattle-in-out-pages.md stockman/lib/screens/herd/in_and_out/birth.dart stockman/lib/screens/herd/in_and_out/buy.dart stockman/lib/screens/herd/in_and_out/sell.dart stockman/test/screens/herd/in_and_out/birth_test.dart
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. After trying it, Gerrit wrote: "I am not seeing the other activities in the ignus mvp, can you add those as wel".

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then [The other common jobs](../docs/plans/stages/2-field-mvp/mvp-code-design.md#the-other-common-jobs) in the code design.

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Birth, buy and sell". The words, order and forms there are what Gerrit reviewed. Its source is in `src/2-app.js` and `src/6-medicine.js`. The [common jobs](../docs/design/common-activities.md) say what each job asks and changes.

**Build.**

- The three pages, and picking the mother.
- **Add cattle** offers Type the tags, Born here and Bought.
- The herd filter gets Needs attention and Sold or dead.

**Fixed.** Tag with colour wherever an animal is named, and the button repeats the tag or the number of cattle. Every button asks `may` first. Records are only written through `FarmBook`. Nothing typed is lost when saving fails.

**You decide.** How each page is built. Write down in the build log what you chose and why.

**Failure to prevent.** An animal is sold before its slaughter date without the farmer knowing, or a tag is used twice.

**Outside this task.** A sale or purchase inside a session.

**Before you finish.** In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Make pictures at 360 pixels and look at them beside the design. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/cattle-in-out-pages.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: claimed by worker-392d239d. A farmer can write down a birth, a purchase and a sale, each on one page, and take it back with Undo. The herd changes at once and the history stays. It must not happen that an animal goes to the abattoir before its slaughter date without the farmer ticking that they know, or that a tag is used twice, also not the tag of an animal that left. A sale or purchase inside a session is not part of it. It is done when the acceptance above is shown by tests, on a normal and a very small phone, and the pages look like the final design.

Progress: 25 December. The three pages, picking the mother, Add cattle and the filter work, with their own tests. Two other tasks open these pages, so this first part goes into the build branch early. Still to do: the build log and a last look.

Evidence: `flutter analyze` is clean, `dart format --line-length 110` changes nothing, and all 822 tests pass at fe03a91, together with seven jobs in a session. The tests in `test/screens/herd/in_and_out/` save a birth of one, three and a stillborn calf, a purchase and a sale, and undo them. They refuse a tag twice, ask again for an abattoir when another early animal is added, keep everything typed when the phone is full, and open each page 320 pixels wide with letters 1.3 times as large. Pictures at 360 pixels were laid beside the final design. Not tried on a real phone. See the [build log](../docs/build-log/cattle-in-out-pages.md).

Next: the animal's card and the Work page open these pages from their own tasks. For Gerrit and Ignus: should a heifer that calved become a cow by herself, and is 80 kg right for the warning about a calf's weight?
