---
title: Keep research and review branches together
status: done
done: 2026-12-19
phase: Design
who: Codex, reviewed by Gerrit
estimate: 2
actual: 0.4
review: 0.2
created: 2026-12-19
from: Gerrit's project workflow and field research request
---

Keep both existing experiments available, leave main and legacy dev unchanged and give reviewers a current development branch. File research under docs/research and record the path from a printed cattle list to an updated spreadsheet. Keep identifiable evidence in the private KB. Check the resulting tree, links and available automated tests. No production or stage change.

The change on `feature/project-workflow` includes both sets of work with their original history, automatic checks on branch pushes and the [research index](../docs/research/README.md). The [printed-list rehearsal](../docs/product/field-decisions.md) remains a proposal. Review the [branch checks](https://github.com/GerritSt/StockMan/actions/workflows/checks.yml) before integration. Keep main unchanged.
