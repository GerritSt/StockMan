# Continue StockMan

**20 December 2026 | Database foundation review.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

Resume the [architecture review task](tasks/2026-12-18-architecture-review.md) at [one camp, two owners](docs/architecture/mvp-review.md#one-camp-two-owners). Walk through one group of 100 cattle with 80 owned by the business and 20 by a neighbour. Review how the manager would prepare a separate report for each owner after one pass. Ask whether two people ever need to record against the same list at the same time. Recommend one recording phone per session unless the farm needs concurrent capture. Then review corrections, transfers and offline access.

## Where we stopped

- Gerrit chose [group movements](docs/adr/0004-group-movements.md) and [family trees](docs/adr/0005-cattle-parentage.md). The [phone flow](docs/architecture/overview.md#groups-and-family-trees) and [data model](docs/architecture/data-model.md#group-and-camp-history) propose one group per animal, one camp per group and optional dam and sire links. The [examples](docs/architecture/mvp-review.md#a-camp-move-before-weighing) are design checks. No SQL or app feature was added.
- The [decision index](docs/adr/README.md) separates agreed business and manager scope from proposed roles and sync. Only the [local Activities MVP](docs/features/activity-mvp.md) has build approval. This review does not authorise a hosted database change or a release.
- Flutter loads a camp through the [legacy client](stockman/lib/src/herd/herd_repository.dart). Activity results stay on one device. The [two-emulator sync test](docs/architecture/sync.md) ran in isolation. Verify deployed policies privately using the [transition plan](docs/architecture/transition.md).
- [Physical phone checks](docs/development/phone.md) and a sample farm workbook are pending. Use invented cattle and continue the design without waiting for either.
