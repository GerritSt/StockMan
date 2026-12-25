---
title: Stage 2 · Old weights from the farmer's list
summary: How old weights come in with the cattle list, what the farmer sees when something is odd, and what fits before 1 January.
status: living
share: true
updated: 2026-12-25
---

# Old weights from the farmer's list

**Gerrit asked for this on 25 December 2026,** as a part of getting a farm's data in at the start: "Is this old weights from excel a part of data importation for intial onboarding into the app? if so yes lets do it". He agreed the same day to draw three versions of this plan. They are in [round 27](../../../design/mockups/2026-12-25-old-weights/README.md), and he picked **Your sheet** that evening. [It is built](../../../build-log/old-weights.md), and in Ignus's version since the same evening, on his words "Bring old weights in".

**Today** [loading a list](../../../build-log/load-excel-list.md) finds the weight columns, counts them and leaves them out. This is the first part of [phase 2 of the loading](../../../architecture/farm-data-loading.md#phase-2--before-other-testers). The other parts of phase 2 stay out, and none of them is needed for this one.

## One flow

Nothing new to find. The farmer adds cattle from an Excel list as today, and the weights come along.

1. **Choose the file and the sheets.** As today.
2. **Check the columns.** A weight column now also needs its day. The app reads it from the heading, such as Gewig 12/11/2025, or from a date column beside it. When there is none, it asks.
3. **Before you load.** The page also counts the old weights, on how many days, and what needs a look.
4. **Load.** The cattle and their weights are saved together, or nothing is.

**A farm whose cattle are in already** loads the same file again, or another one. No animal is added twice. The page then says, for example, "0 new cattle, 214 old weights".

## What lists look like

| In the list | Before 1 January |
| --- | --- |
| One weight column, with the day in the heading, in a column beside it, or nowhere | Yes |
| Several columns, one for each weighing day | Yes |
| A sheet with a row for each weighing: tag, day, kg | Yes, but it goes in last. It is the part that waits when time runs short. |

**This is assumed.** Nobody has seen the list of the first farm. The [research](../../../research/onboarding-farm-data.md#what-a-real-excel-file-looks-like) expects a column for every weighing, and scales and other programs give a row for each. StockMan's own file with all records has such a sheet too, so it could then be loaded back.

## When something is not right

The app never changes or fills in a number. What has a question waits, and everything else loads. Questions can be answered later under Needs attention, as today.

| In the list | What the farmer sees |
| --- | --- |
| **No day for a column** | "When were these weighed?" The farmer picks the day, keeps the column as a note on the animal, or leaves it out. |
| **Only a month or a year,** such as Mrt 2025 | The same question. The app doesn't make it 1 March by itself. |
| **12/11 without a year** | The same question, with the last 12 November that has passed as the first answer |
| **A day after today, or before the animal was born** | It waits, with the reason |
| **Not a weight,** such as "siek" or a dash | It stays out, and the page says how many |
| **An odd weight** | A question for each, on its own cell of the sheet. It shows the tag, the day and the weights around it, with Leave it out or Load it as it is. |
| **A tag that isn't in the herd** | One question: leave its weights out, or add it as an animal. Cattle that the list calls sold or dead stay out, with their weights. |
| **The same weighing twice** | The same animal, day and weight counts once, without a question |
| **Two different weights for one animal on one day** | A question with both. A weight that was typed in StockMan on that day stays, whatever the list says. |

**Odd means** above 1500 kg, as for a first weight today, or less than half of the weight before it. The second rule is new and was not tried on real herds. A wrong digit such as 384 for 348 gets through.

**Weight at birth is not a weighing.** It stays on the animal in the farmer's words. A weaning weight without a day does the same, unless the farmer gives the day.

## How they show afterwards

| Where | What |
| --- | --- |
| **The animal's history** | On the day of the weighing: "Weighed, 312 kg", and below it "From your list Beeste 2026.xlsx". No person's name, because nobody knows who weighed. |
| **The herd list** | The weight with the latest day, wherever it came from |
| **Gain since the last weighing** | Old weights count as any other |
| **The Excel file with all records** | In the sheet with weights. In the column By it says From your list. |
| **Work done, and what changed on the other phone** | One line: the list was loaded, with how many cattle and weights. They never look like a day of weighing. |
| **The second phone** | The same, after both phones had signal |

**What changes at the crush.** The first weighing in the app has something to compare with. That is useful, and it has a cost: a calf that grew by about half or more since an old weight is typed twice, until ten animals of the session are weighed. That is the [rule Gerrit agreed](../../../research/weight-estimates.md#a-simple-rule-for-the-first-version).

## Taking it back

- **The whole load,** cattle and weights, until something is recorded for one of its cattle. As today.
- **Only the old weights,** at any time. Weights that were typed in the app stay.
- **One wrong old weight,** on the animal's card, with Fix history.

## For the builder

- **One record for each weighing day,** with the ID of the load, the animals and their whole grams. Its day is the day of the weighing. Weaning already keeps weights like this. It never says the weight was typed at a crush, and it needs a new kind of record, so the [code design](mvp-code-design.md) gets it.
- **The latest weight must go by the day it was weighed.** Today `lastWeight` and the check on an odd weight take the one that was saved last. Without this change, an old weight that is loaded after a weighing in the app becomes the weight that a dose is worked out with.
- **At most 250 animals in one record,** as with cattle, because of the limit for sending.
- **Tags, days and weights are copied by code.** No AI.
- **An older copy of the app** shows "Update the app to see this" for such a record. Both phones get the same copy on 2 January.

## Time, and is it safe before 1 January?

| Step | Estimate | When |
| --- | --- | --- |
| Three working versions | 0.5 hour | After Gerrit agrees to this plan |
| His pick | 0.5 hour of his time | By 30 December |
| Build and test, first the columns with days, then the sheet with a row for each weighing | 2 hours | The day of the pick |
| Into Ignus's version | On his yes | By the evening of 1 January |

**It is safe if the pick is there by 30 December.** Loading the cattle list took 0.8 hour to build, and this is smaller in screens and larger in rules. The risk is the latest weight, because doses and the check use it. So that change is made and tested first, on farms with and without old weights. If anything fails on 1 January, Ignus gets the copy without old weights and nothing else changes.

**Not checked by this:** a real phone, and the real list of a farmer. The walk on 2 January gets a step for it, with an invented list.

Back to [the simple features](simple-features.md) and [how a farm's data gets in](../../../architecture/farm-data-loading.md).
