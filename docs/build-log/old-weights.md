---
title: Old weights with the cattle list
summary: Weights from the farmer's list come in on the day they were weighed. The app asks on the farmer's own sheet about a day or a weight that is not clear.
updated: 2026-12-25
---

# Old weights with the cattle list

**This is in Ignus's version since 25 December.** Gerrit said "Bring old weights in". `mvp.8` doesn't have it, and the next copy does. It is **Your sheet**, which Gerrit picked on 25 December in [round 27](../design/mockups/2026-12-25-old-weights/README.md): "familiarity is best and easy to understand".

## What it does

**It is the same job as loading the cattle.** From an Excel list now also reads the weights, each with its day. The day stands in the heading, such as Gewig 12/11/2025, or in a column beside the weights. A sheet with a row for each weighing works too.

**The app asks on the farmer's own sheet.** The cell that it asks about is lit, and its tag stays beside it when the sheet moves sideways. Every question can wait. It then stands on the Work page under Needs attention.

| The app asks | The answers |
| --- | --- |
| When was this column weighed? No day, only a month, only a year, or a day and month | Pick the day, keep it as a note on each animal, or leave it out |
| Did 0023 weigh 3420 kg? | Leave it out, or load it as it is |
| 17 has two weights on one day. Which is right? | One, the other, or neither |
| 0061 is not in your herd | Leave its weights out, or add it as an animal |

![A month without a day, an odd weight, two weights on one day, the page before loading, and the card of an animal](pictures/old-weights-questions.png)

**Cattle that are in the herd already** get only their weights, so a farm that started earlier can load the same list again. Nothing comes in twice.

**An old weight never looks as if it was typed in the app.** The card says "From your list", with the name of the file and the day of the weighing. No person's name stands on it.

**It can be taken back:** only the weights, the cattle with their weights, or one wrong weight on the card of the animal.

![Questions that wait, answering one later, taking a load back, and a list for cattle that are in the herd already](pictures/old-weights-later.png)

**The latest weight now goes by its day.** Before, the weight that was saved last counted as the latest. An old weight that is loaded today would then have changed the dose. Now the dose, the herd list and the check on odd weights take the weight with the newest day.

## Where to look

- `stockman/lib/farm/list/farmer_words.dart` reads a day in a heading.
- `stockman/lib/farm/list/weight_check.dart` decides which weights are ready, which are a question and which stay out.
- `stockman/lib/farm/list/old_weights.dart` has what is saved, and takes it back.
- `stockman/lib/farm/sessions.dart` puts all weights in the order of their days.
- `stockman/lib/screens/herd/from_list/sheet_table.dart` is the sheet, and `weight_questions.dart` has the questions above it.

The change by itself is in [these four steps](https://github.com/GerritSt/StockMan/compare/58c71bd...6cfb849).

## How it was tested

All lists were invented. No farmer's own file was used.

| Tried | Result |
| --- | --- |
| All six kinds of questions, on four sizes of phone, the smallest with letters 1.3 times as large | Everything can be read and tapped, and the tag stays beside its weight |
| A dose by weight, after an old weight is loaded on top of a newer one | The dose uses the newer one |
| The same list twice, also with a new column in it | Only what is new comes in |
| Two phones that load the same list without signal | Both end the same, and every weight counts once |
| Closing the app and answering the questions later | Everything is there once |
| Taking back the weights, one weight, or all, and loading again | The herd is as it was before, then loaded once |
| A full phone while saving | Nothing is loaded, and trying again works |
| 5,000 cattle with 40,000 weights | It loads, and goes to the other phone in parts that are small enough |
| The file with all records, loaded back into StockMan | The same weights on the same days |
| The steps 51 to 53 of [the test on 2 January](../plans/stages/2-field-mvp/test-on-2-january.md#old-weights), with the same file | Each did what the page says |
| All the older tests of the app | They pass. Together with 53 new ones there are 1178 |

![The questions on the smallest phone, with large letters](pictures/old-weights-small.png)

**Not tested:** a real phone, and the real list of a farmer. Only a phone can show whether the sheet moves easily with a thumb, whether the lit cell can be seen in the sun, and whether a big file from Excel opens fast enough.

## What I decided

- **An odd weight** is above 1500 kg, or less than half of the weight before it. A wrong digit such as 384 for 348 gets through.
- **Each odd weight has its own question,** because each is another cell on the sheet. The plan had one question for all.
- **Gewig 12/11 without a year** asks for the day, with the last 12 November first.
- **A weight from a list of a day that StockMan has a weight for** stays out. The one that was typed in the app counts.
- **The calendar is that of the phone.** The drawing had one of its own.
- **The history shows no gain** such as "+14 kg since". The drawing had it, but no other weight in the history has it.
- **Weight at birth is not a weighing.** It stays on the animal in the farmer's own words.

## Still open

- **For Ignus:** does his list have old weights, and how do their days stand in it?
- **An older copy of the app** says "Update the app to see this" for old weights. Both phones need the same copy.
