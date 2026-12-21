---
title: Decide how to recheck surprising weights at the crush
status: done
done: 2026-12-21
phase: Design
who: Codex, for Gerrit's review
estimate: 1
created: 2026-12-21
from: Farmer workflow review of hidden re-entry and predicted weight
---

Record the decision on hidden re-entry, compare entry mistakes with genuine changes and propose an offline trial. Show where a prediction would fail. Check worked examples, the task board and document rendering. No new implementation approval or release.

[Decision 0010](../docs/adr/0010-weight-recheck.md) records hidden re-entry. The [worked example](../docs/features/verification.md#when-to-read-the-scale-again) and [proposed trial](2026-12-21-weight-trigger-trial.md) separate decisions from suggestions. On 83 synthetic inputs, adding a minimum deviation and improvement reduced swap prompts from 26 to 12. This is a logic check only. Review the trade-off on real weighing intervals before setting limits.

Checked project links and headers, 12 shared pages, 20 hub tests with explicit test paths on Windows, five coordination tests and the existing activity rehearsal at 360 and 1100 px. No farm or device accuracy trial.
