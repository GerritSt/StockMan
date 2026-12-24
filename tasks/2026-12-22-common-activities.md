---
title: Design the common livestock jobs for the first farm
status: in_progress
who: Claude, reviewed by Gerrit
phase: Design
estimate: 3
actual: 0.4
review: 0.2
created: 2026-12-22
from: Gerrit asked for all the common activities to be ready on 22 December 2026
---

[The design](../docs/design/common-activities.md) covers the 17 jobs Gerrit chose on 23 December 2026 for the first farm version. The [study](../docs/design/mockups/common-activities.html) shows each one. Design only. No app code or release check changes. The stage pages carry his choice.

Evidence: 69 browser checks at phone size passed. Not tried on a phone or by a farmer.

Next: Gerrit is choosing the design on the Alpha screens first. Redraw these jobs in that design, then ask him to review them. Then settle changes to the herd on two phones without signal.

**Do not merge yet.** While Alpha is in Test, `node tools/check-project.mjs` stops on any change outside the release record, handoff and hub. It therefore fails on this branch, as intended. Merge after the Alpha test ends or Gerrit reopens the build.
