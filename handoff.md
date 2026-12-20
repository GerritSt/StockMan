# Continue StockMan

**20 December 2026 | Database foundation review.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

Resume the [architecture review task](tasks/2026-12-18-architecture-review.md) at [a camp move before weighing](docs/architecture/mvp-review.md#a-camp-move-before-weighing). Walk Gerrit through animal 0017 moving from Ridge to River. Recommend the simplest way to keep yesterday's report accurate and ask which working lists should still include 0017 today. Use the answer to update the [application](docs/architecture/overview.md) and [database](docs/architecture/data-model.md) drafts before proposing SQL.

## Where we stopped

- The [decision index](docs/adr/README.md) separates agreed business and manager scope from proposed roles and sync. Only the [local Activities MVP](docs/features/activity-mvp.md) has build approval. This review does not authorise a hosted database change or a release.
- Flutter loads a camp through the [legacy client](stockman/lib/src/herd/herd_repository.dart). Activity results stay on one device. The [two-emulator sync test](docs/architecture/sync.md) ran in isolation. Verify deployed policies privately using the [transition plan](docs/architecture/transition.md).
- [Physical phone checks](docs/development/phone.md) and a sample farm workbook are pending. Use invented cattle and continue the design without waiting for either.
