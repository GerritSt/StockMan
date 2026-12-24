---
title: Design flexible activity combinations and a custom check in the Alpha study
status: done
done: 2026-12-21
who: Alpha design
phase: Design
estimate: 2
actual: 0.5
review: 0.4
created: 2026-12-21
from: Gerrit asked for dynamic activities and independent custom activities on 21 December 2026
---

Replace fixed combinations in the study with selectable activities that determine the recording page. Compare a fresh start with reusing the previous activity order and resuming an existing session. Keep implementation approvals and the eight Alpha checks unchanged.

Gerrit chose ordered combinations, reuse and a custom activity with several fields on one form. [The design](../docs/design/brief.md#choosing-activities) keeps a single result for each activity and animal.

Offline Chrome at 320, 360 and 1280 pixels exercised required and optional fields, duplicate choices, number validation, reordering, a double tap, restart, a reasoned skip, six preview rows, reuse and read-only history. At 360 pixels the original two-job rehearsal also produced four rows and one dose. The two open sessions retained their order by last use after a restart.

The [Flutter gap](../docs/architecture/activities.md#multi-field-custom-activities-under-review) and Excel field layout remain for design review. No changes to release checks or implementation approvals.
