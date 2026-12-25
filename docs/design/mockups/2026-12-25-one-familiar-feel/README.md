---
title: "Design round 26: one familiar feel on every screen"
summary: Ten differences between the older screens and the newer ones, each with a picture of now and after, and two larger ideas for later.
status: active
share: false
updated: 2026-12-25
---

# Design round 26: one familiar feel on every screen

**Reviewed on 25 December 2026.** [The result](#result) is below. Gerrit asked on 25 December 2026 to check all older screens against the newer ones and see what doesn't match before anything changes. Open [index.html](index.html) in a browser. For each difference he says **Yes, do it** or **Leave it**. Design only. It does not approve building.

Every page and popup of `feature/ignus-version` at `904f627` was drawn by the picture tests, at 360 by 780 and 320 by 600, with normal letters and letters of 1.3 times. The pictures under **After** come from a trial copy that is not on GitHub. No real phone was used.

## The ten differences

| | What doesn't match | Fix | Size |
| --- | --- | --- | --- |
| 1 | “No slaughter until 18 Jan” can be read as fine on the 18th. The app blocks that day too | “Up to and including 18 Jan” on the card, in treating, dipping, the vet's visit, selling, history and the files | Small |
| 2 | Small actions are plain words, underlined words or boxes, in more than 30 places | Underlined words everywhere. What saves stays a full button | Small |
| 3 | Choosing something has five looks | What was chosen at the left, with Choose or Change beside it, as in weaning | Medium |
| 4 | Moving a group has its own older form, closes without asking and has no Undo. Ticking cattle into a group has no Undo either | The same form as the other jobs, a question before it closes, and Undo | Medium |
| 5 | What takes something away looks like Close | Brown, as Discard session is now | Small |
| 6 | The same kind of question is a list with signs or large buttons | The list with signs | Small |
| 7 | Medicine adds a product with a + at the top and a line at the end | One full button at the bottom, as on People, and the usual headings | Small |
| 8 | Large letters on a small phone: long titles are cut off, and the keyboard half hides the password | Titles get smaller until they fit, and the button scrolls along with the fields | Small |
| 9 | The camp stands below a group in some places only | Always | Small |
| 10 | Tidying: where rows start, the line under New session, wide letters in text boxes, the last look of the vet, “Enter” beside “Type”, a missing Close | The same everywhere | Small |

All ten can be ready before building stops on the evening of 1 January.

## Later, as a round of their own

These change how a page works, so they get a plan first and then three versions: the **Add cattle** button that floats over the herd list, and the two ways to pick groups (large boxes with a tick in New session, small boxes in Dip, Count and Move).

## Result

Gerrit went through all of it on 25 December 2026.

| | His answer | In his words |
| --- | --- | --- |
| 1 to 9 | Yes, do it | |
| 10, tidying | Leave it | “I like the irregularities here as it feels more natural” |
| The floating Add cattle button | Yes | “Just make the button smaller for on phone view, only the plus” |
| Two ways to pick groups | Yes, make a plan | |

What comes of it:

- **1 to 9 [are built](../../../build-log/one-familiar-feel.md),** with the last day without slaughter first, and so is the smaller plus.
- **10 stays as it is.** Rows, headings, letters and words keep their small differences.
- **The floating button** needs no versions, because he said what it should be: a small button with only the plus. It keeps its name for a screen reader.
- **Picking groups** gets a plan and three versions after the phone test on 2 January.
