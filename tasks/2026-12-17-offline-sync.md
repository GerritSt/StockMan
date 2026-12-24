---
title: Plan offline use and sync conflicts
status: in_progress
phase: Vision
who: Claude, reviewed by Gerrit
estimate: 3
actual: 0.3
review: 0.1
order: 5
created: 2026-12-17
from: thread "Set up StockMan hub with questionnaire"
---
Draft in docs/architecture/sync.md. Review failure cases and agree offline access expiry. A two-device experiment is separate build work.

The design lab exercises a durable queue, event replay and a second reader. Keep this open until offline expiry and the real two-device checks are resolved.
