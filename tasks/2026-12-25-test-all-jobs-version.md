---
title: Test the version with all seventeen jobs by computer
status: done
done: 2026-12-25
actual: 2.3
time: measured
phase: Testing
who: Claude
estimate: 3
created: 2026-12-25
from: Gerrit asked for the other common jobs in Ignus's version, and their test must be done by someone who built none of them
---

A fixed copy with all seventeen common jobs, everything a computer can check, the structure check and a report. No app code changed. Gerrit's walk with two phones on 2 January comes after this.

Evidence: [test report](../docs/releases/v1.0.0-mvp.3.md) and [build log](../docs/build-log/test-mvp-1.md). No check failed. None of the twenty is passed yet, because each also needs a phone or Gerrit's online project. Two steps of the walk got clearer words.

Later that day the test was repeated for the three small repairs. `mvp.4` failed, because a finished session changed when a missing cow was found. `mvp.5` has that repaired and [no check failed](../docs/releases/v1.0.0-mvp.5.md).

The same day everything was run once more on `mvp.6`, which adds sign-in with Google. [No check failed](../docs/releases/v1.0.0-mvp.6.md).

`mvp.7` followed, with the Excel list and the visit of the vet. Its automatic tests pass, but this test by another chat was [not repeated for it](../docs/releases/v1.0.0-mvp.7.md). The last copy before 2 January still needs that.

Next: Gerrit's [last steps](../docs/plans/stages/2-field-mvp/before-4-january.md), then **Re-run all jobs** for `mvp.7`, then the walk.
