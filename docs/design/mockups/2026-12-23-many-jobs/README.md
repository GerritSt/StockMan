---
title: Round 7 · Many jobs in one session
summary: The columns Gerrit picked, now with a job filter and room for seven jobs, in two working versions, and a popup that always shows every job.
status: draft
share: false
updated: 2026-12-23
---

# Many jobs in one session

**Built and reviewed on 23 December 2026. Gerrit picked Slide sideways on all three questions.** His notes are in [the whole session](../2026-12-23-whole-session/README.md). He picked the columns in [round 6](../2026-12-23-four-jobs/README.md) and asked for another iteration. Design only, no build approval.

Open [index.html](index.html) in a browser. Switch between the versions, and between 4 and 7 jobs. All cattle are made up.

## What his review changed

| His note | Now |
| --- | --- |
| “what happens when more activities are used in a session” | Both versions run with 4 or 7 jobs. Seven is every job that is done animal by animal. |
| Filtering the activities is “a must have” | Both have it. Choosing a job makes **To do** count and show only the cattle that still need that job. |
| “I like the animation on the one job UI” | The line slides to the chosen job in both. In version 2 the results slide in too. |
| “keep all activities visible in the popup” | One line per job, always. Nothing folds away while the number pad is open. |
| What is left looked best to him | Version 2 uses its rows when a job is open: to do first, the name in bold and what else is left in words. |

## The two versions

| Version | How the table copes with more jobs | Strong | Weak |
| --- | --- | --- | --- |
| [1 · Slide sideways](1-slide-sideways.png) | Every column keeps its full size. The tag column stays put and the rest slides sideways. The headings are the filter, and a second tap sorts. | One table with full names and room for words | With 7 jobs, about half the columns are out of sight |
| [2 · Open one job](2-open-one-job.png) | **All** fits every job on the screen with short names and marks. Choosing a job above opens it with full results. | The whole animal in one glance | Small columns and short names such as Cond. and Insp. |

The last two columns are a judgement, not a test with farmers.

## The popup in both

[Screens](3-popup.png).

- **One Save for the weight and every choice.** The large line has the exact weight and tag, the small line lists the rest, such as **Save 312 kg for 17** with "Ear tag damaged, condition 2, not pregnant, inspection OK". Round 6 needed two saves.
- **Each dose keeps its own confirmation.** With a dewormer and a vaccine there are two, each with its product, batch and expiry. The column is now named Vaccine, because Dose could mean either.
- **Skip sits under each job name** and asks for a reason, as does a change.
- **A pregnancy check shows only for cows and heifers.** Other cattle have a dash and are not counted.
- **On a small phone the popup scrolls** while the number pad is open. The last visible line is cut in half to show that there is more. On a phone of 390 by 844 pixels all seven jobs fit.

## Not in this round

The due month after Pregnant, the body part and note after Check again, and the days without slaughter for the dewormer. They belong to the [whole session](../stockman-design/README.md#capture-screens-in-order), which comes next. The bottle details are samples.

## Result

| Question | His pick |
| --- | --- |
| Rather work with | 1 · Slide sideways |
| Looks best | 1 · Slide sideways |
| Best for farmers | 1 · Slide sideways |

**His words.** “The slide sideways feels much better. Maybe the columns sizing can be made a bit smaller when more jobs are added. The intial click on a new column should not simply select that column but rather immediatly adjust the filtering. Also filtering should allow filtering of multiple columns”

He left the farmers' note empty, and no finished run was saved.

## What was checked

Recording 0017 with four jobs, 17 with seven, and the two cattle that only needed the vaccine was run in desktop Chromium in both versions at 390 by 844, 375 by 667 and 320 by 600 pixels, with no wrong or missing entries. Sorting, search, an unusual weight, changes, a skip, a dose taken back and a choice left unsaved were tried separately. It has not been tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
