---
title: Mark every job in the cattle list and lead with Finish
status: done
done: 2026-12-22
phase: Build
who: Unclaimed
estimate: 2
actual: 0.1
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

Understanding: A farmer with a long list must see at once which cattle still need work, and must not lock a session by tapping twice. The list and review only read the book. Finishing and exporting move to their own page. The proof is a repeated tap on Finish and the words the list and export show.

Evidence: Every job shows a mark and words. Outstanding cattle lead, skipped cattle have their own group, and a search still puts the exact tag first. Repeated taps on Finish at 320, 360, 390 and 412 pixels return to the review and never finish. Swapping the two buttons makes those tests fail. A failed finish keeps the session open. Export reports saved, cancelled and failed with a stand-in for the phone's save window. Not covered: the real save window.

Next: Set up a session in three steps and read the bottle back.
