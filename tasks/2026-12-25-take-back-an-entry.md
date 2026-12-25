---
title: Take back an earlier entry from an animal's history
status: todo
phase: Design
who: Claude, designed with Gerrit
estimate: 4
created: 2026-12-25
from: Gerrit asked on 25 December 2026 to bring in the simple things that are still missing
---

**Waits for Gerrit's pick** in [design round 20](../docs/design/mockups/2026-12-25-fix-an-animal/README.md). The plan stands in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#take-back-an-earlier-entry). Don't build it before.

**Build.** A tap on a line in the history shows what was recorded, by whom and when, with **This is wrong**, a reason, and a last look. `farm/undo.dart` already has the rule and refuses when something later builds on it. It gets a reason, and who may do it later than right after saving.

**Which entries.** Treated, new tag, missing, found, born, dipped, bought, sold and group changes. A dip and a purchase cover many cattle, so the last look says how many. Weights and doses of a session keep Change in the session.

**Failure to prevent.** A slaughter date disappears without anyone noticing, or one animal is meant and a whole dip is taken back.

**Waits for** also: [Fix an animal's details](2026-12-25-fix-animal-details.md), because both change the card.

**Touches.** In `stockman/lib/`: `farm/undo.dart`, `farm/people.dart`, `screens/herd/animal_card.dart`, `screens/herd/animal_history.dart`, `screens/words/event_words.dart`, and their tests.

**Done when.** A treatment of yesterday is taken back with a reason, its slaughter date goes and an older one stays. A birth whose calf was weighed is refused with a plain sentence. Two phones end the same.
