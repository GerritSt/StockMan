---
title: Build one working slice through every layer
status: done
done: 2026-12-24
actual: 0.5
phase: Build
who: Unclaimed
estimate: 5
order: 3
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-first-slice
story: P3
design: docs/architecture/farm-record.md
outcome: One small thing works from the screen to the phone file and out to Excel, so every later task has an example to follow.
contract: Lay down the names of the code design in working code: the record, the farm, the farm book, the jobs, storage, the way in to every screen and a test that guards the layers.
acceptance: Pick 0017, weigh 348.5 kg, close and reopen the app, and the weight is there once. The session comes out as an Excel file. A test opens every screen through its way in. The layer test fails when farm/ uses Flutter.
depends: 2026-12-24-clear-old-app
owns: stockman/lib/main.dart stockman/lib/storage/farm_files.dart stockman/lib/storage/shared_file.dart stockman/lib/account/account.dart stockman/lib/sharing/farm_service.dart stockman/lib/sharing/farm_sharing.dart stockman/lib/output/session_excel.dart stockman/lib/farm/record.dart stockman/lib/farm/record_store.dart stockman/lib/farm/farm.dart stockman/lib/farm/farm_book.dart stockman/lib/farm/problems.dart stockman/lib/farm/cattle.dart stockman/lib/farm/groups.dart stockman/lib/farm/people.dart stockman/lib/farm/sessions.dart stockman/lib/farm/checks.dart stockman/lib/farm/questions.dart stockman/lib/farm/session_report.dart stockman/lib/farm/sample_farm.dart stockman/lib/farm/jobs/job.dart stockman/lib/farm/jobs/weigh.dart stockman/lib/farm/jobs/vaccinate.dart stockman/lib/farm/jobs/all_jobs.dart stockman/lib/screens/app.dart stockman/lib/screens/farm_scope.dart stockman/lib/screens/look/look.dart stockman/lib/screens/look/plain_page.dart stockman/lib/screens/look/ear_tag.dart stockman/lib/screens/look/header.dart stockman/lib/screens/look/popup.dart stockman/lib/screens/words/problem_words.dart stockman/lib/screens/words/job_words.dart stockman/lib/screens/words/check_words.dart stockman/lib/screens/farm/farm_page.dart stockman/lib/screens/farm/group_page.dart stockman/lib/screens/herd/herd_page.dart stockman/lib/screens/herd/animal_card.dart stockman/lib/screens/herd/add_cattle.dart stockman/lib/screens/herd/sort_cattle.dart stockman/lib/screens/work/work_page.dart stockman/lib/screens/work/new_session.dart stockman/lib/screens/work/pick_bottle.dart stockman/lib/screens/work/session_page.dart stockman/lib/screens/work/record_popup.dart stockman/lib/screens/work/finish_session.dart stockman/lib/screens/work/session_files.dart stockman/lib/screens/work/take_over_bar.dart stockman/lib/screens/people/profile_page.dart stockman/lib/screens/people/people_page.dart stockman/lib/screens/people/join_farm.dart stockman/lib/screens/start/start_page.dart stockman/lib/screens/start/account_pages.dart stockman/lib/screens/start/first_minutes.dart stockman/lib/screens/together/signal_sign.dart stockman/lib/screens/together/what_changed.dart stockman/lib/screens/together/question_cards.dart stockman/test/layers_test.dart stockman/test/first_slice_test.dart stockman/test/farm/farm_book_test.dart stockman/test/storage/farm_files_test.dart stockman/test/stand_ins.dart stockman/test/pictures.dart docs/build-log/first-slice.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Clear out the old app](2026-12-24-clear-old-app.md). Opens [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Can run beside [Farm service](2026-12-24-farm-service.md).

**Look at.** The [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) for the names of things. The look itself comes in [its own task](2026-12-23-look-and-pages.md).

**What you get.** The phone file and the Excel writer, and a [trial of the records](../design-lab/lasting-code/README.md).

**Build.**

- The record with its changes, the farm worked out from them, and the farm book that saves.
- The job weigh as one file, and vaccinate beside it as far as its shape goes.
- `FarmScope`, one way in to every screen, and a plain page behind each that is not built yet.
- The interfaces for the account, the online service and sharing, each with a stand-in for tests.
- The test that guards the layers.

**Fixed.** The shape of a record and the list of changes. They are on the farmer's phone for good.

**You decide.** Everything inside the files, written so that others can copy the way it is done. Write down in the build log what you chose and why.

**Failure to prevent.** Several agents who each invent their own way to do the same thing.

**Outside this task.** The final look, other actions, checks and sharing itself.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/first-slice.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: Other agents will copy this code, so its shape matters more than its reach. One weight goes from the popup through the farm book into the file and out to Excel, and every screen has its way in. The failure to prevent is several ways of doing the same thing, and a record that can't be read in later years. Proof: the whole path on real files with a restart, and a test that guards the layers.

Evidence: Flutter 3.32.8, `flutter analyze` clean, 28 tests pass. Three faults put in on purpose were caught: a correction in the wrong place, a failed save reported as saved, and a second weight for the same animal. Pictures at 360 pixels are in the build log. No phone was used.

Next: farm-record and look-and-pages can start, side by side.
