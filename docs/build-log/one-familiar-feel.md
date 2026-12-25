---
title: One familiar feel
summary: The older screens now look and work like the newer ones, moving a group can be undone, and the last day without slaughter can't be misread.
updated: 2026-12-25
---

# One familiar feel

Fixes 1 to 9 and the smaller plus button, which you agreed to on 25 December in [round 26](../design/mockups/2026-12-25-one-familiar-feel/README.md). The tidying of number 10 is left out, as you asked.

## What it does

- **No slaughter up to and including 7 Jan** stands everywhere now: on the card, in the dose sheet, when selling, in the messages and in Excel. "Until 7 Jan" could be read as if the 7th was fine, and it never was. The dates themselves did not change.
- **A small action is underlined words,** such as Change, Choose and Add cattle in a session.
- **Choosing something looks the same everywhere:** its name, what was chosen, and Choose or Change at the right.
- **Move a group is one form** like Dip and Sell. **Undo** stands at the bottom afterwards, and going back asks first when something was filled in. Putting cattle in a group from the page of that group has Undo too.
- **What takes something away is brown,** such as taking someone off the farm.
- **The ways to do something** open as the same list from the bottom.
- **Medicine** has its button at the bottom, as the other pages.
- **A long title gets smaller** instead of losing its end. With large letters on a small phone, the button of the sign-in pages moves along with the fields.
- **The camp stands below each group** wherever you pick one.
- **Add cattle on the herd list is only a plus.** It is as large as a thumb needs, and a screen reader still says Add cattle.

![Moved, with Undo](pictures/one-familiar-feel-moved.png) ![The plus](pictures/one-familiar-feel-herd.png) ![Selling](pictures/one-familiar-feel-sell.png) ![Large letters](pictures/one-familiar-feel-small-birth.png)

## Where to look

- `screens/words/day_words.dart`: the words for the last day without slaughter.
- `screens/look/form_rows.dart`: `PickLine`, the line on which you choose something. `screens/look/ways.dart`: the list from the bottom.
- `screens/farm/move_group.dart`: moving a group.

## How it was tested

The computer ran every test of the app and all passed. New ones cover Undo after a move with cattle that stay behind, after a move to a new camp, and after putting cattle in a group. Undo refuses when the group moved again in the meantime. The pages were also looked at on a normal phone, and on a small one with large letters. Not tried on a real phone yet. [Steps 48 to 50](../plans/stages/2-field-mvp/test-on-2-january.md#the-simple-features) are for that.

## What I decided

- **An Excel file made earlier can still be loaded.** The app knows the old heading, No slaughter until, as well as the new one.
- **After Undo of a move to a new camp the camp stays,** because it is there. A new group made by the move goes again.

## Still open

- **One way to pick groups.** You said yes to a plan. It comes after 2 January, with three versions to choose from.
