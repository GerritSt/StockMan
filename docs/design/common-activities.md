---
title: Common farm jobs on the first farm
summary: Which 17 cattle jobs the first farm version covers, how each one works and what is not settled.
status: living
share: true
updated: 2026-12-25
---

# Common farm jobs

**Being built.** On 23 December 2026 Gerrit chose all 17 jobs before the first farm starts. The day before he had asked to get all the common activities ready, because nobody knows yet which ones the first farm does most. The [study](https://claude.ai/artifact/VZBe88vmyZgSPAHP4hY5V3) ([source](mockups/common-activities.html)) lets you try all 17 with invented cattle. On 24 December 2026 he asked to add them to [the version for Ignus](../plans/stages/2-field-mvp/mvp-code-design.md#the-other-common-jobs), with the newer screens he reviewed in [round 17](mockups/2026-12-24-fourth-review/README.md). Where this page and those screens differ, the screens count.

## What the first farm version has

**17 jobs.** They cover the yearly routine and everything that changes how many cattle there are or where they stand.

| Job | Stage before | Agreed on 23 December |
| --- | --- | --- |
| Weigh, vaccinate | Alpha | No change |
| Ear tags, body condition, inspect | Field MVP | No change |
| Deworm, dip, count, death, sell | Beta | **Field MVP** |
| Treat, pregnancy check | Production | **Field MVP** |
| Birth, buy, move (also between groups), new tag, missing | First after launch | **Field MVP** |

**Next.** On 25 December 2026 Gerrit asked for weaning and branding too. They are planned with castrating and dehorning in the [simple features](../plans/stages/2-field-mvp/simple-features.md).

**Still later.** Bulls and mating, artificial insemination, disease tests, transport papers, feed, water and grazing keep their agreed stage. See the [activity list](../research/livestock-activities.md).

**What it costs.** Twelve jobs move forward, so the first farm starts later. Ten of the seventeen need their own page. Full breeding management stays out. Births and pregnancy checks enter only in this simple form. The farm's own register stays the official record.

**Suggested building order.** Each group can be tested before the next.

1. **At the crush.** Ear tags, condition, inspect, deworm and pregnancy, inside the existing session.
2. **Cattle that come and go.** Birth, death, buy, sell, missing and new tag.
3. **The rest.** Treat with its follow-up, dip, move and count.

## How it works

Seven jobs happen animal by animal in a session. Ten open straight from Activities or from the **+** on an animal. Each of those is one page with one button that names what it will record.

| Job | What the farmer enters | What changes |
| --- | --- | --- |
| Weigh, vaccinate | As in the [Alpha design](brief.md) | Nothing new |
| Ear tags | Readable, damaged or missing | Nothing. Offers New tag. |
| Condition | 1 to 5 | Nothing |
| Pregnancy | Pregnant, not pregnant or unsure, and a due month if known. Asked for cows and heifers only. | The animal shows In calf |
| Inspect | Body part, OK or check again, note | Nothing |
| Deworm | Bottle details, dose and days without slaughter once. Then one confirmation per animal. | A slaughter date on the animal |
| Treat | Problem, product, dose, days without slaughter, when to check again | A slaughter date and a reminder under Due |
| Dip | Group, product, days without slaughter. Untick any animal that was not dipped. | A slaughter date on each |
| Birth | Mother, then sex, tag and weight of each calf. A calf can have no tag yet or be born dead. | Live calves join the mother's group |
| Death | Animal and cause | Leaves the herd, history stays |
| Buy | Seller, tags, group | Joins the herd |
| Sell | Cattle, buyer, price if known | Leaves the herd, history stays |
| Move | A whole group to a camp, or some cattle to another group | Shows both camp totals first |
| Count | One tap per animal | Nothing. A short count offers a list to find who is missing. |
| New tag | Animal and new number | Same animal and history |
| Missing | Animal, last seen, case number if any | Stays in the herd, marked missing, until found |

## Rules these pages keep

- **Nothing on the wrong animal.** The button repeats the tag, such as **Save 20 ml for 17**. An exact tag comes first in a search. A tag already in the herd is refused, and 042 warns that 0042 exists.
- **No dose nobody confirmed.** In a session a dose has its own page. Dip is the one group record, and its button names how many cattle.
- **Sales show slaughter dates.** An abattoir sale with an active date warns and needs a tick. It does not block, like the expired bottle. The page says the dates come only from treatments recorded in StockMan. It never calls an animal safe.
- **A count never changes the herd.** The expected number appears only after saving, so it cannot steer the count.
- **Undo straight after saving.** The undone entry stays in the change log.

## The look

The header, icon bar and colours come from Gerrit's original home page on the `dev` branch: StockMan in bold green on cream and one search icon. They follow the proposed [Simple look](brief.md#simple-look).

**Changed after Gerrit's comment on 22 December 2026.** He said it was no longer evident what was happening on the screens. Now the title names the task, a small line gives place and progress, every group and number has a heading, and each history entry starts with the job. A button that cannot be used yet names what is missing. Skipped work is never counted as done. The five icons at the bottom have their names, which the simple look does not ask for. Gerrit has not reviewed this version.

## Not settled

- **Two people without signal.** Both could sell, move or tag the same animal. The [proposed rule](../plans/stages/2-field-mvp/field-mvp.md) keeps both records and asks a person. When these screens are redrawn, they need a **To check** mark on the animal, the number to check beside each herd count, and the time the phone last heard from the farm on a sale, death or move without signal.
- **Loading the spreadsheet again** must not bring back sold or dead cattle, or remove births and purchases recorded in the app.
- **Correcting later.** Undo works only right after saving. A later correction should follow the agreed Correct with a reason. It is not drawn for these pages.
- **Interruptions.** The study forgets everything on reload and does not draw a failed save. The [Alpha design](brief.md) still decides both.
- **Groups.** The study treats Cows, Bulls and Young stock as groups under [decision 0004](../adr/0004-group-movements.md). On 23 December 2026 Gerrit said that groups are usually numbered, 1 to 6, so the redrawn screens should show Group 1, Group 2 and so on.
- **Slaughter dates and medicine records** need checking with a vet before real use.

## Checked

69 checks in Chromium at 360 by 740 pixels on 22 December 2026 passed. They covered every job in the study, twins, a duplicate and a similar tag, an abattoir sale with an active date, a short count, undo and an expired bottle. Nothing was tested on a phone or by a farmer.
