---
title: Keep the whole farm in one record on the phone
status: done
done: 2026-12-24
phase: Build
who: Unclaimed
estimate: 7
actual: 0.4
order: 4
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-record
story: P3
design: docs/architecture/farm-record.md
outcome: Cattle, groups, camps, products, people and sessions are kept in one place on the phone and survive a restart.
contract: Provide every action and question about cattle, groups, camps, people, medicine and sessions on FarmBook and Farm, in the subject files the slice made.
acceptance: Every action works, survives a reopen and leaves nothing behind when its save fails. Every record names the farm and person. 1,000 records open within a second. A record of an unknown kind is kept and its changes count.
depends: 2026-12-24-first-slice
owns: stockman/lib/farm/record.dart stockman/lib/farm/farm.dart stockman/lib/farm/farm_book.dart stockman/lib/farm/problems.dart stockman/lib/farm/cattle.dart stockman/lib/farm/breed.dart stockman/lib/farm/groups.dart stockman/lib/farm/people.dart stockman/lib/farm/medicine.dart stockman/lib/farm/sessions.dart stockman/lib/farm/sample_farm.dart stockman/lib/farm/jobs/job.dart stockman/lib/farm/jobs/weigh.dart stockman/lib/farm/jobs/vaccinate.dart stockman/lib/farm/jobs/all_jobs.dart stockman/lib/storage/farm_files.dart stockman/lib/screens/words/problem_words.dart stockman/test/farm/farm_test.dart stockman/test/farm/farm_book_test.dart stockman/test/farm/cattle_test.dart stockman/test/farm/breed_test.dart stockman/test/farm/groups_test.dart stockman/test/farm/people_test.dart stockman/test/farm/medicine_test.dart stockman/test/farm/sessions_test.dart stockman/test/farm/sample_farm_test.dart stockman/test/farm/old_farms_test.dart stockman/test/storage/farm_files_test.dart stockman/test/old_farms/v1.jsonl docs/build-log/farm-record.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [First working slice](2026-12-24-first-slice.md). Opens [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Look and pages](2026-12-23-look-and-pages.md), [Excel, Word and print](2026-12-23-session-files.md).

**Look at.** Nothing to draw here. The [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) shows how the records are used.

**What you get.** The record, the farm, the farm book and one job, working for one weight.

**Build.**

- **Actions, first of all, because others wait for them:** camps and groups made, renamed, moved and removed when empty, cattle added in one go and undone, sorted into a group, a breed added where it was unknown, a tag colour added, a tag changed, a product saved, a session started, an animal added to it, a job recorded, skipped, corrected and taken back, a session finished and discarded, a person's name.
- A test for each action: done, reopened from the file, and with a failing save.
- A sample farm with 100 made-up cattle in 6 groups and camps, 0017 beside 17, 5 cattle without a group, two earlier weighings, one vaccine used before and pure, mixed and unknown breeds.
- A test where Group 2 moves from Hill to Valley. A result from before the move still says Hill.
- Breeds: eighths that make one whole, a part that is not known, no breed against "not sure", and a calf of two mixed parents.
- Receiving records from another phone in the order of the service, and the effect of an answer. Use the [model](../design-lab/farm-record/model.mjs) and the [trial](../design-lab/lasting-code/farm.dart) as guides.
- Two farms on one phone never share a record. A small list says which account opens which farm.
- Every profile against every action in the [profiles table](../docs/architecture/sharing.md#profiles).
- The first example farm file in `test/old_farms/`, and a test that opens every file there.

**Fixed.** The list of changes, one record for one action by a person, tags as text and weights as whole grams.

**You decide.** Names of actions, in plain farm words, and how each subject file is built inside. Push the names of all actions early, so that others see them. Write down in the build log what you chose and why.

**Failure to prevent.** A record that is lost, doubled or attached to the wrong animal.

**Outside this task.** Screens, checks, finding disagreements, the session report, the other 15 jobs, loading lists and sending records.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/farm-record.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: A farmer's herd, groups, camps, bottles, people and sessions all come out of one list of records on the phone. I write every action that adds to that list and the questions that read it, so the screens only have to ask. The failure to prevent is a record that is lost, doubled or put on the wrong animal, so every action is tried done, reopened and with a phone that can't write. No screens, checks, questions between phones, report or sending.
Progress: 24 December. All actions have their names and work in a first form, in cattle.dart, groups.dart, people.dart, medicine.dart and sessions.dart. Next are their tests and the sample farm.
Evidence: 154 tests pass on Flutter 3.32.8, analysis is clean and formatting changes nothing. Each of the 32 actions is one record, survives reopening, leaves nothing behind on a phone that can't write and follows the profile. 100 random stories on two phones that lose signal end the same. 1,000 records open within a second on the computer. Seven faults put in on purpose were all caught. No phone tried.
Next: The screens can start. Actions are at the bottom of each file in stockman/lib/farm/. Use smallFarm in stockman/test/stand_ins.dart for page tests. The page that discards a session must ask clearly first, because its doses then no longer keep an animal from slaughter.
