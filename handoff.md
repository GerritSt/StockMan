# Continue StockMan

**25 December 2026 | The field MVP.** Work from [development](https://github.com/GerritSt/StockMan/tree/development). Check the branch and local edits first. [Working rules](AGENTS.md) | [Living documents](docs/README.md) | [Changes since main](https://github.com/GerritSt/StockMan/compare/main...development)

## Start here

**A first version for Ignus on 4 January 2027 · Tested by computer, waiting for the phones.** On 24 December 2026 Gerrit reviewed the code design and said “Then you can start with the building”. App code gathers on `feature/ignus-version`. It goes into development only on Gerrit's yes.

**The other fifteen jobs · Built and tested by computer.** That evening Gerrit tried the app and wrote “I am not seeing the other activities in the ignus mvp, can you add those as wel”. Tasks 19 to 24 on the [task board](tasks/) added them. The older copy with weighing and vaccinating stays as it is, so 4 January does not depend on them.

| You want to | Read |
| --- | --- |
| See what is finished | The [build log](docs/build-log/README.md), one short page for each piece |
| Do Gerrit's own steps | [What Gerrit does before 4 January](docs/plans/stages/2-field-mvp/before-4-january.md) |
| Repair what a check found | [How a failure is repaired](docs/plans/release-stages.md#3-test) |
| Understand the code | [How the code is laid out](stockman/README.md), and the [code design](docs/plans/stages/2-field-mvp/mvp-code-design.md) for what is fixed |
| Test | [The test on 2 January](docs/plans/stages/2-field-mvp/test-on-2-january.md), with its twenty checks, and [how a release is tested](docs/plans/release-stages.md#3-test) |

**Next:** all seventeen common jobs are built, since 25 December. The copy to try is `test/v1.0.0-mvp.13`, with [settings](docs/build-log/settings-page.md), [photos](docs/build-log/photos.md), the whole app in Afrikaans and the new icon, and its [signed file](docs/releases/v1.0.0-mvp.13.md) is ready. Gerrit gets that file, so `stockman/test/old_farms/v5.jsonl` is never made again. The copy for the walk of 2 January is made on the evening of 1 January. `test/v1.0.0-mvp.12` still has the plain bull as its icon, `test/v1.0.0-mvp.11` also has the profile, `test/v1.0.0-mvp.10` has the first page of before and the medicine texts in English, `test/v1.0.0-mvp.9` is the one without the photos and Afrikaans, `test/v1.0.0-mvp.8` also without the old weights, and `test/v1.0.0-mvp.7` also without the simple features. It has [loading a list from Excel](docs/build-log/load-excel-list.md) and the [visit of the vet](docs/build-log/vet-visit.md), after Gerrit's yes on 25 December. Its [automatic tests pass](docs/releases/v1.0.0-mvp.7.md), run by the chat that built those two parts. `test/v1.0.0-mvp.6` is the same app without them. A chat that built none of that one tested it by computer and found [no failure](docs/releases/v1.0.0-mvp.6.md). The older copy `test/v1.0.0-mvp.2` weighs and vaccinates, its computer checks found [no failure](docs/releases/v1.0.0-mvp.2.md) either, and it is what Ignus gets if the new jobs fail a check on the phones. Never push to any of the nine. Gerrit's [steps](docs/plans/stages/2-field-mvp/before-4-january.md) on the laptop are done. On 27 December he put `mvp.13` on his own phone: it updated the older copy, and signing in with Google worked. He then does the walk with two phones on 2 January. Repairs on 3 January. Only invented cattle go in.

**Also asked on 25 December: the [simple features](docs/plans/stages/2-field-mvp/simple-features.md) still missing,** such as weaning, branding and fixing details. Gerrit agreed to the plan. [Eight small fixes](docs/build-log/small-fixes.md) are in Ignus's version, `feature/ignus-version`, and in the test copy `mvp.8`. [The settled animal's card](docs/build-log/fix-an-animal.md) is in there too. [Branding, castrating and dehorning](docs/build-log/crush-jobs.md) are columns in a session. [Weaning](docs/build-log/wean-calves.md) is one list in two parts, Going and Staying. [Round 24](docs/design/mockups/2026-12-25-account-and-records/README.md) is reviewed: the account folds open on the profile, and the records come out as one Excel file, for farmers only. Both [are](docs/build-log/account-page.md) [built](docs/build-log/records-out.md). [Round 25](docs/design/mockups/2026-12-25-control-of-the-file/README.md), control over its columns and sheets, is built too: a list with In the file and Left out. [One familiar feel](docs/build-log/one-familiar-feel.md) made the older screens like the newer ones. [Old weights with the cattle list](docs/build-log/old-weights.md) are in `feature/ignus-version` since that evening, after `mvp.8`. [Photos](docs/build-log/photos.md) of cattle, the farm and people are in there since 26 December, after `mvp.9`, for a copy that Gerrit wants that day. A plan for one way to pick groups comes after 2 January. No design waits for Gerrit now. The last feature goes in on the evening of 1 January.

**Any agent platform.** Read [Continue StockMan](docs/development/parallel-agents.md). An ordinary worker finishes in its own task. This page changes only with designs and milestones.

## What is decided

- **The design.** All screens of this version were final on 24 December: [fourth review](docs/design/mockups/2026-12-24-fourth-review/README.md) and [profiles and joining](docs/design/mockups/2026-12-24-profiles-and-joining/README.md). Gerrit's [design rules](docs/design/rules.md) come first for anything new.
- **The scope after this version.** Gerrit chose [all 17 common jobs](docs/design/common-activities.md) for the field MVP, before the first farm starts with real cattle. All of them are built since 25 December, and wait for the walk with two phones.
- **Stages.** [Alpha, field MVP, Beta and production](docs/plans/stages/README.md) each have a definition and a testing page. Alpha was stopped on 23 December, before its phone test. It is neither passed nor accepted, so don't start its rehearsal.
- **Branches.** Development holds all current work. A release under test runs from its own fixed branch. See [release stages](docs/plans/release-stages.md#branches).

## After 4 January

Take these up with what Ignus says. None of them is approved to build.

- [Joining a session together](docs/design/mockups/2026-12-24-join-a-session/README.md), which Gerrit chose for a later stage.
- Activities of a farm's own [with several fields](docs/architecture/activities.md#multi-field-custom-activities-under-review).
- [How strict each check is](docs/adr/0009-farm-verification.md), set by the farm owner. The [ranked list](docs/features/verification.md) has the methods.
- [Family trees](docs/adr/0005-cattle-parentage.md), and [bringing in a farm's own list](docs/research/README.md).
- Recovery after a phone is lost, and what [real farm data needs first](docs/architecture/sharing.md) in the online service.
- [Afrikaans in farmers' own words](docs/plans/afrikaans.md). The plan and the word page wait for Gerrit.
- The [path to the stores](docs/plans/stages/2-field-mvp/mvp-to-stores.md), which waits for the business account.
