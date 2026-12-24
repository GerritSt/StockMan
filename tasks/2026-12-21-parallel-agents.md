---
title: Coordinate parallel StockMan work across agent platforms
status: done
done: 2026-12-21
phase: Build
who: Codex, for Gerrit's review
estimate: 2
actual: 0.3
review: 0.2
created: 2026-12-21
from: Shared product goals and parallel work discussion
---

Use the same product sources, task files and development branch across tools. Provide a portable entry point, exclusive assignments, explicit handovers and integration checks. Prove two workers can contribute independently and that stale scope or overlapping writes are caught. Do not dispatch product work or change the release stage.

21 December. Added a [portable workflow](../docs/development/parallel-agents.md), shared brief from existing product sources and team task checks. The isolated test uses separate Git worktrees, verifies scope and handover, and exercises a changed vision and a blocked assignment. Project links and three coordination tests passed locally. The first scope check on an actual team push is still pending. No active worker was assigned.
