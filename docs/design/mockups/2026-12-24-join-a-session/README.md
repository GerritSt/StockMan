---
title: "Design round 19: joining a session with one small icon"
summary: Everyone records every job in a shared session, and one icon beside Finish session replaces the band under the title. A later stage, in 1 step.
status: draft
share: false
updated: 2026-12-24
---

# Design round 19: joining a session with one small icon

**A later stage, not part of Ignus's version on 4 January.** It follows [Gerrit's answers of round 18](../2026-12-24-profiles-and-joining/README.md#result). The one step is on the review page and can wait. Open [index.html](index.html) in a browser. Design only. It does not approve building.

![The review](1-the-review.png)

## What changed

| Gerrit said | Now |
| --- | --- |
| Which way of working together: **Everyone every job** | Everyone who joins sees all cattle and can record every job. The page to pick jobs is gone from the step |
| “The band at the top that shows that the two people is in the session is a bit of visual cluster. Maybe a simple icon at the bottom next to the finish session would suffice” | The band is gone. An icon of two people stands beside **Finish session**. A tap shows who is in the session |
| Not asked for | The icon turns amber when the other phone is out of reach |

![Two people](2-two-people.png) ![Out of reach](3-out-of-reach.png) ![A question](4-a-question.png)

A line under the title comes only when the app has a question, such as two weights for one animal.

## What this choice asks of the app

When everyone can record every job, two phones that are out of reach can both record a dose for one animal. The app sees that only when the phones are close again. It then asks whether the animal got two doses. **It can't prevent the second dose.** Before this is built, decide how people see who vaccinates, for example by agreeing on it at the chute.

## What was checked

The step was run from start to finish in desktop Chromium at 1366 by 640, 390 by 844 and 320 by 600 pixels, without errors or cut-off text. Coming back with the answers of round 18 was tried with a stand-in for the shared page. Nothing was tried on real phones. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).

## Change one part, reach every screen

The parts are in `src/`. Change a part there and run `node src/build.mjs`. The screens for 4 January are the same as in round 18.

## Result

No view yet.
