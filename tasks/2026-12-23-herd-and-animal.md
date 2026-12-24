---
title: Find any animal and see its history
status: done
done: 2026-12-24
actual: 0.6
phase: Build
who: Unclaimed
estimate: 4
order: 10
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-herd-and-animal
story: P1
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The farmer finds 0017 beside 17 in one herd list and opens its card with history.
contract: Fill the herd page and the animal card. Read from Farm only.
acceptance: Searching 17 shows both animals apart, with the exact match first. A tap on Tag, Kind, Group or Weight sorts, and a second tap turns it around. The filter only filters. The card names tag, colour, kind, breed, group and camp, and lists earlier work.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/screens/herd/herd_page.dart stockman/lib/screens/herd/animal_card.dart stockman/test/screens/herd/herd_page_test.dart stockman/test/screens/herd/animal_card_test.dart docs/build-log/herd-and-animal.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Opens [The app for Ignus](2026-12-23-app-for-ignus.md). Can run beside [Farm service](2026-12-24-farm-service.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Find an animal". That page wins over older design rounds. What it marks as later stays out.

**What you get.** The questions about cattle and their history, and the shared list, popup and ear tag.

**Build.**

- The herd list with its column names, search, one filter button, a small label for each filter in use, and the number shown.
- The animal card as a popup over the list, with history newest first and corrections with their old value.
- A sign on the card and in the list while an animal may not be slaughtered, with the date.
- A warning on the card when another tag looks alike.
- The three dots with **New group** and **New camp**, the floating **Add cattle**, and **First tag** for an animal without one. They only open their pages, which other tasks fill.
- A test with 100 cattle that only builds the visible rows.

**Fixed.** The exact match first, and tag with colour wherever an animal is named. Every button asks `may` first. The page is tested as farmer and as worker.

**You decide.** How sorting, filtering and the list are built. Write down in the build log what you chose and why.

**Failure to prevent.** Opening the wrong animal because two tags look alike.

**Outside this task.** Recording from the card, photos and changing an animal.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/herd-and-animal.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: herd-and-animal-13b1ed40. The farmer looks up one animal between 100 others and must be sure it is the right one. The herd page becomes one list with Tag, Kind, Group and Weight as headings that sort, one filter button and a label for each filter in use. A tap opens the card over the list: tag, colour, kind, breed, group, camp, "0017, not 17", days of no slaughter, and everything that happened, the newest first. Both only read from Farm. Failure to prevent: opening the wrong animal because two tags look alike. Not here: recording, photos, changing an animal. Proof: widget tests with 0017 and 17, as farmer and worker, corrections with their old value, 100 cattle with only the visible rows built, and pictures at 360 pixels beside the design.

Progress: 24 December, the design is studied and the code is being written. The groups task gets `openHerdOfGroup(context, groupId)` to open this list for one group.

Evidence: `flutter analyze` is clean, `dart format` changes nothing and all 280 tests pass with Flutter 3.32.8. test/screens/herd has 24: search with the exact match first, sorting both ways, filters and their labels, corrections with their old value, slaughter dates, two phones that disagree, one animal added twice, farmer and worker, only the visible rows of 100 cattle, and 320 pixels with letters 1.3 times as large. Seven faults put in one at a time were all noticed. The pictures in docs/build-log/pictures/herd-and-animal-*.png compare the app with the design. Not tried: a phone.

Next: Other pages can use `openHerdOfGroup(context, groupId)`, `openAnimal(context, id)`, and `HerdRow(animal, onTap:, last:)` with `HerdHeadings(last:)`, where `last` holds a tick box. Change group and adding a breed on the card need an owner; `farm.book.addBreed` exists. Finding an animal by a former tag is not built. `resultWords` in words/job_words.dart is new and says a weight or dose in short.
