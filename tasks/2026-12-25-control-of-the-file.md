---
title: Decide which columns and sheets are in your file
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 3
actual: 0.2
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 for "full control of what they export"
---

**Built on 25 December 2026.** See the [build log](../docs/build-log/records-out.md).

**Settled** in [design round 25](../docs/design/mockups/2026-12-25-control-of-the-file/README.md): a list with **In the file** and **Left out**, as when weaning calves.

**Build.** In the file with all records a farmer leaves out, moves and renames columns, and leaves out a sheet. The app remembers it for next time. **Put all back** gives the whole file again.

**Failure to prevent.** Something is missing without a word, or a heading says something else than the column below it.

**Waits for** [Take all your records out](2026-12-25-take-records-out.md).

**Touches.** In `stockman/lib/`: `farm/`, `output/`, the page of the file in `screens/people/`, and their tests.

**Done when.** The same farm gives a file with every column, and one without colour, with Group before Breed and without a sheet. Every value equals the app in both, and after closing the app the last choice is still there.
