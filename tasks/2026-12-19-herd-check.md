---
title: Find an animal and reconcile a kraal list
status: in_progress
phase: Design
who: Codex, reviewed by Gerrit
estimate: 5
actual: 0.7
review: 0.2
created: 2026-12-19
from: Request to research commercial beef workflows and begin reversible implementation
---

Trace the farm and camp read, implement tag lookup in the existing Flutter herd and isolate the expected-list calculation for review. Use synthetic cases for repeat observations, skips, pending uploads and unexpected animals. Distinguish loaded rows from a verified roster. Record South African sources, limitations and a test with farmers.

Acceptance requires scoped search, no silent matches, no hidden bulk selections, coverage tests and a reviewable field example. Keep the existing preview, live data and production deployment unchanged. Wider architecture, role policy and pilot selection remain in Shape.

## Review handoff · 19 December

The original experiment on `factory/herd-check` is included in development. Read the [field trial and trade-offs](../docs/research/kraal-workflows.md) and [handoff](../handoff.md). The trial is still open for review.

- [Search and scope tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/herd_workspace_test.dart) exercise the real Flutter workspace with injected reads. The [first run](https://github.com/GerritSt/StockMan/actions/runs/50464608536) reached the bundle build after analysis and tests.
- [Tally tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/kraal_check_test.dart) model retries, rejected events, unknown membership and incompatible records. The [original tests](https://github.com/GerritSt/StockMan/actions/runs/50464803788) passed. See branch checks for current results.
- The prototype has no live job writes. No field timings, large-herd completeness, hardware or physical-device evidence. A printed list is confirmed for one farm. Check its columns and how results go back into Excel.
