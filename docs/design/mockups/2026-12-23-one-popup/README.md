---
title: Round 5 · One popup, with reasons
summary: The popup Gerrit picked, with a dose confirmation, a reason for every skip and change, and smoother movement, and his view of it.
status: draft
share: false
updated: 2026-12-23
---

# One popup, with reasons

**Built and reviewed 23 December 2026. Gerrit asked for a few tweaks and then to save it.** It answers his [view of round 4](../2026-12-23-opens-in-the-list/README.md#result). It is not an agreed design and changes nothing in the Alpha build in Test.

Open [index.html](index.html) in a browser to try it. All cattle are made up. The job is the same, with one correction added at the end.

| Part | Change since round 4 | Why |
| --- | --- | --- |
| Weight | The trend line is gone. An empty weight shows 0.0 | “does not seem necessary”, “visual clutter” |
| Dose | Tapping the dose opens a confirmation with the animal, vaccine, batch and expiry | “a confirmation popup for things such as vaccination, just to ensure no accedental clicking” |
| Skipping | Quick reasons and a line for his own reason or note | “custom reasons/notes” |
| Changing or removing a saved result | Asks why, keeps the old value and shows both on the animal and when finishing | “the capture of why something was changed is important” |
| Movement | The popup grows out of its row and goes back into it. Pages, number pad and sheets slide | “Smoother fast animation” |
| Opening page, herd book, finishing | Kept. Finishing also lists what was changed | He marked them good |

Screens: [popup and dose confirmation](1-popup-and-dose.png), [reasons](2-reasons.png), [a changed weight and finishing](3-changed-and-finish.png).

## How it works

- **A reason is needed to skip, change or remove.** A quick reason or his own words is enough. Both can be given.
- **The quick reasons are examples.** Skipping: Needs review, Animal absent. Changing a weight: Typed wrong, Weighed again, Wrong animal. Taking a dose back: Tapped by mistake, Wrong animal, Needs review. The full list needs farmers.
- **A result recorded by mistake or on the wrong animal goes back to not done,** so the animal still shows as to do.
- **The confirmation costs one more tap for every dosed animal.** Its button sits far from the dose row, so a double tap on the row does not confirm it.
- **Movement takes 0.18 to 0.28 seconds.** It is off when the phone is set to reduce motion.
- The checks from round 4 stay: the weight and animal on Save, similar tags named, an unusual weight read again.

## Result

How close is it to what he has in mind? **Close.** The movement feels **right**.

| Part | His mark |
| --- | --- |
| Opening page | Good |
| Herd book | Good |
| Opening an animal | Good |
| Adding the weight | Change |
| Confirming the dose | Good |
| Asking for a reason | Change |
| Finishing | Good |

**His own taste:** “This is pretty good for my taste and feel. Just some minor bugs and details that could be stort out when we actually build. on the finishing page the buttons don't seem to be correctly highlighted. We want the attention on going back home and secondary attention on exporting the results. Animation needed when going between all and todo lists. Pointer on the weighing text box doesn't allign with the 0.0, maybe just remove the pointer and the weight should open on the 0.0.”

**For farmers:** “Maybe some sorting ability in the list, simple taps on the column headings.”

He finished twice, in 195 seconds with 39 taps and in 87 seconds with 21 taps. Neither run matched the job exactly. In the first, 17 got 310 kg and a dose instead of 312 kg and a skip. In the second, 0017 was skipped with his own reason and 17 got 320 kg. We do not know whether that was on purpose.

**What came of it:** he asked to apply the tweaks and save it as [the StockMan design](../stockman-design/README.md).

## What was checked

The whole job, with a skipped dose, a note and a changed weight, was run in desktop Chromium at 390 by 844, 375 by 667, 320 by 600 and 1366 by 850 pixels with no wrong or missing entries. Double taps, the dose before the weight, a dose taken back, a removed weight, an unsaved weight and reduced motion were tried separately. With the processor slowed six times, a tap took 45 to 86 milliseconds to draw. It has not been tried on a phone by Claude, in sunlight or by a farmer. Starting a new session and making files are not part of it.

## Photos

The same photos as [round 4](../2026-12-23-opens-in-the-list/README.md#photos), cropped, under [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/).
