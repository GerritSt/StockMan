---
title: Skip, correct and finish a session
status: done
done: 2026-12-24
actual: 0.5
phase: Build
who: Unclaimed
estimate: 4
order: 14
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-correct-and-finish
story: P4
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: A mistake is corrected with a reason, and a session finishes with nothing hidden.
contract: Add skip, correct, unknown tag, discard and finish to the session. Show the session files after finishing.
acceptance: A correction keeps the old value and reason. A dose ticked by mistake goes back to not given and is not counted. Finishing names what is left and skips it with one reason. A tag under Check and finish opens that animal. An unknown tag can be added to the session.
depends: 2026-12-23-group-session 2026-12-24-farm-answers 2026-12-23-session-files 2026-12-23-add-by-tag
owns: stockman/lib/screens/work/finish_session.dart stockman/lib/screens/work/session_page.dart stockman/lib/screens/work/record_popup.dart stockman/test/screens/work/finish_session_test.dart stockman/test/screens/work/correct_test.dart stockman/test/whole_session_test.dart docs/build-log/correct-and-finish.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [A session](2026-12-23-group-session.md), [Checks and report](2026-12-24-farm-answers.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md). Opens [Take over a session](2026-12-24-take-over.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Skip, correct and finish", "Finish with cattle not done", "A dose ticked by mistake", "A tag that is not in the herd". That page wins over older design rounds. What it marks as later stays out.

**What you get.** The session, the checks and report, the three files and adding one tag.

**Build.**

- Skip and correct inside the popup, with listed reasons and a free one.
- Finish with the count for each job, one reason for what is left, then Excel, Word and print.
- Days no slaughter count from the dose, and disappear again when the dose is taken back.
- Discard an open session, with a reason. Its records stay in history as discarded.
- An unknown tag found during a session, added through the page from [adding by tag](2026-12-23-add-by-tag.md).
- One test of a whole session with the real [checks and report](2026-12-24-farm-answers.md).
- A test that corrects a weight twice and still shows both older values.

**Fixed.** The old value and the reason stay visible, and finishing says what is left.

**You decide.** How the popup changes between recording and correcting. Write down in the build log what you chose and why.

**Failure to prevent.** A finished session that hides unfinished work.

**Outside this task.** Changing the jobs of an open session.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/correct-and-finish.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: (correct-worker-23dd7313) At the crush something goes wrong every day: a weight typed wrong, a dose ticked for the wrong animal, an animal that jumped the fence. The farmer sets it right in the same popup, with a reason, and the old value stays in view. Finishing counts what is done, skipped and not done, names the cattle that still have work, and needs one reason before it closes. To prevent: a finished session that hides unfinished work, or a correction that makes the older value disappear. Outside: changing the jobs of an open session. Accepted when one test does a whole session with mistakes and finds each of them in the report and the Excel file.

Progress: Skip, change, take back, finish, the page after finishing, export without finishing, discard and the unknown tag are built and joined with session-files and add-by-tag. Smaller files were added in `screens/work/`. One fault in `farm/sessions.dart` was repaired, as agreed with the release thread: a dose that was taken back and then given after all lost the first record in the report.

Evidence: Flutter 3.32.8, `flutter analyze` clean, 498 tests pass and 1 is skipped as before. One test does a whole session from the first tap to the Excel file, as farmer and as worker, with a weight corrected twice, a dose taken back and given later, a dose taken back for good, an unknown tag, a skipped animal and work left at the end, and the app closed in between. `old_farms_test.dart` is unchanged and passes. Small phones 320 and 360 wide with letters 1.3 times as large. Five faults put in on purpose were all caught. The screens stand beside the design in the build log. No phone was used.

Next: take-over can start. `openRecord` and `JobState` show a session of someone else without buttons already. The photo with a name on it is a shared part now, `look/land_photo.dart`; `farm_page.dart` still has its own copy.
