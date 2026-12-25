---
title: All jobs on one farm day
status: done
done: 2026-12-25
phase: Build
who: Unclaimed
estimate: 3
actual: 1
time: measured
order: 24
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to add the other activities to Ignus's version
branch: feature/team-all-jobs-day
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: One farm day with all seventeen jobs works from beginning to end, also between two phones.
contract: Bring the parts together. Repair what does not fit. Say how to try it.
acceptance: One test does all seventeen jobs on one day, closes the app and finds everything back. Two phones that did some of them without signal end the same. Every new page fits 320 to 412 pixels with larger text. The guide for the phone walk has the new jobs.
depends: 2026-12-24-session-jobs 2026-12-24-animal-jobs 2026-12-24-cattle-in-out-pages 2026-12-24-dip-count-attention
owns: stockman/test/all_jobs_day_test.dart stockman/test/two_phones_day_test.dart stockman/test/farm/old_farms_test.dart stockman/lib/farm/sample_farm.dart stockman/README.md docs/build-log/all-jobs-day.md stockman/test/old_farms/v2.jsonl
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. After trying it, Gerrit wrote: "I am not seeing the other activities in the ignus mvp, can you add those as wel".

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then [The other common jobs](../docs/plans/stages/2-field-mvp/mvp-code-design.md#the-other-common-jobs) in the code design.

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through every step. The words, order and forms there are what Gerrit reviewed. Its source is in `src/2-app.js` and `src/6-medicine.js`. The [common jobs](../docs/design/common-activities.md) say what each job asks and changes.

**Build.**

- A test of one whole day, and one with two phones.
- An example farm file with every new kind of record in `stockman/test/old_farms/`.
- A few earlier treatments, births and checks on the sample farm, so that a new user sees them.
- The steps for trying it on a phone.

**Fixed.** Tag with colour wherever an animal is named, and the button repeats the tag or the number of cattle. Every button asks `may` first. Records are only written through `FarmBook`. Nothing typed is lost when saving fails.

**You decide.** How each page is built. Write down in the build log what you chose and why.

**Failure to prevent.** Parts that each work alone and not together.

**Outside this task.** New ideas. They go under Next.

**Before you finish.** In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Make pictures at 360 pixels and look at them beside the design. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/all-jobs-day.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: The jobs were built by four builders at the same time. The farmer uses them together on one day, and so do two people. The failure to prevent is parts that each work alone and not together. New ideas are not part of it. It is accepted when one test does all seventeen jobs on the real pages, closes the app and finds everything once, and when two phones without signal end the same.

Evidence: `test/all_jobs_day_test.dart` does all seventeen jobs on the real pages, at 360 pixels and at 320 pixels with letters 1.3 times as large. The app is closed in the middle and at the end. `test/two_phones_day_test.dart` has two people who treat, dip, retag and lose the same cattle without signal. `farm_book_test.dart` plays 100 random stories with every action on two phones, and now also compares what waits and who left. `every_page_test.dart` opens the new pages for each profile on four sizes of phone. The sample farm has a birth, a sale, a treatment and pregnancy checks. All tests that run on the computer pass, one is left out because it needs a local online service. `dart format` changes nothing and `flutter analyze` is clean. [Build log](../docs/build-log/all-jobs-day.md).

Next: Make a file for the phones from this copy, and test it. The steps for a phone are in the test of 2 January on development.
