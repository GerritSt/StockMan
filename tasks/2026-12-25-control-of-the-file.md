---
title: Decide which columns and sheets are in your file
status: todo
phase: Design
who: Claude, designed with Gerrit
estimate: 3
created: 2026-12-25
from: Gerrit asked on 25 December 2026 for "full control of what they export"
---

**Waits for Gerrit's pick** in [design round 25](../docs/design/mockups/2026-12-25-control-of-the-file/README.md). Don't build it before.

**Build.** In the file with all records a farmer leaves out, moves and renames columns, leaves out a sheet, and chooses separate sheets or one. The app remembers it for next time. **Put all back** gives the whole file again.

**Failure to prevent.** Something is missing without a word, or a heading says something else than the column below it.

**Waits for** [Take all your records out](2026-12-25-take-records-out.md).

**Touches.** In `stockman/lib/`: `farm/`, `output/`, the page of the file in `screens/people/`, and their tests.

**Done when.** The same farm gives a file with every column, one without colour and with Group before Breed, and one sheet. Every value equals the app in all three, and after closing the app the last choice is still there.
