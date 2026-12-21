---
title: Compare weight checks on invented records before choosing limits
status: todo
phase: Design
who: Unclaimed
estimate: 2
order: 3
created: 2026-12-21
from: Proposed comparison after the hidden re-entry decision
branch: docs/team-weight-trigger-trial
story: P2
approval: pending
design: docs/research/recording-errors.md
outcome: Review which plausible mistakes would interrupt weighing and which would slip through.
contract: Isolated Node test with invented inputs only. No app thresholds, dependencies, private data or journal changes.
acceptance: Reproduce the 348 kg example, distinguish false alarms from planted errors and report misses for each candidate rule.
depends: none
owns: tools/weight-trigger.test.mjs
---

Use node:test and run node --test tools/weight-trigger.test.mjs. Compare a 5% limit, a 12% limit and the proposed two bands with one adjacent swap. Use exact grams, explicitly supplied comparable histories or an unavailable estimate. Do not decide which farm histories qualify. Confirm the 83 possible whole kg inputs and boundary cases at both percentages, including negative deviations, fractional values, repeated digits and a leading zero after a swap.

Check 348.5, 354, 384, 3480, 34.8, a genuine 390 and a wrong 354. Include absent history and an unreliable trend. Count rechecks against independently labelled synthetic examples. List misses in Evidence. Keep the examples separate from claimed field accuracy. The existing read-back task and offline workbook proof stay independent. UI, production prediction, farm configuration and hardware are outside scope.
