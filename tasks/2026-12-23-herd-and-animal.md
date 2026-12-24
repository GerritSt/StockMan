---
title: Find any animal and see its history
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 4
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-herd-and-animal
story: P1
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The farmer finds 0017 beside 17 in one herd list and opens its card with history.
contract: Fill the herd page and provide the animal card. Read from FarmState only.
acceptance: Searching 17 shows both animals apart, with the exact match first. A tap on Tag, Kind, Group or Weight sorts, and a second tap turns it around. The filter only filters. The card names tag, colour, kind, breed, group and camp, and lists earlier work.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/herd_page.dart stockman/lib/src/app/animal_card.dart stockman/test/herd_page_test.dart
---

**Ready, but waiting for Gerrit's "Build it".** Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Find an animal". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- The herd list with its column names, search, one filter button, a small label for each filter in use, and the number shown.
- The animal card as a popup over the list, with history newest first and corrections with their old value.
- A sign on the card and in the list while an animal may not be slaughtered, with the date.
- A warning on the card when another tag looks alike.
- A test with 100 cattle that only builds the visible rows.

**Failure to prevent.** Opening the wrong animal because two tags look alike.

**Outside this task.** Recording from the card, photos and changing an animal.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
