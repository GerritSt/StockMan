---
title: Round 3 · The herd book, joined
summary: One working design that joins Gerrit's round 2 picks, with checks against wrong entries, waiting for his view.
status: draft
share: false
updated: 2026-12-23
---

# The herd book, joined

**Built 23 December 2026. Waiting for Gerrit's view.** It joins his [round 2 picks](../2026-12-23-record-a-session/README.md#result). It is not an agreed design and changes nothing in the Alpha build in Test.

Open [index.html](index.html) in a browser to try it. All cattle are made up. The job is the same as in round 2, now in a camp of 24.

| Part | Taken from | What it does |
| --- | --- | --- |
| Opening page | His note that the herd book's page was too bland, and the pictures of the herd cards | A farm picture, the open session with the tags still to do, and earlier sessions as ruled lines. |
| Herd book | His pick for farmers | One ruled list with ear tags, a weight column and a dose column to tick. An empty box shows what is missing. “To do” hides finished cattle. |
| Animal page | His pick to work with | One animal in full view, with its picture. Tap a tag, press an arrow or swipe the picture to move to another animal. |
| Adding the weight | His question about how weighing works, and his note on the ruler | A marked box says “Type the weight”. The ruler starts at the weight expected now. |
| Bottle and dose | The agreed separate step | The bottle and its details, with a box to tick for the dose. |

Screens: [opening page and herd book](1-opening-page-and-herd-book.png), [weight and dose](2-weight-and-dose.png).

## Checks against wrong entries

- **Tapping a row never records anything.** It opens the animal.
- **Similar tags are named on the page:** “0017, not 17”. Picture, breed and tag colour differ too.
- **Save names the weight and the animal.** It stays off until there is a weight, and the starting place on the ruler does not count as one.
- **An unusual weight must be read again.** The first number is hidden. It saves when the second reading matches it or falls in the usual range. If two unusual readings differ, both are shown and the scale is read once more.
- **The dose tick sits higher on the page than Save weight,** so a double tap on Save cannot give a dose.
- **Every finished animal returns to the book,** with its row highlighted and a line that repeats what was saved, with Change beside it.
- **Finishing lists the tags** that were skipped or not done.

The expected weights and the limit of 12% are examples, not agreed values. Showing an expected weight could lead someone to accept it without reading the scale. That needs a test with planted errors, as in [verification](../../../features/verification.md#what-would-change-the-order).

## Result

No view yet.

## What was checked

The whole job was run in desktop Chromium at 390 by 844, 375 by 667, 320 by 600 and 1366 by 850 pixels, with no wrong or missing entries. The repeated reading, ruler, swipe and corrections were tried separately. It has not been tried on a phone, in sunlight or by a farmer. Starting a new session and making files are not part of it.
