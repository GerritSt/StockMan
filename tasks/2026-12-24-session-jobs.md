---
title: Five more jobs in a session
status: done
done: 2026-12-25
phase: Build
who: Unclaimed
estimate: 4
actual: 0.6
time: measured
order: 20
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to add the other activities to Ignus's version
branch: feature/team-session-jobs
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The farmer checks ear tags, condition and pregnancy, inspects and deworms in the same session as weighing.
contract: The session table, popup, setup, correction, summary and the files, for every job in farm/jobs/.
acceptance: A session with all seven jobs works at 320 to 412 pixels. One Save names the weight, each choice and the tag, and saves them once after two fast taps. A dose keeps its own step. A bull has no pregnancy check. Each choice can be skipped and corrected with a reason. Jobs can be added to an open session. Excel, Word and print show the same.
depends: 2026-12-24-other-jobs-record
owns: stockman/lib/screens/work/record_popup.dart stockman/lib/screens/work/job_state.dart stockman/lib/screens/work/job_line.dart stockman/lib/screens/work/job_choices.dart stockman/lib/screens/work/session_table.dart stockman/lib/screens/work/session_page.dart stockman/lib/screens/work/session_menu.dart stockman/lib/screens/work/change_jobs.dart stockman/lib/screens/work/new_session.dart stockman/lib/screens/work/session_summary.dart stockman/lib/screens/work/changed_results.dart stockman/lib/screens/work/ask_why.dart stockman/lib/screens/work/dose_sheet.dart stockman/lib/screens/work/unsaved_sheet.dart stockman/lib/screens/work/first_job_rows.dart docs/build-log/session-jobs.md stockman/lib/output/report_table.dart stockman/lib/output/session_excel.dart stockman/lib/output/session_pdf.dart stockman/lib/output/session_word.dart stockman/test/output/known_answers.dart stockman/lib/screens/work/session_files.dart
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. After trying it, Gerrit wrote: "I am not seeing the other activities in the ignus mvp, can you add those as wel".

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then [The other common jobs](../docs/plans/stages/2-field-mvp/mvp-code-design.md#the-other-common-jobs) in the code design.

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Start a session", "Record in a session" and "Skip, correct and finish". The words, order and forms there are what Gerrit reviewed. Its source is in `src/2-app.js` and `src/6-medicine.js`. The [common jobs](../docs/design/common-activities.md) say what each job asks and changes.

**Build.**

- The choices, the due month, the body part and the note in the popup, with one Save for everything that was picked and typed.
- The table with up to seven columns. With more than four it slides sideways and the tag stays in view. A tap on a heading sorts by that job.
- **Change jobs** under the three dots, which adds jobs to an open session.
- **Something else for 0017** at the bottom of the popup, which opens the animal's card.
- The columns in Excel, Word and print.

**Fixed.** Tag with colour wherever an animal is named, and the button repeats the tag or the number of cattle. Every button asks `may` first. Records are only written through `FarmBook`. Nothing typed is lost when saving fails.

**You decide.** How each page is built. Write down in the build log what you chose and why.

**Failure to prevent.** A choice or weight is saved for the wrong animal, or twice.

**Outside this task.** The pages of tasks 21 to 23.

**Before you finish.** In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Make pictures at 360 pixels and look at them beside the design. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/session-jobs.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: The farmer does up to seven jobs for an animal while it stands in the crush, without opening seven pages. The failure to prevent is a choice or weight that lands on the wrong animal, or is saved twice. The pages for work outside a session are not part of it. It is accepted when a session with all seven jobs works on a narrow phone, one Save names the tag and everything that is saved, and the files show the same.

Evidence: All tests that run on the computer pass with Flutter 3.32.8, one is left out because it needs a local online service. `dart format` changes nothing and `flutter analyze` is clean. `test/screens/work/several_jobs_test.dart` records all seven jobs at 320, 360 and 412 pixels, with normal and larger text, and taps Save twice. It also skips, corrects and removes a choice, sorts and slides the table, and adds jobs to an open session. `test/output/` holds the same seven jobs in Excel, Word and print. [Build log](../docs/build-log/session-jobs.md).

Next: Task 24 walks a whole farm day through it. The button "Something else for 0017" opens the card of the animal, where task 21 puts the other jobs.
