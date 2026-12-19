---
title: Find an animal and reconcile a kraal list
status: in_progress
phase: Design
who: Codex, reviewed by Gerrit
estimate: 5
created: 2026-12-19
from: Request to research commercial beef workflows and begin reversible implementation
---

Trace the farm and camp read, implement tag lookup in the existing Flutter herd and isolate the expected-list calculation for review. Use synthetic cases for repeat observations, skips, pending uploads and unexpected animals. Distinguish loaded rows from a verified roster. Record South African sources, limitations and a test with farmers.

Acceptance requires scoped search, no silent matches, no hidden bulk selections, coverage tests and a reviewable field example. Keep the existing preview, live data and production deployment unchanged. Wider architecture, role policy and pilot selection remain in Shape.

## Review handoff · 19 December

[Draft 8](https://github.com/GerritSt/StockMan/pull/8) on `factory/herd-check` starts from main at a320b07. Read the [field trial and trade-offs](../docs/product/kraal-workflows.md). This task stays in progress for review. The [architecture handoff](https://github.com/GerritSt/StockMan/blob/factory/architecture-review/handoff.md) remains separate in draft 7.

- [Search and scope tests](../stockman/test/herd_workspace_test.dart) exercise the real Flutter workspace with injected reads. The [first run](https://github.com/GerritSt/StockMan/actions/runs/50464608536) reached the bundle build after analysis and tests.
- [Tally tests](../stockman/test/kraal_check_test.dart) model retries, rejected events, unknown membership and incompatible records. Check the latest [PR checks](https://github.com/GerritSt/StockMan/pull/8/checks) before review.
- The prototype has no live job writes. No field timings, large-herd completeness, hardware or physical-device evidence. Decide whether operators start with an individual list, a count or neither before adding a capture screen.
