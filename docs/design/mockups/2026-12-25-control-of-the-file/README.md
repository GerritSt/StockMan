---
title: "Design round 25: decide what is in your file"
summary: Three ways to leave out, move and rename the columns and sheets of the file with all records.
status: active
share: false
updated: 2026-12-25
---

# Design round 25: decide what is in your file

**Reviewed on 25 December 2026: Two parts.** [The result](#result) is below. In [round 24](../2026-12-25-account-and-records/README.md#result) he picked **The file**, and asked for more:

> I think it would also be nice for a farmer to have the agility to edit, move or remove columns out of the file and also decide if they want the separate sheets. Just basically full control of what they export

Open [index.html](index.html) in a browser. Design only. It does not approve building this part. The plain file, with everything in it, is being built.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 Headings** | Tap a heading of the table. **Rename**, **Move left**, **Move right** and **Leave out** stand below it | You see the file while you change it | One column at a time |
| **2 Two parts** | **Change the columns** opens a list with **In the file** and **Left out**, as when weaning calves | All columns in view, and a list you know already | The file is a page further |
| **3 Chips** | A chip for each column. Tap it to leave it out, hold and drag it to move it, hold it still to rename it | The fewest taps | You have to know what holding does |

![Headings](1-headings.png)

![Two parts](2-two-parts.png)

![Chips](3-chips.png)

## The same in every version

- The file starts with everything in it. **Put all back** brings that back in one tap.
- A line below the name of the file always says what is left out, so that nothing is missing without a word.
- **Separate sheets** or **One sheet**. On one sheet every line is one thing that happened, with the animal beside it. A whole sheet can be left out too.
- Without the tag a warning says that nobody can see which animal a line is about. It is allowed.
- The app remembers the file for next time.
- Nothing here changes the records.

## Asked

- Which one should be built?
- What does "edit" mean? Drawn here: only the heading gets another name. If a weight could be changed in the file, the file would say something else than the records.

## Checked

A computer left out a column, moved one, renamed one, left out a sheet, made one sheet and saved, in all three versions at 390, 360 and 320 pixels wide. Nothing falls off the page.

## Result

**Reviewed by Gerrit on 25 December 2026.** Build **Two parts**. Edit means that only the heading gets another name.

> Just allign the, change this column, and , leave this sheet out buttons just for some better UI visual.
>
> Maybe the one sheet option is not necessary, as I dont think that sheet is actually as useful.

**What follows.**

- **Change the columns** and **Leave this sheet out** stand on one line below the table, level with each other.
- The choice between separate sheets and one sheet goes. The file always has separate sheets.

**Broken on purpose.** Chips hides moving and renaming behind holding, though he wants actions in words. He passed it over.
