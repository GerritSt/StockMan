---
title: Round 6 · Four jobs in one session
summary: Three working versions of the session list with weigh, ear tags, condition and vaccinate, and one popup that records them, waiting for Gerrit's picks.
status: draft
share: false
updated: 2026-12-23
---

# Four jobs in one session

**Built 23 December 2026. Waiting for Gerrit's picks.** The [StockMan design](../../stockman/README.md) had room for two jobs in the list. The first farm version needs more. Design only, no build approval.

Open [index.html](index.html) in a browser and switch between the versions. All cattle are made up.

**The job.** Weigh 0017 at 348.5 kg, ear tag readable, condition 3, give its dose. Weigh 17 at 312 kg, ear tag damaged, condition 2, skip its dose with a reason. Find the two other cattle that only need a dose and give it. Finish.

| Version | How the list works | Strong | Weak |
| --- | --- | --- | --- |
| [1 · Columns](1-columns.png) | One narrow column per job, like a printed sheet. The breed moves to the popup. | Everything is visible at once | Four jobs is about the most a phone can hold |
| [2 · One job](2-one-job.png) | Pick a job at the top. The list shows that job, with four dots for the animal's progress. | Any result has room. The counts per job are always visible. | You see one job's results at a time |
| [3 · What is left](3-what-is-left.png) | Cattle with work left come first, and each row says in words what is still to do. | Takes any number of jobs | More words, and results are harder to compare |

The last two columns are a judgement, not a test with farmers.

## The same in all three

- **One [popup](4-popup.png) with every job,** in a fixed order with the dose last.
- **Weight first.** While the number pad is open, the other jobs fold into one line. Tapping that line opens them and keeps the typed weight.
- **Ear tag and condition are one tap each,** then one Save that names both, such as **Save tag readable, condition 3 for 0017**.
- **The dose keeps its own confirmation.** A skip or change on any job asks for a reason.
- All, To do, sorting by heading, search and finishing work as in the saved design. In version 2, To do counts the chosen job only.

Condition runs from 1 (thin) to 5 (fat) in whole numbers. The ear tag choices and the scale follow the [common jobs draft](https://github.com/GerritSt/StockMan/blob/claude/project-thread-ts70j9/docs/design/common-activities.md).

## Result

No picks yet.

## What was checked

The whole job was run in desktop Chromium in all three versions at 390 by 844, 375 by 667 and 320 by 600 pixels, with no wrong or missing entries. Sorting, search, a typed weight left waiting, a single check, a skipped check and a changed condition were tried separately. It has not been tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
