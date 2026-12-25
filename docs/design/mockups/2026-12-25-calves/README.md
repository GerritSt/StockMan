---
title: "Design round 22: wean calves, and brand, castrate and dehorn"
summary: Three working versions of weaning a group of calves, and three of branding, castrating and dehorning at the crush.
status: draft
share: false
updated: 2026-12-25
---

# Design round 22: wean calves, and brand, castrate and dehorn

**Reviewed on 25 December 2026.** [The result](#result) is below. This is round B of the [simple features](../../../plans/stages/2-field-mvp/simple-features.md#2--needs-a-small-design). Open [index.html](index.html) in a browser and switch between **Weaning** and **At the crush** at the top. Design only. It does not approve building.

## Weaning

Five things to do in each version: 036 is only three months old and stays, 031 weighs 214 kg, 035 is a heifer, they go to Group 4, and the other seven are weaned.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 List** | One table with every calf and its mother. Untick who stays, tap a weight to type it, and wean them together | The whole group in view, like a page in a book | Weighing jumps between the list and the pad |
| **2 One by one** | One calf fills the screen with its weight and one button. Then the next | Standing at the scale, where they come by one at a time | Every calf needs a tap, also when nothing is weighed |
| **3 Two pens** | Two pens with a gate. A tap sends a calf through, and a tap in the new pen weighs it | Seeing at once who is where. The most of a character of its own | You have to know that a calf can be tapped |

![List](weaning-1-list.png)

![One by one](weaning-2-one-by-one.png)

![Two pens](weaning-3-two-pens.png)

## Brand, castrate and dehorn

Four things to do in each version: the mark is KB3 and a brand, 032 gets all three, 036 has no horns, and 31 and 031 are branded and dehorned.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 Columns** | Three more jobs in the session that exists. Each is a column, and a calf opens with a button for each job | Nothing new to learn, and it goes with weighing and vaccinating | One tap for each job of each calf |
| **2 All at once** | One calf at a time with everything ticked. One button saves all of it | The fewest taps when most calves get the same | It is easy to save a job that was not done |
| **3 Tap tags** | Pick the job, then tap every calf that is done. The mark lands on its tag | One person brands them all, then the next job starts | A wrong tap is saved at once, with Undo |

![Columns](crush-1-columns.png)

![All at once](crush-2-all-at-once.png)

![Tap tags](crush-3-tap-tags.png)

## The same in every version

- Small actions are underlined words, and only what saves is a full button, as [settled for the card](../2026-12-25-animal-card-settled/README.md).
- A weaned heifer calf becomes a heifer. A bull calf becomes a bull, or a steer when castrating was recorded.
- A calf without male or female is asked for once. A weight is never needed.
- Only bulls and bull calves are castrated. An animal that has a mark says so. A job that is skipped keeps its reason.
- 31 and 031 stand side by side on purpose, with "031, not 31" in view.

## Asked

- For weaning and for the crush apart: which to work with, which looks best, and which suits farmers?
- All three jobs at the crush, or only branding? Suggested: all three.

**To ask Ignus:** are the calves weighed when they are weaned, do they go to a group of their own, and does the farm brand or tattoo?

## Checked

Every version was run through all its jobs in a browser at 390, 360 and 320 pixels wide. All were done in each, with no errors and nothing wider than the screen. Not tried on a real phone.

## Result

**Reviewed by Gerrit on 25 December 2026.**

| | Work with | Looks | For farmers |
| --- | --- | --- | --- |
| **Weaning** | Two pens | Two pens | List |
| **At the crush** | Columns | No pick | Columns |

On weaning:

> The familiar feel and continuous UX throughout all activities and screens is good design

On the crush, with **all three** jobs:

> I think if just keep as familiar feel as possible it is best

**What follows.** [Columns is built](../../../build-log/crush-jobs.md), with all three jobs. The picks for weaning pointed two ways, so [round 23](../2026-12-25-weaning-list/README.md) showed the list with the calves split into going and staying. Gerrit picked that. The new screens after this one stay close to what is there.

**Broken on purpose.** Two pens and Tap tags have no button for the action itself: you tap the calf. Tap tags also saves a job that can't be undone in real life at once, without a last look.
