---
title: Stage 2 · What the field MVP is
summary: One farm completes a real working day while its normal register stays in charge.
status: draft
share: true
updated: 2026-12-22
---

# Stage 2 · Field MVP

**Does the result match a real working day on one farm?** The field MVP is the first time a farmer uses StockMan on real cattle. The founders are there and the farm's normal register stays the official record.

**Agreed.** This stage follows Alpha, one person records at a time in a session, and the activities below. On 22 December 2026 Gerrit named Ignus's family farm as the first one and asked that two people there can work together in the app. On 23 December he chose [how](#two-people-one-herd). **Proposed.** Everything else on this page, including the pilot itself.

## Who it is for

Ignus's family farm, once the family has agreed to take part. Two people use the app, each on their own phone and with their own sign-in. Either can record at the crush and either can check the result that evening. A list of up to 100 cattle covers it.

## What it should do

1. **Find the right animal** from a list prepared for that farm and camp.
2. **Record once**, with weighing and vaccination kept separate.
3. **Catch costly mistakes** before saving, and correct them with a reason afterwards.
4. **Keep working** through lost signal, a restart and a slow phone.
5. **Share one herd between two people**, and keep it private to the farm. See [two people, one herd](#two-people-one-herd).
6. **Show what is left to do** before the cattle leave.
7. **Finish the spreadsheet** in one agreed layout, with nothing typed twice.

[Product experience](../../product-experience.md#mvp--one-complete-working-day) tracks each of these against what the app does today.

## Two people, one herd

**Agreed by Gerrit on 23 December 2026.** Both people see the same cattle and results, and either can run a session. One person records in a session at a time and can hand it over to the other. They can also run separate sessions in different camps. See [decision 0010](../../../adr/0010-shared-herd-handover.md). The details in the table are proposals.

| Moment | What happens |
| --- | --- |
| Joining | One person sets up the farm and invites the other, who signs in with their own account. |
| Before leaving signal | Each phone downloads the herd and shows **Ready without signal** with the time of the last update. |
| Recording without signal | Every result is saved on that phone under the name of the person signed in. The other phone cannot see it yet and says how old its information is. |
| Back in signal | Both phones send and receive by themselves. Each result shows who recorded it. |
| Taking over a session | The first person taps **Hand over** while both phones have signal. Everything saved is sent first, then the other phone continues with what is left. Without signal, the session stays on the phone that started it. |
| Same cattle in two sessions | With signal, the app warns before a second open session with the same animals and activity. Without signal it cannot know, so agree who does which camp before leaving. |
| Two results for one animal | Keep both and ask a person to check. Never drop one or count two doses as one without asking. |
| Correcting | Each person can correct a result with a reason. The original and both names stay visible. |

**Poor signal is the hard part.** Two phones without signal cannot warn each other. Both could show 0017 as not yet vaccinated and the animal could get two doses. No app can prevent that without a connection between the phones, so one recorder per session is the safe start.

**If both want to record in the same session.** The next step would be one activity per person, for example one weighs and the other vaccinates. Two phones then never record the same job for the same animal. That needs both to join in signal first. Anyone recording anything on either phone is the riskiest option and stays on the [later list](../../product-experience.md#nice-to-haves). Either change needs a new decision.

### When two phones change the herd

**Proposed.** Births, purchases, sales, deaths, moves and new tags change which animals the farm has, or where they are. Without signal, both people could change the same animal. The rule is to keep both records and ask a person to choose. Never drop one silently and never let the last phone to connect win.

| Both phones recorded | What the app does once they connect |
| --- | --- |
| Sold on one, moved on the other | Ask which is true. The animal stays in the herd, marked **To check**, until someone answers. |
| Moved to two different camps | Ask where it is now. Do not guess from the phones' clocks. |
| Sold or dead on one, weighed or vaccinated on the other | Keep the result in the animal's history. Ask only if the result is dated after the animal left. |
| The same birth or purchase twice | Ask if it is one animal or two. Twins are possible. |
| One tag number given to two animals, or two new tags to one | Keep both animals apart by their own ID and ask for the right tag. |

- **Either person can answer.** The choice, the name and both original records stay in the history.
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

This is the largest piece of building in the field MVP. The [business account](../../../adr/0002-business-account.md) already allows for it, so the agreed design does not have to change.

## Activities

**Agreed by Gerrit on 22 December 2026 and widened by him on 23 December**, from the [activity list](https://github.com/GerritSt/StockMan/blob/development/docs/research/livestock-activities.md). This sets the scope and does not approve building.

- **From Alpha:** weigh and vaccinate. Record the vaccine's expiry date with the product and batch.
- **Straight after Alpha:** print a finished session or save it as Word, next to Excel. The [design](../../../design/brief.md#when-something-goes-wrong-or-changes) is agreed.
- **New, animal by animal:** check ear tags, inspect an animal (such as hooves, eyes or udder), score body condition, deworm and check pregnancy.
- **New, on their own page:** treat, dip, birth, death, buy, sell, move, count, new tag and missing.

Gerrit chose to have all 17 jobs ready before the farm starts, knowing that it starts later. The [draft design](../../../design/common-activities.md) shows how each works and what is not settled. Births, purchases, sales and deaths change StockMan's own list. The farm's register stays the official record, and simple birth and pregnancy records are not full breeding management.

## What it leaves out

Two people recording in the same session at the same moment, store release, billing, full breeding management, forecasts, scales and readers, and moving the farm's whole register into StockMan. See the [trial boundaries](../../../product/prd.md#trial-boundaries).

## Before it starts

1. Alpha is accepted and Gerrit has approved the scope of this stage.
2. The [business account](../../../adr/0002-business-account.md), [design](../../../architecture/overview.md) and [data model](../../../architecture/data-model.md) have been reviewed before any backend work. Connect one job first, then prove independent weights and vaccinations.
3. [Farm access](../../../architecture/access.md), corrections, offline recovery, sync, backup and restore work with invented data. The [farm-wide checks](../../../features/verification.md) are confirmed.
4. The farm has consented and knows its own register stays in charge.
5. One named contact for farm support and one for technical problems, kept in private notes.

## Done when

Every row reconciles, nothing was retyped, the seven trial stories and the [field scorecard](field-mvp-testing.md#field-scorecard) pass, and the farmer wants to use it again. If the spreadsheet is right but the farmer would go back to paper, find out why before adding farms.

## To decide

- Do both people ever write results down at the same moment, or does one always write?
- Who sets up the farm and may remove the other person? Suggested: the farm's owner, with equal rights for both in everything else.
- Which phones do they have, and where on the farm is there signal?
- Which working day and which spreadsheet layout?
- How does the app get onto the two phones?
- Who may correct a weight during a session and after it closes?
- How long may a phone work without signal before it must check access again?

Next: [how the field MVP is tested](field-mvp-testing.md).
