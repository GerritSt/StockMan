---
title: Seven jobs in one session
summary: Ear tags, condition, pregnancy, inspect and deworm stand beside weigh and vaccinate, with one Save.
updated: 2026-12-25
---

# Seven jobs in one session

## What it does

- **Start a session** shows seven jobs to tick. Deworm and vaccinate ask for their bottle.
- **The popup of an animal** shows every job under each other. You type the weight and tap the rest. One button saves it all, and says what it saves and for which tag.
- **A dose keeps its own tick.** It is never saved together with the rest.
- **A bull or steer** is not asked for a pregnancy check.
- **Skip and Change** work for every job, always with a reason. A choice can also be removed.
- **Something else for 0017** at the bottom of the popup opens the card of that animal. What you typed stays.
- **The table** slides sideways when there are many jobs. The tag stays in view.
- **A tap on a heading** sorts by that job. What still has to be done comes first. A second tap turns it around.
- **Add jobs** under the three dots adds a job to a session that is already busy.
- **Excel, Word and print** have a column for each job. With more than four jobs the page lies on its side.

![Seven jobs for one animal](pictures/session-jobs-popup.png)

![The table](pictures/session-jobs-table.png)

![The same table, slid to the last jobs](pictures/session-jobs-table-slid.png)

![Adding jobs to a session that is busy](pictures/session-jobs-add.png)

## Where to look

In `stockman/lib/screens/work/`:

- `record_popup.dart` is the popup, and `entered.dart` keeps what is typed and picked until it is saved.
- `job_choices.dart` draws the choices of a job, and `save_entered.dart` is the one Save.
- `session_table.dart` is the table, `sliding_columns.dart` makes it slide, and `session_order.dart` sorts it.
- `add_jobs.dart` adds jobs to an open session.

None of these files knows a job by name. A new job gets its own small file in `lib/farm/jobs/` and its words in `lib/screens/words/job_words.dart`, and then appears everywhere.

## How it was tested

All tests that run on the computer passed. The new ones record all seven jobs on phones of 320, 360 and 412 pixels wide, with normal and larger text, and:

- tap Save twice, very fast. Everything is saved once, for the right tag.
- type a weight that is far off. It is asked for again, and the other choices stay.
- close the popup halfway. It asks what to do with what was typed.
- skip, correct and remove a choice.
- read the Excel, Word and print files back.

One fault came out and was repaired: after saving only a choice, without a weight, the popup did not react any more.

Not tried on a phone.

## What I decided

- **The number keys go away after the first choice,** because they would cover the other jobs. The weight stays in its line as "351 kg, not saved" until you save.
- **Jobs can be added to a busy session, but not removed.** Removing one would hide results that were already saved.
- **Sorting uses one heading at a time.**

## Still open

- "Check again" at Inspect does not make a reminder by itself. The design has it so.
