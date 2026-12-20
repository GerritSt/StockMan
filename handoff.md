# Continue StockMan

**20 December 2026 | Database foundation review.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

Resume the [architecture review](tasks/2026-12-18-architecture-review.md) with [one session on two phones](docs/features/activities.md#one-session-on-two-phones). Gerrit wants numbered groups and members working concurrently on one or more activities. Ask whether both phones can join before leaving coverage or a second member must be able to join for the first time at a kraal without signal. Recommend preparing online and continuing offline for the first trial. Then review conflicting entries, corrections, missing phones and offline access.

## Where we stopped

- [Decision 0006](docs/adr/0006-shared-activity-sessions.md) records shared work. [Four input formats](docs/features/activities.md#ways-to-enter-a-result) and [device reconciliation](docs/architecture/activities.md#joining-and-finishing-a-shared-session) are proposed. Rehearse the [mixed-owner, two-phone example](docs/architecture/mvp-review.md#two-phones-one-list) before a shared build.
- Gerrit chose [group movements](docs/adr/0004-group-movements.md) and [family trees](docs/adr/0005-cattle-parentage.md). The [phone flow](docs/architecture/overview.md#groups-and-family-trees) and [data model](docs/architecture/data-model.md#group-and-camp-history) propose one group per animal, one camp per group and optional dam and sire links. The [examples](docs/architecture/mvp-review.md#a-camp-move-before-weighing) are design checks. No SQL or app feature was added.
- The [decision index](docs/adr/README.md) separates agreed business and manager scope from proposed roles and sync. Only the [local Activities MVP](docs/features/activity-mvp.md) has build approval. This review does not authorise a hosted database change or a release.
- Flutter loads a camp through the [legacy client](stockman/lib/src/herd/herd_repository.dart). Activity results stay on one device. The [two-emulator sync test](docs/architecture/sync.md) ran in isolation. Verify deployed policies privately using the [transition plan](docs/architecture/transition.md).
- [Physical phone checks](docs/development/phone.md) and a sample farm workbook are pending. Use invented cattle and continue the design without waiting for either.
