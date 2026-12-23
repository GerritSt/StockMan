---
title: Find any animal and see its history
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 4
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-herd-and-animal
story: P1
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: The farmer finds 0017 beside 17 in one herd list and opens its card with history.
contract: Fill the herd page and provide the animal card. Read from FarmState only.
acceptance: Searching 17 shows both animals apart, with the exact match first. The card names tag, colour, type, group and camp, and lists earlier work. Filters for group and kind work together.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/herd_page.dart stockman/lib/src/app/animal_card.dart stockman/test/herd_page_test.dart
---

**Draft.** Final after Gerrit has reviewed the design and said "Build it". Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** Open the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md) and its `index.html` in a browser. Go through part 5.

**Build.**

- The herd list with search, group and kind filters and the number shown.
- The animal card as a popup over the list, with history newest first.
- A warning on the card when another tag looks alike.
- A test with 100 cattle that only builds the visible rows.

**Failure to prevent.** Opening the wrong animal because two tags look alike.

**Outside this task.** Recording from the card, photos and changing an animal.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
