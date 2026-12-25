---
title: Fix an animal's details
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 5
actual: 0.4
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 for "fixing details"
---

**Built on 25 December 2026.** What it does and how it was tested stands in [the build log](../docs/build-log/fix-an-animal.md).

**Settled** in [design round 21](../docs/design/mockups/2026-12-25-animal-card-settled/README.md). The plan stands in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#fix-an-animals-details).

**Build.** **Fix details** on the card shows a **Change** button on every line. Until then only **Add** shows, where something is missing. Press and hold opens a line at once. From there: change its kind, male or female, breed, birth date, mother, father and tag colour. Old and new stand beside each other before saving. One record, `details-fixed`, with every change in it. The history says "Breed was Angus, now Bonsmara".

**Rules.** Farmer and foreman, unless Gerrit chooses otherwise. A mother is a cow or heifer and a father a bull. Neither is the animal itself or one of its own calves, and an older birth date of the child warns. When the other phone changed the same thing, the last one received counts and the history shows both.

**Code design.** The words `kind`, `sex`, `breed`, `born`, `mother`, `father` and `colour` exist. If a birth date may be only a month or a year, `born` needs a new form that older farm files don't have. Settle that before building.

**Failure to prevent.** The details of 17 are changed on 0017.

**Waits for** also: [Load a cattle list](2026-12-24-load-excel-list.md) in `feature/ignus-version`. It shows birth dates and mothers that it could not read on the same card.

**Touches.** In `stockman/lib/`: a new file in `farm/`, `screens/herd/animal_card.dart`, a new file in `screens/herd/animal_jobs/`, `screens/herd/animal_history.dart`, `screens/words/`, the birth date in `farm/cattle.dart` if it changes, and their tests with an old farm file.

**Done when.** A wrong breed, kind, birth date, mother and colour of 0017 are each corrected and undone, 17 is untouched, a worker sees no button, and after closing the app both the old and the new stand in the history.
