---
title: Find any animal and see its history
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 3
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

**Not approved yet.** Wait for Gerrit's "Build it". Follow the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) and the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md).

**Failure to prevent.** Opening the wrong animal because two tags look alike.

**Outside this task.** Recording from the card, photos and changing an animal.
