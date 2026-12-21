# Continue StockMan

**21 December 2026 | One complete cattle session.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

**Any agent platform.** Read [Continue StockMan](docs/development/parallel-agents.md). Run `node tools/team.mjs board` to see published work and `node tools/team.mjs brief` for the goal. Claim one available task from an isolated checkout. An ordinary worker finishes in its own task. The shared handoff changes with design and milestones.

**Current design review · docs/design-weight-recheck.** [Hidden re-entry](docs/adr/0010-weight-recheck.md) is agreed for suspicious manual weights. Review [354 versus 384 kg](docs/features/verification.md#when-to-read-the-scale-again) and ask how often cattle are actually weighed. Decide when to trust the animal's trend, how to handle disagreements and when to fall back to the last dated weight. The [synthetic trial](tasks/2026-12-21-weight-trigger-trial.md) is pending. The 5% and 12% examples are unvalidated. All 12 shared pages rendered locally and 20 hub tests passed. No app changes.

**Other pending work.** If the board shows no eligible work, inspect [weight confirmation](tasks/2026-12-21-weight-confirmation.md) and the independent [restart and export test](tasks/2026-12-21-restart-export-proof.md). Review the proposed kg and tag confirmation and test evidence with Gerrit. They start pending. Publish approval only for the scope he explicitly chooses. The self-service workflow on docs/self-service-work was exercised on a disposable remote, without a live product claim.

[Product experience](docs/plans/product-experience.md) on docs/product-experience replaces the optional list. Gerrit agreed to perfect one experience first. Review the proposed MVP against one synthetic case. Find 0017 beside 17, record 348.5 kg, restart offline with vaccination outstanding and check the final workbook. Start with the tag and exact value on Save. Keep each job independent.

[Performance review](docs/research/mobile-stack.md#what-makes-the-phone-feel-fast) identifies search, journal replay and export to profile on hardware during testing. The [store roadmap](docs/plans/roadmap.md) still needs signing, SDK, privacy and recovery checks. All 12 shared documents rendered locally and 20 hub tests passed. No store upload, release or new backend work was approved.

[Decision 0009](docs/adr/0009-farm-verification.md) gives each activity a default. The farm owner sets one level for everyone on that farm. [Per-user settings](docs/plans/product-experience.md#nice-to-haves) are deferred. The [ranked reference](docs/features/verification.md) is on `docs/activity-verification`. This documents scope only.

Resume the [architecture review](tasks/2026-12-18-architecture-review.md) by checking the proposed Standard defaults against a mistyped weight and a bottle change. Decide when [updated rules reach a prepared phone](docs/architecture/activities.md#verification-settings). The levels, estimates and handling of offline changes are proposals.

Then review [corrections](docs/architecture/mvp-review.md#start-at-the-crush), recovery after phone loss and offline access duration. The prevention comparison is on `docs/recording-error-prevention`.

## Phone checks

Open **StockMan** on the phone and choose **Register** for [Development sign-in](docs/development/phone.md#development-sign-in). The local Development build started with Supabase. The user handles their own registration. Keep implementation focused on a working app. Reserve broader manual, automated and AI-assisted testing for a dedicated testing phase.

[Full Demo](tasks/2026-12-20-full-demo.md) opens on the phone. Check that earlier Demo sessions appear in Activities for Johan in Sample Farm / Ridge, then switch to Thabo to test separate histories. The [tests](stockman/test/demo_test.dart) cover local switching and recovery. Physical confirmation of the upgrade is still open.

## Where we stopped

- [Signed-in profiles](tasks/2026-12-21-confirmed-registration.md) on `fix/confirmed-registration` wait for an authenticated session and preserve existing data. A local rebuild uses the ignored settings file. Downloadable review builds have placeholder settings.
- [Development setup](tasks/2026-12-20-development-signup.md) on `fix/development-signup` stops sign-in before a request to the example host. All 42 local Flutter tests passed. Live account creation remains untested.
- [Decision 0008](docs/adr/0008-single-recorder.md) sets one recorder at a time across all jobs in a session. [Simultaneous recording](docs/plans/product-experience.md#nice-to-haves) and joining are deferred. Keep the [four input formats](docs/features/activities.md#ways-to-enter-a-result), offline continuation and separate job results. This is a scope change on `docs/single-recorder-session`. The local app already separates user journals.
- Gerrit chose [group movements](docs/adr/0004-group-movements.md) and [family trees](docs/adr/0005-cattle-parentage.md). The [phone flow](docs/architecture/overview.md#groups-and-family-trees) and [data model](docs/architecture/data-model.md#group-and-camp-history) propose one group per animal, one camp per group and optional dam and sire links. The [examples](docs/architecture/mvp-review.md#a-camp-move-before-weighing) are design checks. No SQL or app feature was added.
- The [decision index](docs/adr/README.md) separates agreed business and manager scope from proposed roles and sync. Build approval covers the [local Activities MVP](docs/features/activity-mvp.md) and the local phone demo. This review does not authorise a hosted database change or a release.
- Flutter loads a camp through the [legacy client](stockman/lib/src/herd/herd_repository.dart). Activity results stay on one device. The [two-emulator sync test](docs/architecture/sync.md) ran in isolation. Verify deployed policies privately using the [transition plan](docs/architecture/transition.md).
- [Physical phone checks](docs/development/phone.md) and a sample farm workbook are pending. Use invented cattle and continue the design without waiting for either.
