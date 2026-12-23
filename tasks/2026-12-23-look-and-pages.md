---
title: Give the app its new look and four pages
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 2
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-look-and-pages
story: P1
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: The app opens with the simple header and the Farm, Work, Herd and Groups pages.
contract: Provide FarmApp, FarmHeader, EarTag and the shared popup, choice, reason and number pad parts from the code design.
acceptance: Header, bottom pages, list, popup and sheet match the design side by side at 360 pixels, and stay usable at 320 pixels with text enlarged 1.3 times.
depends: none
owns: stockman/lib/src/app/farm_app.dart stockman/lib/src/app/farm_look.dart stockman/lib/src/app/farm_parts.dart stockman/lib/src/app/farm_page.dart stockman/lib/src/app/work_page.dart stockman/lib/src/app/herd_page.dart stockman/lib/src/app/groups_page.dart stockman/test/farm_app_test.dart
---

**Not approved yet.** Wait for Gerrit's "Build it". Follow the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) and the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md).

The four pages start plain. Later tasks fill them in. Use the background Gerrit picks in the design review.

**Failure to prevent.** Screens where it is not evident what is happening. Each page shows its place and next step without hint sentences.

**Outside this task.** Photos, a map and the real content of the pages.
