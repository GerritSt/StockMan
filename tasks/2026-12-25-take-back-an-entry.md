---
title: Take back an earlier entry from an animal's history
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 4
actual: 0.3
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 to bring in the simple things that are still missing
---

**Built on 25 December 2026.** What it does and how it was tested stands in [the build log](../docs/build-log/fix-an-animal.md).

**Settled** in [design round 21](../docs/design/mockups/2026-12-25-animal-card-settled/README.md). The plan stands in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#take-back-an-earlier-entry).

**Build.** **Fix history** gives every line a **Wrong** button, and press and hold opens a line at once. It asks what is wrong, then takes it back. `farm/undo.dart` already has the rule and refuses when something later builds on it. It gets a reason, and who may do it later than right after saving.

**Which entries.** Treated, new tag, missing, found, born, dipped, bought, sold and group changes. A dip and a purchase cover many cattle, so the last look says how many. Weights and doses of a session keep Change in the session.

**Move a treatment.** With the reason **Wrong animal**, the app offers to move it to the right one: medicine, dose, day and no-slaughter date, in one save. Gerrit: "Yes, offer to move it".

**Failure to prevent.** A slaughter date disappears without anyone noticing, or one animal is meant and a whole dip is taken back.

**Waits for** also: [Fix an animal's details](2026-12-25-fix-animal-details.md), because both change the card.

**Touches.** In `stockman/lib/`: `farm/undo.dart`, `farm/people.dart`, `screens/herd/animal_card.dart`, `screens/herd/animal_history.dart`, `screens/words/event_words.dart`, and their tests.

**Done when.** A treatment on 0017 moves to 17: the date leaves one and lands on the other, both histories say so, and two phones end the same. A treatment of yesterday is taken back with a reason, its slaughter date goes and an older one stays. A birth whose calf was weighed is refused with a plain sentence. Two phones end the same.
