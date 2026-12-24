---
title: Draft the data model
status: in_progress
phase: Vision
who: Claude, reviewed by Gerrit
estimate: 4
actual: 1
review: 0.5
order: 3
created: 2026-12-17
from: thread "Set up StockMan hub with questionnaire"
---
Draft in docs/architecture/data-model.md. Compare the deployed schema and storage policies against the inventory. Resolve tag reuse, movements and history before agreement.

Decision 0002 settles the business boundary. Disposable SQL checks cover farm and camp references. Resolve the remaining differences through the transition checklist. No live migration has run.

The [paired review](2026-12-18-architecture-review.md) now traces capture, correction and reporting into the proposed tables. Validate roster semantics and the ownership of history before any migration.
