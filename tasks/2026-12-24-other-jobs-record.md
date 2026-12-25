---
title: The farm remembers the other common jobs
status: done
done: 2026-12-25
actual: 0.5
time: measured
phase: Build
who: Unclaimed
estimate: 4
order: 19
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to add the other activities to Ignus's version
branch: feature/team-other-jobs-record
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: Everything about the other fifteen jobs can be saved, undone and told back, before any screen exists.
contract: farm/ and the words, as The other common jobs in the code design says. The shared parts of a form and the undo bar.
acceptance: Each new job can be saved, taken back and read again after closing the app. An older farm file still opens. The history of an animal and the news name each job. Rules of the code design are each proved by a test.
depends: 2026-12-23-app-for-ignus
owns: stockman/lib/screens/look/form_rows.dart stockman/lib/screens/look/undo_bar.dart stockman/lib/screens/herd/animal_history.dart stockman/lib/screens/work/work_done_row.dart docs/build-log/other-jobs-record.md stockman/lib/farm/treatment.dart stockman/lib/farm/attention.dart stockman/lib/farm/in_and_out.dart stockman/lib/farm/whole_group.dart stockman/lib/farm/undo.dart stockman/lib/farm/jobs/dose.dart stockman/lib/farm/jobs/ear_tag.dart stockman/lib/farm/jobs/condition.dart stockman/lib/farm/jobs/pregnancy.dart stockman/lib/farm/jobs/inspect.dart stockman/lib/farm/jobs/deworm.dart stockman/lib/farm/jobs/job.dart stockman/lib/farm/jobs/all_jobs.dart stockman/lib/farm/jobs/vaccinate.dart stockman/lib/farm/record.dart stockman/lib/farm/cattle.dart stockman/lib/farm/sessions.dart stockman/lib/farm/session_report.dart stockman/lib/farm/checks.dart stockman/lib/farm/medicine.dart stockman/lib/farm/work_done.dart stockman/lib/farm/first_jobs.dart stockman/lib/screens/words/event_words.dart stockman/test/farm/jobs_test.dart stockman/test/farm/treatment_test.dart
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. After trying it, Gerrit wrote: "I am not seeing the other activities in the ignus mvp, can you add those as wel".

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then [The other common jobs](../docs/plans/stages/2-field-mvp/mvp-code-design.md#the-other-common-jobs) in the code design.

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Record in a session", "One animal, any time", "Birth, buy and sell", "Dip and count" and "What needs attention". The words, order and forms there are what Gerrit reviewed. Its source is in `src/2-app.js` and `src/6-medicine.js`. The [common jobs](../docs/design/common-activities.md) say what each job asks and changes.

**Build.**

- The five new jobs in `farm/jobs/`, with `Dose` as the parent of both bottle jobs.
- `treatment.dart`, `attention.dart`, `in_and_out.dart`, `whole_group.dart` and `undo.dart` in `farm/`, each with its questions and its actions.
- The words for the history, the news and the work that was done.
- `look/form_rows.dart` and `look/undo_bar.dart`, so that every new page looks and works the same.

**Fixed.** Tag with colour wherever an animal is named, and the button repeats the tag or the number of cattle. Every button asks `may` first. Records are only written through `FarmBook`. Nothing typed is lost when saving fails.

**You decide.** How each page is built. Write down in the build log what you chose and why.

**Failure to prevent.** Two histories mix, or something that was undone still counts.

**Outside this task.** Pages. Tasks 20 to 23 make them.

**Before you finish.** In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Make pictures at 360 pixels and look at them beside the design. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/other-jobs-record.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: The farmer can later record fifteen more jobs. This part makes sure that the farm remembers each of them, before any page exists. The failure to prevent is that something counts that was undone, or lands on another animal. Pages are not part of it. It is accepted when each job can be saved, taken back and read after reopening, an older farm file still opens, and the history and the news name each job.

Evidence: All tests that run on the computer pass with Flutter 3.32.8, one is left out because it needs a local online service. `dart format` changes nothing and `flutter analyze` is clean. `test/farm/jobs_test.dart`, `treatment_test.dart`, `in_and_out_test.dart` and `whole_group_test.dart` prove the rules of the code design. `farm_book_test.dart` tries each new action with a full phone and with each profile. `test/old_farms/v1.jsonl` is unchanged and still opens. `v2.jsonl` has one of each new record. [Build log](../docs/build-log/other-jobs-record.md).

Next: Tasks 20 to 23 make the pages. They can be built at the same time. For a form use `look/form_rows.dart`, and after saving `look/undo_bar.dart` with `book.undo(record)`.
