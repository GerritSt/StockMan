---
title: Mark every job in the cattle list and lead with Finish
status: todo
phase: Build
who: Unclaimed
estimate: 2
order: 2
created: 2026-12-22
from: Gerrit asked for the missing Alpha screens before the phone test on 22 December 2026
branch: feature/team-cattle-list-finish
story: P2
design: docs/design/brief.md
outcome: See at a glance which cattle still need work, then finish the session and export it.
contract: Provide SessionReview from the Alpha code design. Keep the book, journal and workbook unchanged.
acceptance: Each animal shows a mark and words for every job. Outstanding cattle come first and skipped cattle stay apart from finished ones. A second tap never finishes a session. Export says saved, cancelled or failed.
depends: 2026-12-22-agreed-look
owns: stockman/lib/src/features/activities/session_view.dart stockman/lib/src/features/activities/session_review.dart stockman/lib/src/Pages/Activities/activities_page.dart stockman/test/session_list_test.dart stockman/test/widget_test.dart
---

Follow the [code design](../docs/plans/stages/1-alpha/alpha-code-design.md) and the [study](../docs/design/mockups/alpha-session.html).

- A search keeps the exact tag first. Two cattle with the same tag stay warned about and told apart.
- The main button leads to the outstanding cattle until nothing is open. Then it finishes.
- Export follows after finishing. **Export without finishing** stays for a backup.
- A finished session opens on its results and can be exported again.
