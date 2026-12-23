---
title: Round 2 · Record a session
summary: Three working versions of opening a session, recording two cattle and finishing it, with Gerrit's picks.
status: draft
share: false
updated: 2026-12-23
---

# Record a session

**Built 23 December 2026, after Gerrit agreed to the plan. Gerrit gave his picks the same day.** He asked for this round because the [reworked Alpha screens](../../brief.md#simple-look) are not yet the experience he has in mind. It compares ideas. It does not change the agreed Alpha design or the build in Test.

**The job in every version.** Open the Ridge session and find 0017. Weigh it at 348.5 kg and confirm its dose. Weigh 17 at 312 kg and skip its dose. Then finish. All cattle are made up.

Open [index.html](index.html) in a browser to try all three. This copy keeps answers in that browser only.

| Version | How it works | How a weight goes in | Screens |
| --- | --- | --- | --- |
| 1. Herd book | The whole session is one ruled page. An animal's row opens in place. | Typed in the row with the phone's keyboard | [List and open row](1-herd-book.png) |
| 2. Next in line | One animal at a time. After each job the app moves to the next job or animal. The tags along the top jump to another animal. | A large number pad on the screen | [Weight and dose](2-next-in-line.png) |
| 3. Herd cards | A scrolling herd with a picture and past weights for each animal. Its jobs open from the bottom. | A sliding ruler that starts at the last weight, or typed | [Cards and ruler](3-herd-cards.png) |

All three have a tag search, the simple title header, a dose that needs its own confirmation, a Save button that names the exact weight and animal, a reason for a skip and a check before finishing. Colours are calmer than in [round 1](../2026-12-22-weigh-and-vaccinate/README.md). Starting a new session and making files are not part of the try-out.

Version 3 went against his [design rules](../../rules.md) on purpose. It shows past weights and large pictures that the job does not need, against “simple over complete”. He was told after he picked.

## Result

Gerrit asked to keep his own taste apart from what works best for farmers, so the page asked both.

| Question | Pick |
| --- | --- |
| His taste: best to work with | 2. Next in line |
| His taste: best looking | 3. Herd cards |
| Best for a farmer at the crush | 1. Herd book |

**Why the herd book suits farmers:** “It has a familiar feel to printed log books where they would tick and work in columns and lists of their cattle. The look and the details of the UX needs some refining”.

| Version | What worked for him | What did not |
| --- | --- | --- |
| 1. Herd book | The session itself is good. With colours and images from version 2 “it could become fun and nice for farmers to use”. | The opening page is “to bland with no real nice UI”. It needs “carefull thinking in terms of prevention of wrongfull entries and mistakes”. |
| 2. Next in line | “I like the big one at a time attention view as this makes the UI feel more focused and easy to understand and use.” Flicking through the cattle and their ear tags is fun, and the images feel familiar. | “There is no add weight button, or how does the weiging work?” |
| 3. Herd cards | “Good on the eyes, nice graphics”. The ruler “might be fun especially if it could start at the estimated weight for the cattle”. | “Not suited for farmers as the list would be very long with all its graphics”. Unfamiliar to farmers who work on paper. The ruler as built is “purely for app fun”. |

**Times and mistakes.** He finished the job once in versions 2 and 3 and twice in version 1. No run matched the job completely: 4 of 4 entries differed in versions 1 and 3, and 2 of 4 in version 2. He was exploring, and the runs lasted up to 18 minutes, so they say nothing about speed. The page did not save which entries differed.

**What came of it:** one design that joins the three, in [round 3](../2026-12-23-herd-book-joined/README.md).

## What was checked

The whole job was run in each version in desktop Chromium at 320, 390 and 1366 pixels wide. Nothing was cut off and every entry matched the job. It has not been tried on a phone, in sunlight or by a farmer.
