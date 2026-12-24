# Continue StockMan

**24 December 2026 | The field MVP.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

**A first version for Ignus on 4 January 2027 · Building.** On 24 December 2026 Gerrit reviewed the code design and said “Then you can start with the building”. Eighteen tasks are open to several agents. [Building together](docs/plans/stages/2-field-mvp/mvp-build-together.md) has the start message and the rules, the [code design](docs/plans/stages/2-field-mvp/mvp-code-design.md) what is fixed, and [how the code is laid out](stockman/README.md) the plain version. App code gathers on `feature/ignus-version`. It goes into development only on Gerrit's yes. What is finished is in the [build log](docs/build-log/README.md). **Next:** finish the tasks by 1 January, then the fifteen checks on 2 January by an agent that built none of it.

**The way to the app stores · Proposed.** On 24 December 2026 Gerrit asked to start setting up the way to testing and the stores. The [path](docs/plans/stages/2-field-mvp/mvp-to-stores.md) now names one route, what the app still fails and the founders' steps in order. Drafts of the [privacy policy, answers about data and store texts](docs/store/) wait for Gerrit and Ignus. Two plans follow Ignus's version: [account and privacy](tasks/2026-12-24-account-for-the-stores.md) and [store files and iPhone](tasks/2026-12-24-store-build.md). No building, account or upload is approved.

**Alpha v1.0.0 · Stopped.** On 23 December 2026 Gerrit stopped the phone test before it began, because the design has moved on a lot, and chose to focus on the [field MVP](docs/plans/stages/2-field-mvp/field-mvp.md). A1 to A8 were not run on a phone. Alpha is neither passed nor accepted. The [test report](docs/releases/v1.0.0-alpha.2.md) keeps what was checked by computer. The candidate, 928d59a, stays fixed on `test/v1.0.0-alpha.2`. Do not start or ask for the Alpha rehearsal. Do not use F5 or `flutter install` for Demo, because either can remove its saved data. No tag, store upload or real farm data is needed now.

