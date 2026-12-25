---
title: Stage 2 · What the field MVP is
summary: Two people run one farm's cattle work on StockMan for a week, then more testers join.
status: draft
share: true
updated: 2026-12-25
---

# Stage 2 · Field MVP

**Can a family run its cattle work on StockMan for a week?** The field MVP is the first time farmers use StockMan on real cattle. The farm's normal register stays the official record.

## The goal

> For one week, two people on one farm record all their cattle work in StockMan, with or without signal. At the end the cattle and results match the farm's own register, nothing was typed twice, and they want to keep using it.

**Proposed** on 23 December 2026. The week also has to teach us what to repair before other testers join. The end goal is a [Beta on the app stores](mvp-to-stores.md).

**Agreed.** This is the active stage since 23 December 2026, when Gerrit ended [Alpha](../1-alpha/alpha.md) without its phone test. One person records at a time in a session, and the activities below are in. On 22 December 2026 Gerrit named Ignus's family farm as the first one and asked that two people there can work together in the app. On 23 December he chose [how](#two-people-one-herd), and set the path: a week on this farm, adjustments, other testers, then the store Beta. **Proposed.** Everything else on this page, including the pilot itself.

## Who it is for

Ignus's family farm, once the family has agreed to take part. Two people use the app, each on their own phone and with their own sign-in. Either can record at the crush and either can check the result that evening. A list of up to 100 cattle covers it. After the week and its repairs, two or three other farms join.

## Features

**Proposed,** except where a link shows the decision. In order of importance.

### Ready before the first farm's week

