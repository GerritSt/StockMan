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

**What is agreed.** On 21 December 2026 Gerrit agreed the four stages, their order and the core job for Alpha. Everything else about the later stages is a proposal until he decides. Each page says which is which.

## What changes from stage to stage

| | Alpha | Field MVP | Beta | Production |
| --- | --- | --- | --- | --- |
| Who uses it | Gerrit and Ignus | One farm that has agreed to try it | Three invited farms (proposed) | Any new customer |
| Cattle | Invented | Real, after the safety checks pass | Real | Real |
| Phones | One | A second phone can read received results. One person records at a time. | Each farm's own phones | Any supported phone |
| Where records live | On the phone | On the phone and in the farm's account | The same, and they survive updates | The same, with tested backup and recovery |
| How they get the app | Local install | Not decided | Closed test channel (proposed) | Public store |
| Help from the founders | They are the testers | Present on the day | Support on request only | Normal support route |
| The farm's own register | Not involved | Stays the official record | Not decided | The farmer decides |
| Question it answers | Does the job work? | Does it match a real working day? | Do farmers come back without us? | Can a stranger rely on it? |

## Rules for every stage

- **Checks add up.** A later stage repeats the earlier checks on its own build. A pass never carries over to a new build.
- **Three steps inside each stage.** Design, development and testing, each with a stop. See the [release procedure](../release-stages.md).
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
