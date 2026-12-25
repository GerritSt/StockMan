---
title: "Design round 27: old weights from the farmer's list"
summary: Three ways to bring old weights in with the cattle list, with days that are missing, odd weights and a tag that is not in the herd.
status: active
share: false
updated: 2026-12-25
---

# Design round 27: old weights from the farmer's list

**Reviewed on 25 December 2026: Your sheet.** [The result](#result) is below. Gerrit agreed that day to draw three versions of [the plan](../../../plans/stages/2-field-mvp/old-weights.md). Open [index.html](index.html) in a browser. Design only. It does not approve building.

**The job.** An invented list with 24 cattle, four weight columns and a second sheet with a row for each weighing: 102 weights and one "siek". Six things are not clear: a column that only says March 2026, a weaning weight without a day, 3420 kg and 43 kg, two weights for 17 on one day, and a tag that is not in the herd.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 Your sheet** | The farmer's own sheet stays in view. The app lights up what is not clear and asks there, one thing at a time | Seeing each number where it stands in the list. It continues the page that checks the columns | The sheet is wider than the phone |
| **2 By day** | Each weighing day is a line in a list with parts: Needs an answer, Loads and Stays out | Everything on one page, the way weaning and the columns of the file work | One odd weight is seen without the sheet around it |
| **3 Load first** | What is clear loads with one tap. The questions wait on the Work page and on the animal they are about | The fastest start | Questions can stay open for a long time |

## The same in every version

- The same six questions with the same answers, also after loading. Nothing is guessed, and no number is changed.
- A day that is clear can be changed, kept as a note or left out.
- After loading: the herd list shows the weight with the latest day, and the animal's history says "From your list".
- Taking back only the old weights, or the cattle too. Loading the list again then adds only the weights.

## Asked

- Which one would suit farmers best?
- Which one does he like most himself?
- What should change?

## Checked

A program went through all six things to try in all three versions, and the counts were the same in each. **Nobody has seen the page on a screen before Gerrit,** so spacing on a small phone still has to be looked at.

## Result

**Reviewed by Gerrit on 25 December 2026.** **Your sheet,** for farmers and as his own favourite.

> familiarity is best and easy to understand

**What follows.** The tag number stays in view when the farmer moves the sheet sideways, because the sheet is wider than the phone.

**Broken on purpose.** Your sheet has a table wider than the phone, against simple over complete, and he picked it. Load first saves before the farmer has seen the questions. He passed it over.