| | Feature | Why the week fails without it |
| --- | --- | --- |
| 1 | **Nothing is ever lost.** Every record is saved on the phone first, survives a restart and reaches the farm's account later. The account is backed up. | One lost record ends the trust. |
| 2 | **[Quick and easy start](#quick-and-easy-start).** The farm's cattle go in from the records it already keeps. | If the start is slow, nobody gets to the first job. |
| 3 | **One herd on two phones.** Two sign-ins, the same cattle and results, [one records and then hands over](#two-people-one-herd). | They work together. |
| 4 | **Works without signal,** and shows what has not been sent yet. Back in signal, it says what the other person changed and asks when two records differ. | Camps have poor signal. |
| 5 | **The herd list and animal card.** Find a tag and see its history. | Every job starts with the right animal. |
| 6 | **[Groups that move between camps](#groups-and-camps).** Every animal is in a numbered group, and the whole group moves. | This is how the farm works. |
| 7 | **Sessions in the new design.** Started from one or more groups. List and popup, several jobs, a dose confirmed on its own, corrections with a reason. | This is the work at the crush. |
| 8 | **[All 17 jobs](#activities).** | Gerrit decided this. Otherwise they go back to paper for part of the week. |
| 9 | **Finish and share.** Excel, Word or print. | The farm's register is still updated from it. |
| 10 | **Send a problem.** One button that sends a short note with the app version, never the cattle records. | A week of small annoyances is forgotten by the weekend. |

### Statistics, once recording is right

**Decided by Gerrit on 23 December 2026:** the MVP also gets statistics, but recording comes first. **Proposed:** these five, because the farm's own records can answer them without any extra typing.

| | What the farmer sees | Useful in the first week? |
| --- | --- | --- |
| 1 | **How many cattle, and where.** Total per group with the camp it is in, and what came in or left. A camp's total is the sum of the groups in it. | Yes |
| 2 | **What is still to do.** Cattle not yet weighed or vaccinated in the last round. | Yes |
| 3 | **What is coming up.** Slaughter dates still running, animals to check again, cows due to calve. | Yes |
| 4 | **The last weighing.** Average, lightest and heaviest per group. | Yes, after one weighing |
| 5 | **Gain since the weighing before.** Per animal and per group, in kg a day. | No. It waits for a second weighing, or for loading old weights before other testers join. |

- **Every number opens the cattle behind it.**
- **Every average says how many cattle it covers,** such as 62 of 80 weighed. A missing weight is never counted as zero.
- **A group's numbers follow the cattle in it today.** An animal that changes group takes its own weights along.
- **A correction changes the number.** Without signal, the page shows how old it is.
- **Not yet:** calving rates, comparisons between years, forecasts and estimated weights. They need more than a few weeks of records.

They are built last and must not hold up the farm's week. If recording is ready first, statistics arrive as an update.

### Ready before other testers

| | Feature | Why |
| --- | --- | --- |
| 11 | **Start without us.** Sign up, set up a farm, invite someone and bring in cattle from the most common kinds of farm records. | We are not on their farm. |
| 12 | **Farms never see each other,** and a removed person loses access. | More than one farm is now in the system. |
| 13 | **Leave.** Export everything and delete the account. | The stores require deletion, and it is fair. |
| 14 | **Privacy policy and a way to ask for help.** | Needed for the wider test channels. |

### Can wait

- **For Beta:** animal photos, separate reports for each cattle owner, help pages.
- **After that:** estimated weights, forecasts, a farm map that shows which cattle are in which camp, reminders sent to the phone, scales and tag readers. See the [later list](../../product-experience.md#nice-to-haves).

[Product experience](../../product-experience.md#mvp--one-complete-working-day) compares the core job with what the app does today.

## The foundation comes first

**Decided by Gerrit on 23 December 2026.** Build a good foundation while the feature list stays adjustable. The foundation is look, feel and flow, data capture, and setup.

| Part of the foundation | Features |
| --- | --- |
| Look, feel and flow | The new design for every screen, 5 and 7 |
| Data capture | 7, 8 and 9, and on one phone 1 and 4 |
| Setup | 2 and 6 |

Two phones on one herd (3), sending a problem (10), statistics and everything for other testers come after it. The [draft build plan](mvp-build-plan.md) cuts the foundation into 13 small pieces. A part of them, with sign-in, print and Word, makes a [first version for Ignus to play with](mvp-build-plan.md#ignuss-version-on-4-january) on 4 January 2027, with invented cattle. No building is approved.

## When the feature list closes

**The list stays open until Gerrit and Ignus have talked,** and has no closing date yet. Gerrit decided this on 23 December 2026. He also wants a moment after which new features go to the next stage. **Proposed** for sorting a new idea, now and later:

| A new feature | Where it goes |
| --- | --- |
| The first farm cannot finish its week without it, or a record could be lost or wrong | Field MVP |
| A stranger needs it to start or keep using StockMan without us | [Beta](../3-beta/beta.md) |
| A farm needs it before StockMan can replace its own register | [Production](../4-production/production.md) |
| Any other idea | The [later list](../../product-experience.md#nice-to-haves) |

How an agreed feature looks and works stays open for longer. After "Build it", a change to an approved screen is a [change request](../../release-stages.md#1-design).

## Quick and easy start

**Decided by Gerrit on 23 December 2026:** a quick start is very important for the MVP, and getting a farm's current data in must be really easy, for small and bigger farms. **Proposed:**

- **Use what the farm has.** Never ask for a list to be typed again if it can be read.
- **Show it before saving.** The number of cattle, and every row that could not be read or has a double tag. Nothing is dropped silently and nothing is guessed.
- **Start with little.** An ear tag is enough to begin. The rest can be filled in later.
- **Loading again** adds no doubles and overwrites nothing without asking.
- **Undo.** A load can be taken back until work has been recorded on those cattle.

| When | What a farmer can bring in |
| --- | --- |
| First farm's week | **Any Excel or CSV file as it is,** without a template. The app suggests what each column is and the farmer checks it. |
| First farm's week | **Cattle without a file.** Set the shared details once, then type one tag after another, or add an unknown tag at the crush. |
| Before other testers | Old weights with their dates, exports from the cattle programs the testers use, and a changed list loaded again. |
| Beta | AI suggests the columns when the app is unsure. A photo of a book page, only if typing proves too slow. |
| Production | Files from scales and tag readers, breed society records and links to national systems. |

The order comes from the [research on farm records](../../../research/onboarding-farm-data.md). Gerrit agreed that order on 23 December 2026. The [split into phases](../../../architecture/farm-data-loading.md) is a proposal. The app cannot load any list yet.

## Groups and camps

**A group is not a camp.** On 23 December 2026 Gerrit explained that cattle are split into groups, usually numbered 1 to 6, and that the whole group moves between camps. Ignus had asked for this, because his family's farm works this way. It confirms [decision 0004](../../../adr/0004-group-movements.md). He answered the first questions the same day. The other rules below are **proposed**.

- **A group starts as Group 1, Group 2 and so on, and the farmer can change its name.** Decided by Gerrit. A new name keeps the same cattle, camp and history.
- **Every animal is in one group.** Its camp is wherever its group is. Nobody types a camp on an animal.
- **Each group is in one camp at a time.** Two groups can share a camp. Gerrit assumes this until Ignus confirms it.
- **Moving a group** changes one thing, the group's camp. The cattle stay in their group.
- **Moving an animal** means giving it another group. If a few stay behind when a group moves, they first go to another group.
- **No animal stands apart from its group.** To keep a sick one separate, the farmer makes another group for it. Gerrit assumes this too until Ignus confirms it.
- **A calf** joins its mother's group. A bought animal gets a group when it is added.
- **Counting** is done per group. The app says how many should be there.
- **Sessions start from groups.** Several can be chosen, and the camp is only shown.
- **History keeps both.** An old weighing still shows the group and camp of that day.

### Putting the herd into groups the first time

Gerrit doesn't think the farm's cattle list shows groups, so 60 to 100 cattle must be sorted once. **Proposed:**

1. **Load the list.** All cattle arrive under **No group yet**, which the herd list shows with its number. If a list does have a group column, use it.
2. **Make the groups** and set the camp each one is in.
3. **Fill a group.** Open it, then tick cattle or type one tag after another. Save them together after seeing the number.
4. **Finish at the crush.** The rest can be done on the first crush day. Searching a tag that has no group yet offers to add it to the group being worked.

Cattle without a group are still in the herd and its total. They have no camp until they get a group. Nothing is guessed from breed, age or sex.

**The app cannot do this yet.** It keeps a camp and a group name on each animal, side by side, so the two can disagree. A group is only a word and has no camp of its own. No screen moves a group, and a session covers one camp. The [planned data model](../../../architecture/data-model.md#group-and-camp-history) already keeps groups, who is in them and where they stand as separate records, so building it is part of the first piece of work.

## Two people, one herd

**Agreed by Gerrit on 23 December 2026.** Both people see the same cattle and results, and either can run a session. One person records in a session at a time and can hand it over to the other. They can also run separate sessions with different groups. See [decision 0010](../../../adr/0010-shared-herd-handover.md). The details in the table are proposals.

| Moment | What happens |
| --- | --- |
| Joining | One person sets up the farm and invites the other, who signs in with their own account. |
| Before leaving signal | Each phone downloads the herd and shows **Ready without signal** with the time of the last update. |
| Recording without signal | Every result is saved on that phone under the name of the person signed in. The other phone cannot see it yet and says how old its information is. |
| Back in signal | Both phones send and receive by themselves. Each result shows who recorded it. A line says how many things the other person changed and whether one needs an answer. Gerrit [asked for this](../../../design/mockups/2026-12-23-no-signal-two-phones/README.md#result) on 23 December 2026. |
| Taking over a session | The first person taps **Hand over** while both phones have signal. Everything saved is sent first, then the other phone continues with what is left. Without signal, the session stays on the phone that started it. |
| Same cattle in two sessions | With signal, the app warns before a second open session with the same animals and activity. Without signal it cannot know, so agree who does which group before leaving. |
| Two results for one animal | Keep both and ask a person to check. Never drop one or count two doses as one without asking. |
| Correcting | Each person can correct a result with a reason. The original and both names stay visible. |

**Poor signal is the hard part.** Two phones without signal cannot warn each other. Both could show 0017 as not yet vaccinated and the animal could get two doses. No app can prevent that without a connection between the phones, so one recorder per session is the safe start.

**If both want to record in the same session.** On 23 December 2026 Gerrit [leaned to no](../../../design/mockups/2026-12-23-no-signal-two-phones/README.md#result), for now, because most farms have a single chute. He still has to confirm it. Later he wants a session that several people can join live, for example for inspections. The next step would be one activity per person, for example one weighs and the other vaccinates. Two phones then never record the same job for the same animal. That needs both to join in signal first. Anyone recording anything on either phone is the riskiest option and stays on the [later list](../../product-experience.md#nice-to-haves). Either change needs a new decision.

### When two phones change the herd

**Proposed.** Gerrit tried it in a design round on 23 December 2026 and called it “quite good for this”. Births, purchases, sales, deaths, moves and new tags change which animals the farm has, or where they are. Without signal, both people could change the same animal. The rule is to keep both records and ask a person to choose. Never drop one silently and never let the last phone to connect win.

| Both phones recorded | What the app does once they connect |
| --- | --- |
| Sold on one, given another group on the other | Ask which is true. The animal stays in the herd, marked **To check**, until someone answers. |
| One group moved to two different camps | Ask where the group is now. Do not guess from the phones' clocks. |
| One animal put in two different groups | Ask which group it is in now. |
| The group moved on one, an animal taken out of it on the other | Keep both. They do not contradict each other. |
| Sold or dead on one, weighed or vaccinated on the other | Keep the result in the animal's history. Ask only if the result is dated after the animal left. |
| The same birth or purchase twice | Ask if it is one animal or two. Twins are possible. |
| One tag number given to two animals, or two new tags to one | Keep both animals apart by their own ID and ask for the right tag. |

- **The farmer and the foreman are both asked, and the first answer counts.** Gerrit's idea on 24 December 2026. The choice, the name and both original records stay in the history.
- **The rest of the work carries on.** Only the animals in question wait. Herd counts show how many are to check.
- **An open session keeps its list.** An animal that was sold or died stays on it, marked as gone, and no longer counts as missing.
- **Before a sale, death or move without signal**, show when the phone last heard from the farm.

### What the app does today

| Needed | Today |
| --- | --- |
| Two sign-ins on one farm | Not possible. Each farm belongs to one sign-in. |
| Results on both phones | Not possible. Activity results stay on the phone that recorded them. |
| Two phones without signal that match afterwards | Proven only in a [separate experiment](../../../architecture/sync.md) with two simulated phones and invented results. The app does not use it yet. |
| Passing a session on | Not possible. |
| Groups that move between camps | Not possible. See [groups and camps](#groups-and-camps). |

This is the largest piece of building in the field MVP. The [business account](../../../adr/0002-business-account.md) already allows for it, so the agreed design does not have to change.

## Activities

**Agreed by Gerrit on 22 December 2026 and widened by him on 23 December**, from the [activity list](https://github.com/GerritSt/StockMan/blob/development/docs/research/livestock-activities.md). This sets the scope and does not approve building.

- **Already in the app:** weigh and vaccinate. Record the vaccine's expiry date with the product and batch.
- **Added by Gerrit on 25 December:** wean and brand. They still need a design, with other [simple features](simple-features.md).
- **Next to Excel:** print a finished session or save it as Word. The [design](../../../design/brief.md#when-something-goes-wrong-or-changes) is agreed.
- **New, animal by animal:** check ear tags, inspect an animal (such as hooves, eyes or udder), score body condition, deworm and check pregnancy.
- **New, on their own page:** treat, dip, birth, death, buy, sell, move, count, new tag and missing.

Gerrit chose to have all 17 jobs ready before the farm starts, knowing that it starts later. The [draft design](../../../design/common-activities.md) shows how each works and what is not settled. Births, purchases, sales and deaths change StockMan's own list. The farm's register stays the official record, and simple birth and pregnancy records are not full breeding management.

## Left over from Alpha

Weigh and vaccinate, the outstanding list, corrections, skips and the Excel export are built and passed tests by computer. Their screens change to the new design. These agreed parts were never built:

- **Open sessions first on Home.** Part of the new design's opening page.
- **Edit or discard an open session.** Agreed on 22 December 2026. It belongs with sessions, feature 7.
- **Custom activities with several fields.** Gerrit chose them for the product. Whether the first farm's week needs them is still to decide.

## What it leaves out

Two people recording in the same session at the same moment, a public store release, billing, full breeding management, forecasts, scales and readers, and moving the farm's whole register into StockMan. See the [trial boundaries](../../../product/prd.md#trial-boundaries).

## Before it starts

1. Gerrit has approved the scope of this stage, then its design, code design and task plan together.
2. The [business account](../../../adr/0002-business-account.md), [design](../../../architecture/overview.md) and [data model](../../../architecture/data-model.md) have been reviewed before any backend work. Connect one job first, then prove independent weights and vaccinations.
3. [Farm access](../../../architecture/access.md), corrections, offline recovery, sync, backup and restore work with invented data. The [farm-wide checks](../../../features/verification.md) are confirmed.
4. The farm has consented and knows its own register stays in charge.
5. The app reaches both phones through the [store test channels](mvp-to-stores.md#the-path).
6. The farm's cattle list is loaded and checked against the register together with the family.
7. One named contact for farm support and one for technical problems, kept in private notes.

## Done when

The first farm's week meets [the goal](#the-goal), the repairs are out, and the other testers pass [their checks](field-mvp-testing.md#step-4--other-testers). If the records are right but the family would go back to paper, find out why before adding farms. Gerrit then decides whether to open the [Beta](../3-beta/beta.md).

## To decide

Gerrit takes the questions for Ignus to him in the new year, around 4 January 2027. Until then the assumptions above stand.

- Does the farm have one chute, or do both people ever write results down at the same moment?
- Who sets up the farm and may remove the other person? Suggested: the farm's owner, with equal rights for both in everything else.
- Is the second phone an iPhone? Ignus has an Android phone. And where on the farm is there signal?
- Which week has a day when the cattle come through the crush?
- How many groups does the farm have? Do two groups ever share a camp, and is an animal ever kept apart from its group for a while?
- What is in their Excel list? See the [questions for the first farm](../../../research/onboarding-farm-data.md#questions-for-the-first-farm): its headings and sheets, sold and dead cattle, and weights with dates. Gerrit doesn't think it shows groups. Can the family write down who is in which group before the week?
- Which business [publishes the app](mvp-to-stores.md#business-account)?
- Who are the other testers?
- Does the first farm's week need custom activities with several fields?
- Who may correct a weight during a session and after it closes?
- How long may a phone work without signal before it must check access again?

Next: [how the foundation is built](mvp-build-plan.md), [how the field MVP is tested](field-mvp-testing.md) and [from the first farm to the app stores](mvp-to-stores.md).
