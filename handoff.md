# Continue StockMan

**20 December 2026 | Database foundation review.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

Resume the [architecture review task](tasks/2026-12-18-architecture-review.md) at the [Ridge to River example](docs/architecture/mvp-review.md#a-camp-move-before-weighing). The open choice is whether 0017 needs several reusable groups across camps. The recommendation is one current camp, a spring weaner label and a fixed list for each confirmed job. A move would keep yesterday's weight in Ridge and leave vaccination outstanding. Record Gerrit's answer in the [application](docs/architecture/overview.md) and [database](docs/architecture/data-model.md) drafts, then review the mixed-owner session.

## Where we stopped

- The [decision index](docs/adr/README.md) separates agreed business and manager scope from proposed roles and sync. Only the [local Activities MVP](docs/features/activity-mvp.md) has build approval. This review does not authorise a hosted database change or a release.
- Flutter loads a camp through the [legacy client](stockman/lib/src/herd/herd_repository.dart). Activity results stay on one device. The [two-emulator sync test](docs/architecture/sync.md) ran in isolation. Verify deployed policies privately using the [transition plan](docs/architecture/transition.md).
- [Physical phone checks](docs/development/phone.md) and a sample farm workbook are pending. Use invented cattle and continue the design without waiting for either.
