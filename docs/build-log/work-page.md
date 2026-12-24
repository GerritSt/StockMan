---
title: The Work page
summary: Work shows everything that was done, with who and when, and a worker has a Work page of their own.
updated: 2026-12-24
---

# The Work page

## What it does

- **Done** shows the last three things that were done on the farm: a finished session, a group that moved, or cattle that came in. Work of today says who did it and at what time.
- **All earlier work** opens the whole list, the newest first. A tap on a session opens its results.
- **A worker has their own Work page.** It shows the open session with how far it is, a large button to find an animal, and **My work today**. The small jobs of the sample farm and the work of others are left out.

![The app beside the design](pictures/work-page-beside-design.png)

## Where to look

- `stockman/lib/farm/work_done.dart`: what counts as one piece of work.
- `stockman/lib/screens/work/work_done_row.dart`: one row, and the page Earlier work.
- `stockman/lib/screens/work/worker_page.dart`: the page of a worker.
- `stockman/lib/screens/look/day_row.dart`: a row with the day in front, which the history of a group uses too.

## How it was tested

- All 630 tests of the app passed on the computer. One more is skipped, because it needs a local copy of the online service.
- The list keeps its order when a move of last week is written down today. A session that was thrown away and cattle that were taken back are not in it.
- With two phones, a worker sees under My work today only what they finished on their own phone.
- Both pages fit on a phone of 320 pixels wide with letters 1.3 times as large.
- It was not tried on a phone.

## What I decided

- **Tags that one person types in one after another on the same day are one line,** such as "12 cattle added". Otherwise a new herd would fill the whole list.
- **A small change to one animal is not in the list,** such as a new tag or a breed. That is in the history of the animal.
- **A date says its year only when it is more than half a year away.** On 4 January the week before now reads "28 Dec". With the year it took two lines. This counts for every date in the app, not for the Excel and Word files.
- **Two words that many pages use got a file of their own,** the name of a session and how far it is. They stood in the file of one page before.

## Still open

- A session says "Group 2, weigh", as in the history of the group. The design says "Group 2 weighed". Those words would be wrong when most of the group was skipped.
