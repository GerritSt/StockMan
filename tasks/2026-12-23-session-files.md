---
title: Make the session as Excel, Word and a printed page
status: done
done: 2026-12-24
actual: 0.5
phase: Build
who: Unclaimed
estimate: 5
order: 11
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-session-files
story: P7
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: One session comes out as Excel, Word or paper with the same result.
contract: Fill the three outputs and the buttons that save and print them. They read SessionReport only.
acceptance: For the known answers all three hold the same tags, weights, doses, skips and reasons, and the same expiry month as the bottle. 0017 stays text. The Word file opens in Word and the page prints on A4 with the headings repeated on every sheet.
depends: 2026-12-23-look-and-pages
owns: stockman/lib/output/excel.dart stockman/lib/output/session_excel.dart stockman/lib/output/session_word.dart stockman/lib/output/session_pdf.dart stockman/lib/screens/work/session_files.dart stockman/test/output/session_excel_test.dart stockman/test/output/session_word_test.dart stockman/test/output/session_pdf_test.dart stockman/test/screens/work/session_files_test.dart stockman/test/output/known_answers.dart stockman/test/read_files.py docs/build-log/session-files.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Look and pages](2026-12-23-look-and-pages.md). Opens [Correct and finish](2026-12-23-correct-and-finish.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Farm record](2026-12-23-farm-record.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "The printed page", "The Word file". That page wins over older design rounds. What it marks as later stays out.

**What you get.** The shape of the report, the Excel writer, and a first Excel file of one weight. The [report itself](2026-12-24-farm-answers.md) is built at the same time, so fill one by hand in the tests.

**Build.**

- Excel with one row for each animal and job. Word and PDF as one table, with a row for each animal and a column for each job, laid out like the [Word example](../docs/design/mockups/2026-12-24-guided-review/samples/session.docx) and the [printed example](../docs/design/mockups/2026-12-24-guided-review/samples/session-one-table.pdf).
- Buttons that save through the phone's own window, or open its print window, and say when it failed or was cancelled.
- Tests that read the files back and compare them with the [known answers](../docs/design/brief.md#known-answers-for-one-rehearsal), and with 100 cattle over several pages.
- `test/read_files.py`, which opens the three files with openpyxl, python-docx and pypdf. The tests write the known answers to the folder named in `STOCKMAN_EXAMPLE_FILES`, when it is set. GitHub does both by itself once the script is there.
- Names with ë, ê and ô.

**Fixed.** What stands in the files, and that all three come from one report.

**You decide.** How each file is drawn inside, close to the examples. Write down in the build log what you chose and why.

**Failure to prevent.** Three files that disagree, or a file that hides unfinished work.

**Outside this task.** Finishing the session, sending files to anyone, and reports for separate cattle owners.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/session-files.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: The farmer finishes a session and gets the same result on paper, in Word and in Excel, without typing anything again. The failures to prevent are three files that disagree and a file that hides work that is not done, skipped or corrected. All three read SessionReport only. Word and print share one table of text, so they can't differ. Excel keeps a row for each animal and job. Finishing a session and sending files stay outside.
Evidence: 278 tests pass, 22 of them new, on Flutter 3.32.8, analysis is clean and formatting changes nothing. test/read_files.py opens the known answers and 100 cattle with openpyxl, python-docx and pypdf, and all three files agree. Word and print were laid beside the approved samples. Six faults put in on purpose were all caught. No phone, printer, Microsoft Word or Excel tried.
Next: Correct and finish shows SessionFiles(report) under "Share the results". The design has a page to look at first with a Send button, which was left out because sending is outside this task. On a phone, print once, cancel once, and open both files.
