---
title: Round 5 · One popup, with reasons
summary: The popup Gerrit picked, with a dose confirmation, a reason for every skip and change, and smoother movement, waiting for his view.
status: draft
share: false
updated: 2026-12-23
---

# One popup, with reasons

**Built 23 December 2026. Waiting for Gerrit's view.** It answers his [view of round 4](../2026-12-23-opens-in-the-list/README.md#result). It is not an agreed design and changes nothing in the Alpha build in Test.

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

No view yet.

## What was checked

The whole job, with a skipped dose, a note and a changed weight, was run in desktop Chromium at 390 by 844, 375 by 667, 320 by 600 and 1366 by 850 pixels with no wrong or missing entries. Double taps, the dose before the weight, a dose taken back, a removed weight, an unsaved weight and reduced motion were tried separately. With the processor slowed six times, a tap took 45 to 86 milliseconds to draw. It has not been tried on a phone by Claude, in sunlight or by a farmer. Starting a new session and making files are not part of it.

## Photos

The same photos as [round 4](../2026-12-23-opens-in-the-list/README.md#photos), cropped, under [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/).