**Current design review · Activity combinations.** [Read the decision and example](docs/design/brief.md#choosing-activities) and [try a custom inspection](docs/design/mockups/README.md#try-a-custom-inspection). Gerrit chose ordered activity selection, reuse and multi-field custom forms. Each form produces one result per animal. The local HTML study demonstrates this. Flutter still takes one custom answer. See the [implementation considerations](docs/architecture/activities.md#multi-field-custom-activities-under-review) before proposing a change.

**Common farm jobs · Scope agreed.** On 23 December 2026 Gerrit chose [all 17 common jobs](docs/design/common-activities.md) for the field MVP, before the first farm starts. The screens are a draft and will be redrawn in the design he picks on the Alpha screens. No build is approved.

**The new design · draft for the first farm version.** Gerrit saved [the StockMan design](docs/design/mockups/stockman-design/README.md) on 23 December 2026 and is trying the [capture screens](docs/design/mockups/README.md) one round at a time. Read his [design rules](docs/design/rules.md) first. Every version he tries is kept with his picks. No build is approved, and Alpha keeps its earlier look.

**Branches since 23 December 2026.** Development holds all current work, including designs and plans. A release under test runs from its own fixed branch, so it no longer holds development back. See [release stages](docs/plans/release-stages.md#branches).

**Contextual Home.** [Read the design](docs/design/brief.md#contextual-home) and [open the local study](docs/design/mockups/alpha-session.html). Gerrit chose a farm overview when idle and a short list showing camp, activity and progress, most recently used first, when work is open. Try Ridge and Valley, pause and reopen. Decide with the field MVP design whether to include the [deferred Home proposal](tasks/2026-12-21-home-session-entry.md). Current Flutter entry remains through Activities.

**Roadmap agreed · Alpha screen review.** Gerrit chose the [core recording experience](docs/plans/roadmap.md) for Alpha. [Open the study locally](docs/design/mockups/alpha-session.html) and read the [screen brief and expected workbook](docs/design/brief.md). After saving the weight, stay on 0017 with vaccination outstanding and Next animal available. [Recording screens](docs/design/brief.md#recording-screens-agreed) are agreed, including job marks and the job list first. So are [corrections, failed saves, session editing and finishing](docs/design/brief.md#when-something-goes-wrong-or-changes). Alpha has Excel only. Printing and Word are still to come. Flutter has these screens except Home, session editing, print and Word. The browser study handles fictional entries only. It does not prove the Flutter build. Pilot sizes and numeric targets for later stages remain proposals.

**Stage folders · on development.** [Alpha, field MVP, Beta and production](docs/plans/stages/README.md) each have a definition and a testing page. On 22 December 2026 Gerrit agreed the activities for each stage, moved public store access to Beta and wants deaths and sales ready before it. The store checklist, backup, account deletion and support are due there too. Other later-stage details are still proposals. No build approval, check or phase changed.

**Any agent platform.** Read [Continue StockMan](docs/development/parallel-agents.md). Run `node tools/team.mjs board` to see published work and `node tools/team.mjs brief` for the goal. Only in the build phase, claim one available task from an isolated checkout. An ordinary worker finishes in its own task. The shared handoff changes with design and milestones.

**Agreed screens still to build.** The [build list](docs/plans/stages/1-alpha/build-list.md) keeps Home, session editing and custom activities with several fields for a later version. The self-service workflow was exercised on a disposable remote, without a live product claim.

[Product experience](docs/plans/product-experience.md) replaces the optional list. Gerrit agreed to perfect one experience first. The synthetic case for the first phone test stays the same. Find 0017 beside 17, record 348.5 kg, restart offline with vaccination outstanding and check the final workbook. Start with the tag and exact value on Save. Keep each job independent.

[Performance review](docs/research/mobile-stack.md#what-makes-the-phone-feel-fast) identifies search, journal replay and export to profile on hardware during testing. The [store checklist](docs/plans/stages/3-beta/beta-testing.md#store-checklist) still needs signing, SDK, privacy and recovery checks. No store upload, release or new backend work was approved.

[Decision 0009](docs/adr/0009-farm-verification.md) gives each activity a default. The farm owner sets one level for everyone on that farm. [Per-user settings](docs/plans/product-experience.md#nice-to-haves) are deferred. The [ranked reference](docs/features/verification.md) is on development. This documents scope only.

During the field MVP design, revisit the [architecture review](tasks/2026-12-18-architecture-review.md) by checking the proposed Standard defaults against a mistyped weight and a bottle change. Decide when [updated rules reach a prepared phone](docs/architecture/activities.md#verification-settings). The levels, estimates and handling of offline changes are proposals.

Then review [corrections](docs/architecture/mvp-review.md#start-at-the-crush), recovery after phone loss and offline access duration. The [prevention comparison](docs/research/recording-errors.md) is on development.

## Phone checks

Open **StockMan** on the phone and choose **Register** for [Development sign-in](docs/development/phone.md#development-sign-in). The local Development build started with Supabase. The user handles their own registration. Keep implementation focused on a working app. Reserve broader manual, automated and AI-assisted testing for the test phase.

[Full Demo](tasks/2026-12-20-full-demo.md) opens on the phone. Check that earlier Demo sessions appear in Activities for Johan in Sample Farm / Ridge, then switch to Thabo to test separate histories. The [tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/demo_test.dart) cover local switching and recovery. Physical confirmation of the upgrade is still open.

## Where we stopped

- [Signed-in profiles](tasks/2026-12-21-confirmed-registration.md) on `fix/confirmed-registration` wait for an authenticated session and preserve existing data. A local rebuild uses the ignored settings file. Downloadable review builds have placeholder settings.
- [Development setup](tasks/2026-12-20-development-signup.md) on `fix/development-signup` stops sign-in before a request to the example host. All 42 local Flutter tests passed. Live account creation remains untested.
- [Decision 0008](docs/adr/0008-single-recorder.md) sets one recorder at a time across all jobs in a session. [Simultaneous recording](docs/plans/product-experience.md#nice-to-haves) and joining are deferred. Keep the [four input formats](docs/features/activities.md#ways-to-enter-a-result), offline continuation and separate job results. The local app already separates user journals.
- Gerrit chose [group movements](docs/adr/0004-group-movements.md) and [family trees](docs/adr/0005-cattle-parentage.md). The [phone flow](docs/architecture/overview.md#groups-and-family-trees) and [data model](docs/architecture/data-model.md#group-and-camp-history) propose one group per animal, one camp per group and optional dam and sire links. The [examples](docs/architecture/mvp-review.md#a-camp-move-before-weighing) are design checks. No SQL or app feature was added.
- The [decision index](docs/adr/README.md) separates agreed business and manager scope from proposed roles and sync. Build approval covers the [local Activities MVP](docs/features/activity-mvp.md) and the local phone demo. This review does not authorise a hosted database change or a release.
- Flutter loads a camp through the [legacy client](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_repository.dart). Activity results stay on one device. The [two-emulator sync test](docs/architecture/sync.md) ran in isolation. Verify deployed policies privately using the [transition plan](docs/architecture/transition.md).
- [Physical phone checks](docs/development/phone.md) and a sample farm workbook are pending. Use invented cattle and continue the design without waiting for either.
