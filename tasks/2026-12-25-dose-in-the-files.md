---
title: Show the dose in Excel, Word and on paper
status: done
done: 2026-12-25
phase: Build
who: Claude, reviewed by Gerrit
estimate: 1
actual: 0.1
time: measured
created: 2026-12-25
from: Gerrit asked on 25 December 2026 to bring in the simple things that are still missing
---

**In Ignus's version since 25 December 2026.** What was tested and decided is in the [build log](../docs/build-log/small-fixes.md). A real phone still has to try it.

**Needs no design.** It is number 8 in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#1--needs-no-design). The animal's card says 6 ml dewormer, and the files only say Given.

**Build.** The column of a dose says **6 ml** when the dose is known, and **Given** when it isn't. With more than one bottle the batch stays behind it. Excel, Word and print get it from the same session report, so they stay the same. Excel keeps the number under Result and ml under Unit, so that a farmer can add it up.

**Failure to prevent.** A dose from the label stands in the file as if it was the dose that was given.

**Waits for** nothing.

**Touches.** In `stockman/lib/`: `farm/session_report.dart`, `output/report_table.dart`, `output/session_excel.dart`, `screens/words/job_words.dart`, the known answers in `stockman/test/output/`, and their tests.

**Done when.** One session with 6 ml, 6.5 ml, a dose without a number, a skip and a dose that was taken back gives the same words in all three files.
