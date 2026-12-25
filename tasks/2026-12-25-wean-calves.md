---
title: Wean calves
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 5
actual: 0.4
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 for "weaning"
---

**Built on 25 December 2026.** What it does and how it was tested stands in [the build log](../docs/build-log/wean-calves.md).

**Settled** in [design round 23](../docs/design/mockups/2026-12-25-weaning-list/README.md): one list in two parts, Going and Staying. The plan stands in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#wean).

**Build.** **Wean** on the Work page: choose a group, move the calves that stay to the other part, pick the group they go to, type weights if there are any, and save them in one go. A calf becomes a heifer, a bull or a steer. One record, `weaned`, for all of them, with each weight in whole grams. It shows on each calf and on its mother.

**Code design.** `kind` and `group` exist. The app has to count the weight as a normal weighing in the herd list, the dose for an animal and the next expected weight. Say how before building, because today only the job Weigh does that.

**Failure to prevent.** A weight lands on the wrong calf, or a calf that stays with its mother is moved.

**Waits for** also: the vet's visit in `feature/ignus-version`, which adds a button to the same Work page.

**Touches.** In `stockman/lib/`: a new file in `farm/`, `farm/sessions.dart` for the last weight, `farm/undo.dart`, a new page in `screens/work/` or `screens/farm/`, `screens/work/work_tiles.dart`, `screens/words/event_words.dart`, and their tests with an old farm file.

**Done when.** A group with six calves, one that stays, one without male or female, one with an odd weight and one whose mother was sold is weaned, undone and weaned again. Closing the app keeps everything once.
