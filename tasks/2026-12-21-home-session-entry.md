---
title: Start or resume the right local cattle session from Home
status: todo
phase: Build
who: Unclaimed
estimate: 6
order: 3
created: 2026-12-21
from: Contextual Home design with Gerrit on 21 December 2026
branch: feature/team-home-session-entry
story: P1
approval: pending
design: docs/design/brief.md
outcome: Reach a new confirmed roster or resume a selected saved session directly from the farm overview.
contract: One local book per current user. Preserve farm separation, journal format, recorder semantics, existing Activities and selected roster identity.
acceptance: Verify no work, multiple open sessions ordered by last use across restart, cancelled and overlapping setup, offline resume, failed reads, review before lock, finished results and a change of user.
depends: none
owns: stockman/lib/src/Pages/main_page.dart stockman/lib/src/Pages/Activities/activities_page.dart stockman/lib/src/herd/herd_workspace.dart stockman/lib/src/features/activities/session_home.dart stockman/lib/src/features/activities/session_recency.dart stockman/lib/src/features/activities/setup.dart stockman/test/session_home_test.dart
---

Proposal only. This task is deferred outside the current work list. Gerrit agreed on the Home behaviour. Scope and implementation still need separate approval. If authorised, link this task to A1 and cover the offline return in A5. Recheck ownership and estimates against the approved design before starting.

Follow [Contextual Home](../docs/design/brief.md#contextual-home). Use the existing first tab and Activities navigation. Avoid changing the recorder or workbook. Keep user-specific navigation state local and outside the cattle journal. An unavailable farm list must not make a previously saved session disappear. Do not bypass access checks.

Use invented data. Prove that opening an older Valley session puts it above Ridge, a partial weight counts as one job and zero finished cattle, and the right list reopens offline without duplicating records. Exercise loading errors and account switches. Retain existing single-job and custom-template flows. Run the new widget tests and affected Demo, herd and activity tests. Leave device acceptance to dedicated testing.
