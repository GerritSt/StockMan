---
title: Design the common livestock jobs for the first farm
status: in_progress
who: Claude, reviewed by Gerrit
phase: Design
estimate: 3
created: 2026-12-22
from: Gerrit asked for all the common activities to be ready on 22 December 2026
---

[The design](../docs/design/common-activities.md) proposes 17 jobs for the first farm version. The [study](../docs/design/mockups/common-activities.html) shows each one. Design only. No app code, release check or agreed stage changes.

Evidence: 65 browser checks at phone size passed. Not tried on a phone or by a farmer.

Next: Gerrit chooses which jobs the first farm version has. Then update the stage pages.

**Do not merge yet.** While Alpha is in Test, `node tools/check-project.mjs` stops on any change outside the release record, handoff and hub. It therefore fails on this branch, as intended. Merge after the Alpha test ends or Gerrit reopens the build.
