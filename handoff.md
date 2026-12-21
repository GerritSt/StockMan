# Continue StockMan

**21 December 2026 | Development registration and phone demo.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

Open **StockMan** on the phone and choose **Register** for [Development sign-in](docs/development/phone.md#development-sign-in). The local Development build started with Supabase. The user handles their own registration. Keep implementation focused on a working app. Reserve broader manual, automated and AI-assisted testing for a dedicated testing phase.

[Full Demo](tasks/2026-12-20-full-demo.md) opens on the phone. Check that earlier Demo sessions appear in Activities for Johan in Sample Farm / Ridge, then switch to Thabo to test separate histories. The [tests](stockman/test/demo_test.dart) cover local switching and recovery. Physical confirmation of the upgrade is still open.

Resume the [architecture review](tasks/2026-12-18-architecture-review.md) with [two phones and one list](docs/architecture/mvp-review.md#two-phones-one-list). Both recorders tick vaccination for 0017 while offline. Recommend preserving both entries, flagging the conflict and letting a manager reconcile it with a reason. Ask who may resolve conflicting entries. Then review corrections, missing phones and offline access duration.

## Where we stopped

- [Signed-in profiles](tasks/2026-12-21-confirmed-registration.md) on `fix/confirmed-registration` wait for an authenticated session and preserve existing data. A local rebuild uses the ignored settings file. Downloadable review builds have placeholder settings.
- [Development setup](tasks/2026-12-20-development-signup.md) on `fix/development-signup` stops sign-in before a request to the example host. All 42 local Flutter tests passed. Live account creation remains untested.
- [Decision 0007](docs/adr/0007-online-joining.md) settles joining for [shared sessions](docs/adr/0006-shared-activity-sessions.md). Everyone joins online and prepared phones can continue offline. [First-time offline joining](docs/plans/nice-to-haves.md) is deferred. Use the [four starting formats](docs/features/activities.md#ways-to-enter-a-result) and refine them as activities are built.
- Gerrit chose [group movements](docs/adr/0004-group-movements.md) and [family trees](docs/adr/0005-cattle-parentage.md). The [phone flow](docs/architecture/overview.md#groups-and-family-trees) and [data model](docs/architecture/data-model.md#group-and-camp-history) propose one group per animal, one camp per group and optional dam and sire links. The [examples](docs/architecture/mvp-review.md#a-camp-move-before-weighing) are design checks. No SQL or app feature was added.
- The [decision index](docs/adr/README.md) separates agreed business and manager scope from proposed roles and sync. Build approval covers the [local Activities MVP](docs/features/activity-mvp.md) and the local phone demo. This review does not authorise a hosted database change or a release.
- Flutter loads a camp through the [legacy client](stockman/lib/src/herd/herd_repository.dart). Activity results stay on one device. The [two-emulator sync test](docs/architecture/sync.md) ran in isolation. Verify deployed policies privately using the [transition plan](docs/architecture/transition.md).
- [Physical phone checks](docs/development/phone.md) and a sample farm workbook are pending. Use invented cattle and continue the design without waiting for either.
