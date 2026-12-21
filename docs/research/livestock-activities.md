---
title: What livestock farmers do
summary: Every regular livestock job, what the farmer records for it and a proposed product stage for Gerrit to decide.
status: draft
share: true
updated: 2026-12-22
---

# What livestock farmers do

**Question.** Which jobs do livestock farmers do, and at which product stage should StockMan support each one?

**Decided by Gerrit on 22 December 2026.** Beta is when the public gets the app through the stores. Recording deaths and sales must be ready before that public step. Births, purchases and moves come after Production launches, which is what "after launch" means in this list. **Every other stage below is still a proposal**, apart from weighing and vaccinating in Alpha. Nothing here changes the [active release](../plans/release.json) or approves building. The list covers cattle in full, because the first customer is a commercial beef farmer in South Africa. Jobs that only other livestock need are in [their own table](#sheep-goats-pigs-and-dairy).

## The short version

| Proposed stage | Activities | Why here |
| --- | --- | --- |
| **Alpha** | Weigh, vaccinate | Already agreed. |
| **Field MVP** | Check ear tags, inspect an animal, score body condition | They only add information, so the custom forms already designed can hold them. |
| **Beta, before the public joins** | Record a death, sell or send to slaughter | Decided. Animals that left the farm drop off the list. |
| **Beta** | Deworm, dip, count the herd | Proposed. They give a farmer a reason to come back between weighings. The public step need not wait for them. |
| **Production** | Treat a sick animal, check pregnancy | Proposed. Each needs a follow-up date the farmer can rely on. |
| **After launch, first** | Birth, purchase, theft or loss, tag or brand, move, wean | They change which animals the farmer has, or where. The farmer's own spreadsheet stays the register for these until then. |
| **After launch, later** | Mating, artificial insemination, bull tests, castration, dehorning, disease tests, feed, water, grazing and more | Useful, but each needs a farmer who asks for it. |

**What the decision means.** A sold or dead animal no longer shows up as missing at the end of a session. New calves, bought animals and moves still come from the farmer's spreadsheet, so the farmer keeps reloading the list. That reload must not bring back an animal already recorded as sold or dead. Treating a sick animal is still proposed for Production, so in Beta the sale page must say that it only knows about treatments recorded in StockMan. It must never call an animal safe to slaughter.

**One gap affects vaccination in the Field MVP.** South Africa's July 2026 foot-and-mouth rules define a vaccination history as a digital record with the date, product, batch number **and expiry date** [1]. The current design asks for product and batch only. Add the expiry date before real farm records are used.

## How to read the tables

| Word under "Screens" | Meaning |
| --- | --- |
| Same | The recording screens already designed can hold it, with a different form. |
| Extended | The same screens plus something new, such as a follow-up date. |
| Own page | It changes the herd, creates an animal or covers a whole group, so it needs its own page and checks. |
| Not at the crush | A farm record that has nothing to do with going through animals one by one. |

A dagger (†) marks a job or timing taken from general farming knowledge, without a source checked for this note. Ask Ignus about those first.

## Cattle

### Health

| Activity | When | What the farmer records | Screens | Proposed stage |
| --- | --- | --- | --- | --- |
| Vaccinate | On a yearly plan made with the vet. Calves from about three months [2] | Animal, date, product, batch, expiry | Same, plus expiry | Alpha, expiry in Field MVP |
| Vaccinate heifers against brucellosis | Required by law. The S19 vaccine is given once, at 4 to 8 months [3] | As above, with the heifer's age | Extended with an age check | After launch, later |
| Deworm | Around weaning and before mating, or when parasites build up [2] [4] | Product, dose, date, days before slaughter is allowed | Same as vaccination, plus dose | Beta |
| Dip or spray for ticks, lice and flies | Often weekly in spring and on new pasture [4] | Animals or group, product, date | Same, or once for the group | Beta |
| Inspect an animal, such as hooves, eyes or udder † | When something looks wrong | The finding and a note | Same, custom form | Field MVP |
| Treat a sick or injured animal | When needed | Reason, product, dose, date, end of the withdrawal period (the wait before slaughter), next check | Extended with a follow-up | Production |
| Test for brucellosis or tuberculosis | When buying cattle or with the vet [3] | Sample number, result, date | Extended, the result comes later | After launch, later |
| Isolate new or sick animals | On arrival or suspected disease [3] | Animals, start, release | Own page | After launch, later |
| Find the cause of a death | When an animal dies unexpectedly † | Cause and vet's finding | Part of the death page, optional | Beta |

### Breeding and calves

| Activity | When | What the farmer records | Screens | Proposed stage |
| --- | --- | --- | --- | --- |
| Test bulls for fertility | 30 to 60 days before mating [5] | Bull, result, date | Same, custom form | After launch, later |
| Put bulls with cows, and take them out | A season of about 42 days for heifers and 63 for cows [5] | Bulls, group, dates | Own page | After launch, later |
| Artificial insemination | In the breeding season | Cow, semen, date | Own page | After launch, later |
| Check pregnancy | 30 to 60 days after the season [5] | Pregnant, not pregnant or unsure, expected date | Extended with a follow-up | Production |
| Watch cows close to calving | Daily in the season [2] | Cows to watch, problems | Extended with a due list | After launch, later |
| Record a birth | At birth. One source weighs calves within three days [5] | Mother, date, sex, one or more calves, problems | Own page | After launch, first |
| Castrate | Best before two months [6] | Calf, method, date | Same, custom form | After launch, later |
| Dehorn | Hot iron at three to six weeks [7] | Calf, method, date | Same, custom form | After launch, later |
| Wean | At six to nine months [5] | Calf, mother, date, weight | Own page | After launch, first |
| Choose heifers to keep and cows to cull | At weaning and after pregnancy checks [2] [5] | Keep, sell or cull, and the reason | Extended | After launch, later |

### Identity and numbers

| Activity | When | What the farmer records | Screens | Proposed stage |
| --- | --- | --- | --- | --- |
| Check ear tags | Whenever cattle are handled † | Readable, damaged or missing | Same, custom form | Field MVP |
| Tag, or replace a tag | Early in life or when lost | Old tag, new tag, date | Own page | After launch, first |
| Brand or tattoo | Cattle must be marked by six months, and bought animals within 14 days [8] [9] | Mark, date | Same as tagging | After launch, first |
| Count the herd | At least monthly [10] | Number or tags seen, difference, camp | Small own page | Beta |
| Sort animals into groups † | After weighing or weaning | Animals, new group | Own page | After launch, first |

### Growth and condition

| Activity | When | What the farmer records | Screens | Proposed stage |
| --- | --- | --- | --- | --- |
| Weigh | At birth, weaning and during growth [5] | Animal, weight, date | Already designed | Alpha |
| Score body condition | Before calving, at calving, mating and weaning, from 1 to 5 [11] | Animal or group, score | Same, custom form | Field MVP |

### Buying, selling and losses

| Activity | When | What the farmer records | Screens | Proposed stage |
| --- | --- | --- | --- | --- |
| Buy or receive animals | When needed | Seller, animals, date, health papers | Own page | After launch, first |
| Sell or send to slaughter | After weaning or finishing | Buyer, animals, date, weight, price | Own page, checks the withdrawal period | Beta, decided |
| Write the sale and transport papers | At every sale, and when someone else moves the stock on a public road [12] [13] | Seller, buyer, animals, route, vehicle | Made from the sale or move | After launch, later |
| Record a death | When it happens | Animal, date, cause | Own page | Beta, decided |
| Report theft or a missing animal | When a count is short | Animal, last seen, police case number | Own page | After launch, first |

### Camps, feed and water

| Activity | When | What the farmer records | Screens | Proposed stage |
| --- | --- | --- | --- | --- |
| Move a group to another camp | As grazing requires | Group, from, to, date, headcount | Own page that shows both totals | After launch, first |
| Put out licks and feed | A summer lick from November to April and a winter lick from May to October in one North West plan [5] | Camp or group, product, amount | Not at the crush | After launch, later |
| Check water, fences and pumps † | Daily or weekly | Camp, problem, fixed or not | Not at the crush | After launch, later |
| Judge the grazing and rest a camp | Through the growing season [11] | Camp, days grazed, animals | Not at the crush | After launch, later |
| Record rainfall † | After rain | Camp, millimetres | Not at the crush | After launch, later |
| Order feed and medicine, and track what is left | Before winter and before a job [5] | Item, amount, batch, expiry | Not at the crush | After launch, later |
| Plan the year | Before the breeding season [2] | Jobs and dates | Not at the crush | After launch, later |

## Sheep, goats, pigs and dairy

Other species are [a later idea](../plans/product-experience.md#nice-to-haves), so these are all **not planned** for now. Sheep and goat farmers also do most of the cattle jobs above.

| Activity | Livestock | What the farmer records |
| --- | --- | --- |
| Shear, and class the wool or mohair [14] [15] | Sheep, Angora goats | Group, date, weight and class of the clip |
| Crutch (trim wool around the tail) [14] [15] | Sheep, Angora goats | Group, date |
| Dock tails [14] | Sheep | Lambs, date |
| Trim hooves and treat foot problems [14] | Sheep, goats | Animals, finding, treatment |
| Score eyelid colour to decide which animals to deworm † | Sheep, goats | Animal, score, dosed or not |
| Scan for twins and group ewes by result [2] | Sheep, goats | Ewe, number expected |
| Record lambing or kidding, and hand-rear orphans [14] | Sheep, goats | Mother, young, losses |
| Control and record predator losses [14] | Mostly sheep and goats | Date, animals lost |
| Record litters and move piglets between sows † | Pigs | Sow, born alive, weaned |
| Milk, test milk and dry off cows † | Dairy | Cow, litres, result, date |

## What the law adds

- **In force.** The [July 2026 foot-and-mouth measures](https://www.gov.za/sites/default/files/gcis_document/202607/54969gon7668.pdf) require individually identified animals and an up-to-date register on farms that are vaccinated, infected or suspected. Movements need a permit or an equivalent system. A correction notice is reported to replace this gazette with number 54972. We have not read that version.
- **Draft.** The [October 2026 identification rules](https://www.gov.za/sites/default/files/gcis_document/202610/55507reg12056gon7993.pdf) propose tagging calves before six months and recording births, deaths, arrivals, departures and treatments. They were published for 90 days of comment. If they pass, the "after launch, first" group becomes more urgent.
- **Check first.** This is product research. Confirm the rules with a vet or adviser before StockMan claims to meet any of them.

## How sure is this?

- **Evidence.** The list comes from South African government, industry and farming press sources. AgriWebb's [published record types](https://help.agriwebb.com/en/articles/3173701-mobile-app-vs-web) were used to look for gaps. Web pages were read through a summarising tool. The foot-and-mouth definition of a vaccination history was checked as a quotation.
- **Timing varies.** Dates depend on region, rainfall and breeding season. Some sources are from 2008 and 2010.
- **Not known.** No farmer has said how often each job happens or which one hurts most. The stages come from the agreed roadmap and from how much each job needs beyond the current screens.

**Next test.** Show Ignus the short version. Ask which three jobs his family did most in the past year, and which one they would drop paper for next. Move jobs between stages on his answer.

## Sources

Checked on 22 December 2026.

1. [Foot-and-mouth control measures, Gazette 54969, July 2026](https://www.gov.za/sites/default/files/gcis_document/202607/54969gon7668.pdf), definition of vaccination history and clauses 11, 12 and 14
2. [Herd health and production plan, Farmer's Weekly](https://www.farmersweekly.co.za/farming-tips/how-to-livestock/a-herd-health-and-production-management-plan/)
3. [A dozen things about bovine brucellosis, Department of Agriculture](https://old.dalrrd.gov.za/docs/media/A%20dozen%20things%20you%20must%20know%20about%20bovine%20Brucellosis.pdf)
4. [How and when to dip, deworm and vaccinate, Farmer's Weekly](https://www.farmersweekly.co.za/farming-tips/how-to-livestock/how-and-when-to-dip-deworm-and-vaccinate-your-cattle)
5. [Beef cattle management programme, North West Department of Agriculture](https://dard.nwpg.gov.za/wp-content/uploads/2022/05/Beef-cattle-management-program.pdf)
6. [Castrating your beef calves, Farmer's Weekly](https://www.farmersweekly.co.za/farming-tips/how-to-livestock/castrating-your-beef-calves/)
7. [Dehorning beef cattle, Farmer's Weekly](https://www.farmersweekly.co.za/farming-tips/how-to-livestock/dehorning-beef-cattle/)
8. [Identification of animals, Department of Agriculture, 2008](https://old.dalrrd.gov.za/vetweb/Animal%20Identification/Identification%20of%20animals_Feb2008_Web.pdf)
9. [Animal identification laws, Farmer's Weekly](https://www.farmersweekly.co.za/farming-tips/how-to-livestock/understanding-south-africas-animal-identification-laws)
10. [How to be a good stockman, Farmer's Weekly](https://www.farmersweekly.co.za/uncategorized/how-to-be-a-good-stockman/)
11. [Beef cattle management, Department of Agriculture](https://old.dalrrd.gov.za/doaDev/sideMenu/animalAndAquacultureProduction/docs/Beef%20Cattle%20Management.pdf)
12. [Stock Theft Act section 6, sale document](https://www.acts.co.za/stock-theft-act-1959/6__document_of_identification_)
13. [Stock Theft Act section 8, removal certificate](https://www.acts.co.za/stock-theft-act-1959/8__stock_or_produce_driven__co)
14. [Sheep code of best practice, BKB](https://bkb.co.za/assets/House-of-fibre/codeofbestpracticemanual.pdf)
15. [Angora goat management plan](https://angoras.co.za/angora-goat-management-plan)

Related: [Activities at the kraal](../features/activities.md) · [Roadmap](../plans/roadmap.md) · [Kraal workflows](kraal-workflows.md) · [Activity templates](activity-templates.md)
