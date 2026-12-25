---
title: Load a cattle list from Excel or CSV
status: done
done: 2026-12-25
phase: Build
who: Claude, reviewed by Gerrit
estimate: 6
actual: 0.8
time: measured
review: 0.1
created: 2026-12-24
from: Gerrit asked on 24 December 2026, after trying the first version, to build everything that was designed
---

**In Ignus's version since 25 December 2026.** Gerrit said “Yes, bring them in”, about this and the [visit of the vet](2026-12-24-vet-visit.md). The older tested copies stay as they are.

A farmer chooses an Excel or CSV file on the phone, says what each column is, sees what will be loaded, answers questions about doubtful rows now or later, and can take the whole load back until work is recorded on those cattle.

**Screens.** Agreed in [round 15](../docs/design/mockups/2026-12-24-second-review/README.md), [round 16](../docs/design/mockups/2026-12-24-third-review/README.md) and [round 17](../docs/design/mockups/2026-12-24-fourth-review/README.md), file `src/8-excel-list.js`. **Rules.** Phase 1 of [loading a farm's data](../docs/architecture/farm-data-loading.md). No AI.

**Failure to prevent.** A tag or date that changes without anyone seeing it, 0017 joined with 17, cattle in the herd twice, or a load that can't be taken back.

**Outside this task.** Old weights, changing cattle that are already in, PDF and photos, and every other job.

**Evidence.** What was tested and decided is in the [build log](../docs/build-log/load-excel-list.md). A real phone and a real farmer's list still have to be tried.

**Proof.** The quick start list in [how the field MVP is tested](../docs/plans/stages/2-field-mvp/field-mvp-testing.md): 100 invented cattle with double tags, an empty tag, 0017 and 17 and a row that can't be read, with Afrikaans and with English headings, loaded twice, taken back once, and after closing the app.
