---
title: Skip, correct, finish and export a session
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 7
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-correct-and-finish
story: P4
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: The farmer corrects a mistake with a reason, finishes the session and opens it in Excel.
contract: Add skip, correct, unknown tag, discard and finish to the session. Provide session rows for the shared workbook writer.
acceptance: A correction keeps the old value and reason. A dose taken back is not counted. Finishing names what is left and skips it with one reason. An unknown tag can be added to the session. The workbook matches the known answers, and the older export stays the same.
depends: 2026-12-23-add-by-tag 2026-12-23-group-session
owns: stockman/lib/src/app/session_finish.dart stockman/lib/src/app/session_page.dart stockman/lib/src/app/record_popup.dart stockman/lib/src/farm/session_rows.dart stockman/lib/src/features/activities/workbook.dart stockman/test/session_finish_test.dart
---

**Not approved yet.** Wait for Gerrit's "Build it". Follow the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) and the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md).

Use the [known answers](../docs/design/brief.md#known-answers-for-one-rehearsal).

**Failure to prevent.** A finished session or workbook that hides unfinished work.

**Outside this task.** Print, Word, and changing the jobs of an open session.
