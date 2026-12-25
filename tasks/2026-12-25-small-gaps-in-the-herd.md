---
title: Small gaps in the herd, old tags, camps, Undo and Google
status: done
done: 2026-12-25
phase: Build
who: Claude, reviewed by Gerrit
estimate: 2
actual: 0.2
time: measured
created: 2026-12-25
from: Gerrit asked on 25 December 2026 to bring in the simple things that are still missing
---

**In Ignus's version since 25 December 2026.** What was tested and decided is in the [build log](../docs/build-log/small-fixes.md). A real phone still has to try it.

**Needs no design.** Agreed screens cover it. It is number 1 to 4 in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#1--needs-no-design).

**Build.**

1. **An old tag finds the animal.** Typing 0014 shows 140, with "Was 0014" in its row. Exact tags come first, then other tags with that text, then old ones. The search in a session does the same.
2. **A camp can be renamed or removed.** Both rules exist in `farm/groups.dart`. Add **Change a camp** to the sheet Groups and camps on the Herd page, then the sheets that a group already has. A camp with a group in it can't be removed, and the app says so.
3. **The Undo bar stands above Add cattle.** After adding cattle the herd list goes to the top, so **Put in a group** is in sight.
4. **"The email or password is wrong. If you used Google before, choose Continue with Google."** Only when the Google button shows.

**Failure to prevent.** An old number opens the wrong animal, because another one carries that number now.

**Waits for.** [Load a cattle list](2026-12-24-load-excel-list.md) and [the vet's visit](2026-12-24-vet-visit.md) in `feature/ignus-version`, because they change the same Herd page.

**Touches.** In `stockman/lib/`: `farm/cattle.dart`, `screens/herd/herd_page.dart`, `screens/herd/herd_list.dart`, `screens/work/session_search.dart`, `screens/farm/pick_camp.dart`, `screens/look/undo_bar.dart`, `screens/start/account_pages.dart`, and their tests.

**Done when.** 0014 gets the tag 140, then 0014 finds 140 and only that one. A tag that another animal carries now shows that animal first. A camp gets a new name and older history keeps the camp. At 320 and 360 pixels Undo and Add cattle don't overlap.
