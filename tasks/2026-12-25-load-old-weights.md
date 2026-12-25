---
title: Load old weights with the cattle list
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 2
actual: 0.7
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 to load old weights from Excel when a farm starts with the app
---

**Started** 25 December 2026, 19:31 UTC, after Gerrit's pick of Your sheet in [the design](2026-12-25-design-old-weights.md). The [plan](../docs/plans/stages/2-field-mvp/old-weights.md) has the rules.

**Built and tested** the same evening, by 20:15 UTC, on `feature/old-weights`. What it does and how it was tested stands in [the build log](../docs/build-log/old-weights.md). **It waits for Gerrit's yes** to come into Ignus's version, by the evening of 1 January.

**Not tested:** a real phone, and the real list of a farmer. Steps 51 to 53 of [the test on 2 January](../docs/plans/stages/2-field-mvp/test-on-2-january.md#old-weights) are for the phone.

**Build.** First the latest weight by the day it was weighed. Then weight columns with their days, also for cattle that are in the herd already, and taking them back. Last a sheet with a row for each weighing.

**Failure to prevent.** An old weight that counts as today's and changes a dose, a day that nobody gave, a weight on the wrong animal, the same weighing twice, or an old weight that looks as if it was typed in the app.

**Touches.** `stockman/lib/farm/list/`, `stockman/lib/farm/sessions.dart`, `checks.dart` and `records_out.dart`, `stockman/lib/screens/herd/from_list/`, `animal_history.dart`, the words for these, and their tests. On its own branch from `feature/ignus-version`, and into that one only on Gerrit's yes.

**Done when.** An invented list with old weights loads on an empty farm and on one with cattle, twice without doubles, on two phones that end the same, and can be taken back. The latest weight, the gain, the dose and the Excel file are right with an old weight loaded after a new one.
