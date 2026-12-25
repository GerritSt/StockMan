---
title: One farm day with all seventeen jobs
summary: Every common job works on one day, after the app is closed, and between two phones without signal.
updated: 2026-12-25
---

# One farm day with all seventeen jobs

## What it does

Four parts were built at the same time. This part puts them together and proves that they fit.

**Where each job is:**

| Job | Where you start it |
| --- | --- |
| Weigh, ear tags, condition, pregnancy, inspect, deworm, vaccinate | **Start new session** on the Work page |
| Treat, new tag, missing, death | The card of the animal |
| Birth, buy, sell | The Work page. Birth and sell are on the card of an animal too. |
| Move, dip, count | The Work page, and the page of a group |

A reminder is on the card of an animal as well.

**The sample farm shows them.** Someone who starts one now sees 0203, a lame cow whose check is due today. It also has a calf that was born, a cow that was sold, and a group that was checked for pregnancy. An older sample farm stays as it was.

![The Work page at the end of that day](pictures/all-jobs-day-work.png)

## Where to look

- `stockman/test/all_jobs_day_test.dart` is the day, step by step. You can read it as a story.
- `stockman/test/two_phones_day_test.dart` has the days of two people.
- `stockman/lib/farm/sample_farm.dart` makes the sample farm.
- [How the code is laid out](../../stockman/README.md) says where each job lives.

## How it was tested

- **One day on the real pages.** All seventeen jobs, one after another. The app is closed halfway and at the end. Everything is there exactly once.
- **The same day on a very small phone,** 320 pixels wide with letters 1.3 times as large.
- **Two phones without signal.** Ben dips Group 2, marks 44 as missing and treats N-05. Meanwhile Anna gives 44 a new tag and records that N-05 died. Afterwards both phones tell the same story, and nobody is asked to check an animal that died.
- **100 random stories** on two phones, with every action the app has.
- **Every page** opened as farmer, foreman and worker, on four sizes of phone.

Not tried on a real phone. The steps for that are in [the test on 2 January](https://github.com/GerritSt/StockMan/blob/development/docs/plans/stages/2-field-mvp/test-on-2-january.md#the-other-fifteen-jobs).

## What I decided

- **The sample farm still has 100 cattle in 6 groups,** so the first minutes stay the same.
- **Only one thing waits on it,** besides the three small jobs to try. More would hide those.

## Still open

- The questions for Gerrit and Ignus are at the bottom of the page of each part: [a session](session-jobs.md), [one animal](animal-jobs.md), [in and out](cattle-in-out-pages.md), and [dip and count](dip-count-attention.md).
