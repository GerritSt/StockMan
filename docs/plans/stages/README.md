---
title: StockMan stages side by side
summary: One folder per stage, with who it is for, what it does and how it is tested.
status: draft
share: false
updated: 2026-12-22
---

# StockMan stages side by side

Each stage has its own folder with two pages. The first defines the stage. The second says how it is tested.

| Stage | Definition | Testing |
| --- | --- | --- |
| 1 · Alpha v1.0.0 | [What Alpha is](1-alpha/alpha.md) | [How Alpha is tested](1-alpha/alpha-testing.md) |
| 2 · Field MVP | [What the field MVP is](2-field-mvp/field-mvp.md) | [How the field MVP is tested](2-field-mvp/field-mvp-testing.md) |
| 3 · Beta | [What Beta is](3-beta/beta.md) | [How Beta is tested](3-beta/beta-testing.md) |
| 4 · Production | [What production is](4-production/production.md) | [How production is tested](4-production/production-testing.md) |

**What is agreed.** On 21 December 2026 Gerrit agreed the four stages, their order and the core job for Alpha. On 22 December 2026 he decided that Beta is where the app goes on the stores for people to start using it. He also agreed which [activities belong to each stage](#activities-by-stage). Everything else about the later stages is a proposal until he decides. Each page says which is which.

## What changes from stage to stage

| | Alpha | Field MVP | Beta | Production |
| --- | --- | --- | --- | --- |
| Who uses it | Gerrit and Ignus | Two people on Ignus's family farm, once they agree | Anyone who joins the test, after three invited farms (proposed) | Any customer |
| Cattle | Invented | Real, after the safety checks pass | Real | Real |
| Phones | One | Two, one for each person. Both see the same herd. One person records in a session at a time and can hand it over. | Each farm's own phones | Any supported phone |
| Where records live | On the phone | On the phone and in the farm's account | The same, with tested backup and recovery | The same |
| How they get the app | Local install | Not decided | Google Play test version, and Apple's TestFlight | Google Play and the App Store |
| Help from the founders | They are the testers | Present on the day | Normal support route | The same |
| The farm's own register | Not involved | Stays the official record | Kept beside StockMan (proposed) | StockMan can replace it |
| Question it answers | Does the job work? | Does it match a real working day? | Do farmers start and come back without us? | Can a farm rely on it? |

## Activities by stage

Agreed by Gerrit on 22 December 2026. Each stage keeps the activities of the one before. The [activity list](https://github.com/GerritSt/StockMan/blob/development/docs/research/livestock-activities.md) explains each choice. None of this approves building.

| Stage | Added here |
| --- | --- |
| Alpha | Weigh, vaccinate |
| Field MVP | Check ear tags, inspect an animal, score body condition, and the vaccine's expiry date |
| Beta, before the public step | Record a death, sell or send to slaughter |
| Beta | Deworm, dip or spray, count the herd |
| Production | Treat a sick or injured animal, check pregnancy |
| First after launch | Births, purchases, theft or loss, tagging or branding, moves, sorting into groups, weaning |

## Rules for every stage

- **Checks add up.** A later stage repeats the earlier checks on its own build. A pass never carries over to a new build.
- **Four phases inside each stage.** Design, Build, Test and Review. Gerrit approves the design, code design and task plan together, and later the tested build. See the [release procedure](../release-stages.md).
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
