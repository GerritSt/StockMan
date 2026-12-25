---
title: Take all your records out in one Excel file
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 4
actual: 0.2
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 to bring in the simple things that are still missing
---

**Built on 25 December 2026.** See the [build log](../docs/build-log/records-out.md).

**Settled** in [design round 24](../docs/design/mockups/2026-12-25-account-and-records/README.md): the file itself is shown before it is saved, and only a farmer sees it. The plan stands in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#take-your-records-out).

**Build.** One Excel file with a sheet for the cattle, one for weights, one for medicine with slaughter dates, and one for everything else. Saved or sent like the file of a session. Cattle that were sold or died are in it, and say so.

**Failure to prevent.** Something is missing without a word, or 0017 becomes 17 in Excel.

**Waits for** also: [Load a cattle list](2026-12-24-load-excel-list.md), so that the farmer's own columns are in the file, and [The dose in the files](2026-12-25-dose-in-the-files.md).

**Touches.** In `stockman/lib/`: a new file in `farm/` that sums up the farm, a new file in `output/`, `output/excel.dart`, `screens/people/profile_page.dart`, and their tests.

**Done when.** The sample farm after one day with all jobs gives a file in which every count, weight and slaughter date equals the app, and loading its cattle sheet into an empty farm gives the same herd.
