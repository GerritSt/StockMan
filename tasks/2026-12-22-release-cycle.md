---
title: Move StockMan to the Design, Build, Test and Review cycle
status: done
done: 2026-12-22
who: Workflow setup
phase: Design
estimate: 2
actual: 0.2
review: 0.2
created: 2026-12-22
from: Gerrit asked to update everything to the revised workflow on 22 December 2026
---

Each release now runs [Design, Build, Test and Review](../docs/plans/release-stages.md). Design includes a [code design](../docs/development/code-design-template.md) before any code. One approval covers the design, code design and task plan. Tasks no longer carry their own approval.

Evidence: The team tests pass on temporary repositories. They cover an incomplete plan, changes after approval, competing claims, a failed check with its repair and the final review state. Project checks and links pass. No app code, check wording, phase or build approval changed.

Next: Settle the two open questions shown by `node tools/team.mjs readiness`, then write the Alpha code design with Gerrit.
