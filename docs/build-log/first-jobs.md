---
title: Three small jobs on the sample farm
summary: The sample farm shows three things to try under Needs attention, and each one goes when it is done.
updated: 2026-12-24
---

# Three small jobs on the sample farm

## What it does

Someone who opens the sample farm sees on the Work page what to try first:

1. **Find 0017.** There is also a 17. It goes when the card of 0017 was opened.
2. **Weigh and vaccinate Group 2.** A tap gets the session ready with the group and both jobs ticked. It goes when one animal has a weight and a dose.
3. **Correct one weight and finish.** It goes when a session with a corrected weight is finished.

The number beside **Needs attention** and on the **Work** button counts these jobs, together with questions between two phones. A farm of your own never shows them.

![The Work page of a new sample farm](pictures/first-jobs-work.png)

GitHub now also makes a release build, the kind of file that Ignus gets. The [phone guide](../development/phone.md) says how to make and install it.

## Where to look

- `stockman/lib/farm/first_jobs.dart`: which of the three are still to do.
- `stockman/lib/screens/work/first_job_rows.dart`: the rows on the Work page, and what a tap does.
- `stockman/lib/screens/work/count_waiting.dart`: the one count for the heading and the button.

## How it was tested

- All 611 tests of the app passed on the computer. One more is skipped, because it needs a local copy of the online service.
- Each job goes when it was done, also after the app was closed. A session that was thrown away does not count.
- After Ben takes over Anna's session, the small job goes on with that session and her saved weight.
- The rows fit on small phones with letters 1.3 times as large.
- It was not tried on a phone.

## What I decided

This was written on its own branch and met newer code when it came in. Everything from both sides stays.

- **The buttons at the bottom had moved** to a file of their own, `screens/look/page_bar.dart`. The count went there, so the page of a group shows the same number.
- **The count stands apart from the rows.** So the buttons at the bottom don't need the code of the rows.
- **The number is read out before the name of the page** for someone who listens to the screen, as "3, Work". The test of the profiles now looks for that.

## Still open

- The design has a fourth row, **Tell us what you think**, once all three are done. That row is not built.
- Finding 0017 is not written in the farm record. When the app is closed before the second job, the first one shows again.
- On a shared sample farm everyone sees the same jobs. What Ben did also goes from Anna's list, except finding 0017.
