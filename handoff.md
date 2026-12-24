# Continue StockMan

**24 December 2026 | The field MVP.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

**A first version for Ignus on 4 January 2027 · Building.** On 24 December 2026 Gerrit reviewed the code design and said “Then you can start with the building”. App code gathers on `feature/ignus-version`. It goes into development only on Gerrit's yes.

| You want to | Read |
| --- | --- |
| See what is finished | The [build log](docs/build-log/README.md), one short page for each piece |
| Do Gerrit's own steps | [What Gerrit does before 4 January](docs/plans/stages/2-field-mvp/before-4-january.md) |
| Build | [Building together](docs/plans/stages/2-field-mvp/mvp-build-together.md), then `node tools/team.mjs board` from `feature/ignus-version` |
| Understand the code | [How the code is laid out](stockman/README.md), and the [code design](docs/plans/stages/2-field-mvp/mvp-code-design.md) for what is fixed |
| Test | [The test plan](docs/plans/stages/2-field-mvp/field-mvp-testing.md) and the fifteen checks in [release.json](docs/plans/release.json) |

**Next:** finish the last tasks, make one fixed test copy, and run the fifteen checks on 2 January by an agent that built none of it. Repairs on 3 January. Only invented cattle go in.

**Any agent platform.** Read [Continue StockMan](docs/development/parallel-agents.md). An ordinary worker finishes in its own task. This page changes only with designs and milestones.

## What is decided

- **The design.** All screens of this version were final on 24 December: [fourth review](docs/design/mockups/2026-12-24-fourth-review/README.md) and [profiles and joining](docs/design/mockups/2026-12-24-profiles-and-joining/README.md). Gerrit's [design rules](docs/design/rules.md) come first for anything new.
- **The scope after this version.** Gerrit chose [all 17 common jobs](docs/design/common-activities.md) for the field MVP, before the first farm starts with real cattle. Ignus's version has two of them, weighing and vaccinating.
- **Stages.** [Alpha, field MVP, Beta and production](docs/plans/stages/README.md) each have a definition and a testing page. Alpha was stopped on 23 December, before its phone test. It is neither passed nor accepted, so don't start its rehearsal.
- **Branches.** Development holds all current work. A release under test runs from its own fixed branch. See [release stages](docs/plans/release-stages.md#branches).

## After 4 January

Take these up with what Ignus says. None of them is approved to build.

- [Joining a session together](docs/design/mockups/2026-12-24-join-a-session/README.md), which Gerrit chose for a later stage.
- Activities of a farm's own [with several fields](docs/architecture/activities.md#multi-field-custom-activities-under-review).
- [How strict each check is](docs/adr/0009-farm-verification.md), set by the farm owner. The [ranked list](docs/features/verification.md) has the methods.
- [Family trees](docs/adr/0005-cattle-parentage.md), and [bringing in a farm's own list](docs/research/README.md).
- Recovery after a phone is lost, and what [real farm data needs first](docs/architecture/sharing.md) in the online service.
- The [path to the stores](docs/plans/stages/2-field-mvp/mvp-to-stores.md), which waits for the business account.
