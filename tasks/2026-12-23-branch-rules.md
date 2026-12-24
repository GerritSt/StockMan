---
title: Keep all current work on development and test from a fixed branch
status: done
done: 2026-12-23
phase: Design
who: Claude
estimate: 2
actual: 0.2
review: 0.2
created: 2026-12-23
from: Gerrit agreed on 23 December 2026 to change how branches are used
---

Gerrit could not find his designs, because development was frozen for the Alpha test and work sat on many branches. The [branch rules](../docs/plans/release-stages.md#branches) now keep everything current on development. The Alpha candidate stays at 928d59a on `test/v1.0.0-alpha.2`.

Evidence: the release check compares the test branch with the pinned commit instead of holding development back. The team tests cover development moving on, a moved test branch and a missing branch name. No app code changed.
