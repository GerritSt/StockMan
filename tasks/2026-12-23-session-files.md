---
title: Make the session as Excel, Word and a printed page
status: todo
phase: Build
who: Unclaimed
estimate: 5
order: 10
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-session-files
story: P7
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: One session comes out as Excel, Word or paper with the same result.
contract: Provide sessionExcel, sessionWord, sessionPdf and SessionFiles from the code design. Read SessionReport only, and fill one by hand in the tests, because the [report itself](2026-12-24-farm-answers.md) is built at the same time. The older Excel output stays the same.
acceptance: For the known answers all three hold the same tags, weights, doses, skips and reasons, and the same expiry month as the bottle. 0017 stays text. The Word file opens in Word and the page prints on A4 with the headings repeated on every sheet.
depends: 2026-12-23-look-and-pages
owns: stockman/lib/src/output/session_excel.dart stockman/lib/src/output/session_word.dart stockman/lib/src/output/session_pdf.dart stockman/lib/src/app/session_files.dart stockman/lib/src/features/activities/workbook.dart stockman/test/session_files_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Look and pages](2026-12-23-look-and-pages.md). Opens [Correct and finish](2026-12-23-correct-and-finish.md). Can run beside [Farm record](2026-12-23-farm-record.md), [Farm service](2026-12-24-farm-service.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "The printed page", "The Word file". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- Split the writer in workbook.dart into `workbookOf(rows)`. Existing export tests must pass unchanged.
- Excel with one row per animal and job. Word and PDF as one table, with a row per animal and a column per job, laid out like the [Word example](../docs/design/mockups/2026-12-24-guided-review/samples/session.docx) and the [printed example](../docs/design/mockups/2026-12-24-guided-review/samples/session-one-table.pdf).
- Buttons that save through the phone's own window, or open its print window, and say when it failed or was cancelled.
- Tests that read the files back and compare them with the [known answers](../docs/design/brief.md#known-answers-for-one-rehearsal), and with 100 cattle over several pages.
- Names with ë, ê and ô.

**Failure to prevent.** Three files that disagree, or a file that hides unfinished work.

**Outside this task.** Finishing the session, sending files to anyone, and reports for separate cattle owners.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
