---
title: The farm remembers the other common jobs
summary: The other fifteen jobs can be saved, undone and told back. The pages for them come next.
updated: 2026-12-24
---

# The farm remembers the other common jobs

## What it does

There is not much to see yet. This part teaches the app what each job is, so that the pages can be made on top of it.

- **In a session:** ear tags, condition, pregnancy, inspect and deworm stand beside weigh and vaccinate. Several jobs of one animal are saved with one tap, all of them or none.
- **One animal at any time:** treat it, look at it again after some days, give it a new tag, mark it as missing or found, set a reminder, or record that it died.
- **Cattle in and out:** a birth, buying and selling. A calf gets its mother, its group and its breed by itself.
- **Whole groups:** dip and count. Counting never changes the herd.
- **Undo** takes back what was just saved. Both stay in the history, so nothing is hidden.
- **One list of what needs attention:** checks and reminders that are due, missing cattle, cattle without a tag, and wrong counts.
- **The history of an animal, the Work page and the news** have words for all of it.
- **The medicine list** in the profile now also has dewormers, treatments and dips. The sample farm has an invented one of each.

The lines that every new form is made of:

![The lines of a form](pictures/other-jobs-record-form.png)

## Where to look

In `stockman/lib/farm/`, one file for each kind of work:

- `jobs/` has one small file for each job of a session, such as `condition.dart`.
- `treatment.dart` is treating one animal, and `attention.dart` is what waits.
- `in_and_out.dart` is birth, buying, selling and death.
- `whole_group.dart` is dipping and counting.
- `undo.dart` is taking something back.

The words are in `stockman/lib/screens/words/event_words.dart`.

## How it was tested

All 780 tests that run on the computer passed. One more needs a local copy of the online service and was left out. More than 100 are new:

- Each job is saved, read again after closing the app, and taken back.
- Every action is tried with a phone that can't write. Nothing is half saved.
- Every action is tried as farmer, foreman and worker. A worker can treat, dip, count and record a birth. Buying, selling and a death need a farmer or foreman.
- The slaughter date never gets earlier, whatever comes later.
- A tag of an animal that was sold or died is refused for another one.
- An animal that dies or goes missing during a session is not left as work to do.
- A farm file from before this part opens and stays as it was. A second file now keeps one of each new record, so later versions are held to it too.

Not tried on a phone.

## What I decided

- **Undo stays for ten seconds** at the bottom of the page. The card of an animal can later still put it back in the herd.
- **Undo is refused when something came after it.** A calf that was weighed can't be unborn.
- **A missing animal is left out** of new sessions, dips and counts. When it is added to a session, it is found, because it stands in the crush.
- **Buying and selling prices are for all cattle together,** as in the design.
- **More than three jobs** are said as a number, such as "5 jobs", so the line stays short.

## Still open

- "Check again" at Inspect does not make a reminder by itself. The design has it so. You may want it to.
- A reminder shows in the app. The phone does not ring.
