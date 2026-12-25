---
title: Watch over an animal, check again, first calf, and sold too early
status: done
done: 2026-12-25
phase: Build
who: Claude, reviewed by Gerrit
estimate: 2.5
actual: 0.1
time: measured
created: 2026-12-25
from: Gerrit asked on 25 December 2026 to bring in the simple things that are still missing
---

**In Ignus's version since 25 December 2026.** What was tested and decided is in the [build log](../docs/build-log/small-fixes.md). A real phone still has to try it.

**Needs no design.** It is number 5 to 7 in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#1--needs-no-design).

**Build.**

1. **Check again at Inspect** puts the animal under Needs attention from the next day, with the body part as the reason. It is answered with the form that a treatment already has. Correcting it to OK takes it off again.
2. **A heifer that calves becomes a cow,** in the same record as the birth, also when the calf was born dead. Undoing the birth makes her a heifer again. This is common on farms, but ask Ignus whether his family says it so.
3. **Sold before the slaughter date, without the seller knowing.** When the treatment arrives from the other phone after the sale, the news on the first page says so, with the tag, the buyer and the date, until someone taps OK. The card of the sold animal says it too.

**Failure to prevent.** A check that was set by a treatment disappears because an inspection said OK.

**Waits for.** [The vet's visit](2026-12-24-vet-visit.md) in `feature/ignus-version`, because it changes the same list of what waits.

**Touches.** In `stockman/lib/`: `farm/jobs/inspect.dart`, `farm/in_and_out.dart`, `farm/news.dart`, `screens/words/news_words.dart`, `screens/together/what_changed.dart`, `screens/herd/card_notices.dart`, and their tests. No new word in what can change.

**Done when.** 0017 is inspected with Check again, hoof, and stands under Needs attention the next day. A heifer calves and undoing it restores her. Two phones without signal, one treats and one sells, and both show the warning after they connect, in either order.
