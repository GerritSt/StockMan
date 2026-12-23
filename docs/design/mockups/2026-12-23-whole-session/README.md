---
title: Round 8 · A whole session
summary: One cattle session from choosing the camp to finishing, with two ways to start, headings that filter at once and jobs that can still change.
status: draft
share: false
updated: 2026-12-23
---

# A whole session

**Built and reviewed on 23 December 2026. Gerrit picked One page on all three questions and calls it close.** Sessions should start from groups instead of camps. The first of the [capture screens](../stockman-design/README.md#capture-screens-in-order) in the order he agreed. It uses the table he picked in [round 7](../2026-12-23-many-jobs/README.md). Design only, no build approval.

Open [index.html](index.html) in a browser. All cattle and bottles are made up.

**The job.** Start a session in Ridge for 0017, 17 and 0042, record two of them, add a job that was forgotten and finish while 0042 is absent. A button beside the phone also opens a busy session with 24 cattle, to try the headings on.

## Two ways to start

Only this part has versions. Both ask the same questions, and the button names what is still missing.

| Version | How it works | Strong | Weak |
| --- | --- | --- | --- |
| [1 · Three steps](1-three-steps.png) | Camp and jobs, then the cattle, then a check with the bottle. The app has these three steps today. | One question at a time, and a last look before the start | Going back to change something takes more taps |
| [2 · One page](2-one-page.png) | Everything on one page. The cattle and each bottle open in a popup. | The whole plan in view, and any part can change | More on the screen at once |

The last two columns are a judgement, not a test with farmers.

**The bottle.** Product, batch and expiry are read back in large type and compared with a tick. Any change clears the tick. An expired bottle warns and does not block. A dewormer also asks for the dose and the days without slaughter.

## His notes on the table

[Screens](3-filter-and-record.png).

| His note | Now |
| --- | --- |
| Columns “a bit smaller when more jobs are added” | With five or more jobs they shrink from about 70 to 59 pixels on a phone 390 pixels wide. Five fit at once and the sixth shows its edge. |
| The first tap should “immediatly adjust the filtering” | One tap puts the cattle not yet done for that job on top, then sorts the rest by its value. A second tap turns the order around and a third lets go. |
| “filtering of multiple columns” | More headings join in, numbered in the order they were tapped. **To do** then shows cattle that still need any of them. **Tag** lets go of all. |

**How it was read.** “Filtering” could mean sorting the rows or hiding some. A heading sorts at once and hides nothing. To do does the hiding. Gerrit confirmed it the same day: “I agree with only reorder for now.”

## New in recording

- **Pregnant** opens a due month, which can stay unknown.
- **Check again** asks for the hoof, eye, udder or other, and takes a note. The part is required.

## Agreed rules that are drawn now

They were agreed in the [brief](../../brief.md#when-something-goes-wrong-or-changes) and had no place in this look yet. [Screens](4-change-and-finish.png).

| Rule | How it looks |
| --- | --- |
| The jobs of an open session can change, and nothing recorded is lost | **Change jobs** under the three dots. A removed job keeps its results and can be put back. A new vaccine or dewormer asks for its bottle first. |
| Finishing asks whether to keep or discard a removed job's results | Two buttons on the finish sheet |
| Finish only when every job is done or skipped | The finish sheet skips what is left with one reason. The agreed rule had no quick way to do this, so that part is a proposal. |
| Leaving with something not saved asks first | The popup lists what is not saved, with Save, Keep recording and Close without saving |
| Discarding shows what is lost, and keeping is the main button | **Discard session** under the three dots |

## Not drawn

Correcting a bottle after the start, changing the cattle or camp of an open session, two open sessions, custom jobs, a failed save, and making the export files.

## Result

Gerrit tried it on 23 December 2026.

| Question | His pick |
| --- | --- |
| Which way to start would you rather work with? | 2 · One page |
| Which one looks best? | 2 · One page |
| Which one is best for farmers? | 2 · One page |
| How close is the whole session to what you have in mind? | Close |

**His own taste, in his words:**

> Sessions should be based on groups and multiple groups can be chosen, the camps can still be shown but the mainfocus point should be groups. Sometimes when cattle is not managed perfectly between groups and camps a cattle might end up in the wrong goup or camp. Also I think for that reason we simply choose the group and the activities and then it should immediately go to the herd list. If a cattle/tag is then seen that is not on the list it should give the option to add cattle which ultimately also move that cattle from one group to another.
>
> In the popup, once other fields are chosen after the weight, the keyboard should disapear.

He left the farmers' note empty. Groups fit [decision 0004](../../../adr/0004-group-movements.md), where cattle belong to numbered groups and a whole group moves from camp to camp. This page still starts from a camp. The corrected start is in [one animal at any time](../2026-12-23-one-animal/README.md#groups-and-camps-corrected).

His one recorded run used the three steps. It took 9 minutes 49 seconds, 4 minutes 51 of them before the start, and he started with all 24 cattle instead of three. One run while trying things out does not measure the speed, but choosing cattle one by one before the start is now gone.

**What came of it:** [one animal at any time](../2026-12-23-one-animal/README.md) starts sessions from groups, adds an animal that is not on the list, and puts the number pad away.

## What was checked

The whole job was run in desktop Chromium with both ways to start at 390 by 844, 375 by 667 and 320 by 600 pixels, with no wrong or missing entries. Tried separately at 390 by 844: one and two headings, turning and letting go, To do, search, choosing all, changing the camp, an expired dewormer, removing a job and putting it back, keeping its results and discarding a session. It has not been tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
