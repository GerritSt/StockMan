---
title: StockMan stages side by side
summary: One folder per stage, with who it is for, what it does and how it is tested.
status: draft
share: false
updated: 2026-12-25
---

# StockMan stages side by side

Each stage has its own folder with two pages. The first defines the stage. The second says how it is tested.

| Stage | Definition | Testing |
| --- | --- | --- |
| 1 · Alpha v1.0.0 · ended | [What Alpha was](1-alpha/alpha.md) | [Its rehearsal, not run on a phone](1-alpha/alpha-testing.md) |
| 2 · Field MVP | [What the field MVP is](2-field-mvp/field-mvp.md) and its [draft build plan](2-field-mvp/mvp-build-plan.md) | [How the field MVP is tested](2-field-mvp/field-mvp-testing.md) |
| 3 · Beta | [What Beta is](3-beta/beta.md) | [How Beta is tested](3-beta/beta-testing.md) |
| 4 · Production | [What production is](4-production/production.md) | [How production is tested](4-production/production-testing.md) |

**The field MVP is the active stage.** On 23 December 2026 Gerrit ended Alpha without its phone test, because the design had moved on. What Alpha never proved on a phone is now [the first test of the field MVP](2-field-mvp/field-mvp-testing.md#one-person-one-phone).

**The goal is a Beta on the app stores that farmers can actually get.** See [the path from the first farm](2-field-mvp/mvp-to-stores.md).

**What is agreed.** On 21 December 2026 Gerrit agreed the four stages, their order and the core job for Alpha. On 22 December 2026 he decided that Beta is where the app goes on the stores for people to start using it. On 23 December he set the order inside the field MVP: a week on the first farm, adjustments, then other testers. He also agreed which [activities belong to each stage](#activities-by-stage). Everything else about the later stages is a proposal until he decides. Each page says which is which.

## What changes from stage to stage

| | Alpha | Field MVP | Beta | Production |
| --- | --- | --- | --- | --- |
| Who uses it | Gerrit and Ignus | Two people on Ignus's family farm, then two or three other farms | Anyone who joins the test | Any customer |
| Cattle | Invented | Real, after the safety checks pass | Real | Real |
| Phones | One | Two, one for each person. Both see the same herd. One person records in a session at a time and can hand it over. | Each farm's own phones | Any supported phone |
| Where records live | On the phone | On the phone and in the farm's account | The same, with tested backup and recovery | The same |
| How they get the app | Local install | The Demo app by hand for invented cattle. The real app through the store test channels, by invitation ([proposed](2-field-mvp/mvp-to-stores.md#the-path)). | Google Play test version, and Apple's TestFlight | Google Play and the App Store |
| Help from the founders | They are the testers | There on the first crush day, then on call | Normal support route | The same |
| The farm's own register | Not involved | Stays the official record | Kept beside StockMan (proposed) | StockMan can replace it |
| Question it answers | Does the job work? | Can a family run its cattle work on it for a week? | Do farmers start and come back without us? | Can a farm rely on it? |

## Activities by stage

Agreed by Gerrit on 22 December 2026 and changed by him on 23 December: the field MVP gets all 17 common jobs. Each stage keeps the activities of the one before. The [activity list](https://github.com/GerritSt/StockMan/blob/development/docs/research/livestock-activities.md) explains each choice. None of this approves building.

| Stage | Added here |
| --- | --- |
| Alpha | Weigh, vaccinate |
| Field MVP | The vaccine's expiry date, and 17 more jobs. Weaning and branding came in on 25 December 2026. The others are check ear tags, inspect, score body condition, deworm, check pregnancy, treat, dip, birth, death, buy, sell, move a group to another camp or an animal to another group, count, new tag, missing |
| Beta | No new job |
| Production | No new job |

## Rules for every stage

- **Checks add up.** A later stage repeats the earlier checks on its own build. A pass never carries over to a new build.
- **Four phases inside each stage.** Design, Build, Test and Review. Gerrit approves the design, code design and task plan together, and later the tested build. See the [release procedure](../release-stages.md).
- **A stage's feature list closes.** New features then go to a later stage, while agreed ones can still be designed. For the field MVP it stays open for now. See [how it is sorted](2-field-mvp/field-mvp.md#when-the-feature-list-closes).
- **Gerrit decides the next step.** He chooses advance, repeat or pause after reviewing the evidence with Ignus. See [how each stage ends](../roadmap.md#how-each-stage-ends).
- **One live scorecard.** The [release record](../release.json) holds the checks and results of the active stage. These folders explain a stage. They do not approve work or change its phase.

## Where to put things

| When you have | Put it in |
| --- | --- |
| A livestock activity Gerrit has assigned to a stage | The Activities section of that stage's definition |
| A change to who a stage is for, what it does or what it leaves out | That stage's definition, after Gerrit agrees |
| A test step, trial size or target | That stage's testing page |
| What works today against what the MVP needs | [Product experience](../product-experience.md) |
| An idea with no stage | [Nice-to-haves](../product-experience.md#nice-to-haves) |
| Results of a tested build | A dated report as described in the [release record](../roadmap.md#release-record) |
