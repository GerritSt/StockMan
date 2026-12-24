---
title: Give the app its new look and three pages
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 2
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-look-and-pages
story: P1
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The app opens with the simple header and the Farm, Work and Herd pages.
contract: Provide FarmApp, FarmHeader, EarTag and the shared popup, choice, reason and number pad parts from the code design.
acceptance: Header, bottom pages, list, popup and sheet match the design side by side at 360 pixels, and stay usable at 320 pixels with text enlarged 1.3 times. The number pad keeps every tap, also right after Add or Save.
depends: none
owns: stockman/lib/src/app/farm_app.dart stockman/lib/src/app/farm_look.dart stockman/lib/src/app/farm_parts.dart stockman/lib/src/app/farm_page.dart stockman/lib/src/app/work_page.dart stockman/lib/src/app/herd_page.dart stockman/test/farm_app_test.dart
---

**Ready, but waiting for Gerrit's "Build it".** Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "The farm page", "Record in a session", "Find an animal". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- The theme on a white background, the header, the ear tag drawing in every colour of the design, and the shared parts as named in the code design. Copy colours, sizes and words from `src/look.css` and the design page.
- The three pages with a plain first version. Later tasks fill them in, so keep each in its own file.
- Until the farm record is in development, use a small invented list inside the test only.
- Widget tests at 320 and 360 pixels, also with text at 1.3 times. One types 0451 as fast as a test can and reads 0451.

**Failure to prevent.** Screens where it is not evident what is happening. Each page shows its place and next step without hint sentences.

**Outside this task.** A map and the real content of the pages. There is no Groups page.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
