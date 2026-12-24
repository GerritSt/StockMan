---
title: Research estimating cattle weights for checks and farmer features
status: in_progress
who: Claude, for Gerrit's review
phase: Design
estimate: 2
actual: 0.2
review: 0.2
created: 2026-12-22
from: Gerrit asked on 22 December 2026 whether StockMan could estimate an animal's weight
---

Compare what could be estimated, how close it would be, and how it would look as a check and as a feature. The [findings](../docs/research/weight-estimates.md) are a proposal. No app code, release check or approval changes.

The [trial](../design-lab/weight-estimates/trial.py) uses invented herds. It has not been tested against farm records. It bears on the pending [weight trigger comparison](https://github.com/GerritSt/StockMan/blob/docs/design-weight-recheck/tasks/2026-12-21-weight-trigger-trial.md), which is left unchanged.

On 22 December 2026 Gerrit chose ahead or behind as the starting point and asked for the estimate to combine type, age, weight trajectory and similar information. The [combined trial](../design-lab/weight-estimates/combined.py) compares each piece with the whole. Next, draw the ahead or behind line on the animal page if he wants it, after Alpha.
