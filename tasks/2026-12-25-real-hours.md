---
title: Give every task the time it really took
status: done
phase: Build
who: Claude, reviewed by Gerrit
estimate: 1.5
actual: 0.3
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit, 25 December 2026, "Everything I do should be documented in time wise"
---

No task is done without its real time any more. The rule stands in the [task format](../site/README.md#tasks), and `node tools/check-project.mjs` and the hub's own test refuse a finished task without it. The missing hours of all earlier work are filled in, and finished work without a task got one. How they were found, and how sure they are, stands in [how the hours were found](../docs/development/project-hours.md).

Started 25 December, 18:44 UTC. Finished 19:02 UTC.

Evidence: the project check and the hub's test each refused a finished task from which the time was taken out, and pass again with it.
