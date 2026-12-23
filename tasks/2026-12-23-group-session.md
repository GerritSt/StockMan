---
title: Weigh and vaccinate groups in one session
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 6
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-group-session
story: P2
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: The farmer starts a session from groups and records a weight and a dose for each animal.
contract: Provide session setup, the session table and the record popup. Fill the work page with open sessions.
acceptance: The bottle is compared before the start. Save names 348.5 kg and 0017. Two fast taps save one weight and no dose at 320, 360, 390 and 412 pixels, also with text enlarged 1.3 times. An unusual weight must be typed again. Reopening the app continues the session.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/session_setup.dart stockman/lib/src/app/session_page.dart stockman/lib/src/app/record_popup.dart stockman/lib/src/app/work_page.dart stockman/test/session_page_test.dart
---

**Not approved yet.** Wait for Gerrit's "Build it". Follow the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) and the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md).

**Failure to prevent.** A dose recorded by accident, or a value saved to the next animal.

**Outside this task.** Corrections, skips, finishing and the other five jobs. Do not show those jobs.
