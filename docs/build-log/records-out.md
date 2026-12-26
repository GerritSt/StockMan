---
title: Take all your records out
summary: Everything on the farm in one Excel file with four sheets. You decide which columns and sheets are in it.
updated: 2026-12-25
---

# Take all your records out

**Since 26 December 2026 the profile is called [Settings](settings-page.md),** with a gear at the top right.

The file, from [round 24](../design/mockups/2026-12-25-account-and-records/README.md#result), and Two parts, from [round 25](../design/mockups/2026-12-25-control-of-the-file/README.md#result). You picked both on 25 December.

## What it does

- **Take my records out** stands on the profile of a farmer. A foreman and a worker don't see it.
- **You see the file before you save it,** with its sheets at the bottom, as in Excel. Then you save it or send it.
- **Four sheets:** the cattle, the weights, the medicine with slaughter dates, and everything else. Cattle that were sold or died are in it and say so. 0017 stays 0017.
- **Change the columns** opens a list with **In the file** and **Left out**, as when you wean calves. There you rename a column, move it or leave it out.
- **Leave this sheet out** stands on the same line, level with it.
- **A line below the name of the file** always says what is left out. **Put all back** gives the whole file again. The phone remembers your file for next time.
- **The cattle sheet can be loaded back.** An empty farm then has the same herd.

![The file](pictures/records-out-cattle.png) ![The columns](pictures/records-out-columns-changed.png) ![A sheet that is left out](pictures/records-out-sheet-left-out.png) ![Medicine](pictures/records-out-medicine.png)

## Where to look

- `farm/records_out.dart`: which weights and doses count.
- `screens/people/records/farm_sheets.dart` and `everything_else.dart`: the four sheets, in words.
- `output/file_choice.dart`: what you left out, moved and renamed.
- `screens/people/records/records_page.dart` and `columns_page.dart`: the two pages.

## How it was tested

The computer ran every test of the app and all passed, with 27 new ones (1,122 together).

- **Every number equals the app.** That was checked for each animal on the example farms of all three versions, with every kind of work in them.
- **Nothing goes without a word.** A weight that was corrected and a dose that was taken back stand under Everything else, with the reason.
- **There and back.** The cattle sheet was loaded into an empty farm. Tags, colours, kinds, breeds in eighths, birth dates, mothers and groups were the same.
- **Another program** opened the file and read the same tags and weights.
- **A large farm** of 504 cattle and 4,000 weights takes less than a second on this computer.

Not tried on a real phone yet. Sending the file with WhatsApp is only on the list for the walk of 2 January.

## What I decided

- **No choice between separate sheets and one sheet.** You wrote that one sheet may not be useful, so it is gone.
- **The column with In the herd, Sold or Died is called Status,** not Now as in the drawing. StockMan reads that word when it loads a list, so sold cattle stay out.
- **More columns than in the drawing,** such as the camp, the last weight, the brand, the father and your own columns from a list. Leaving out is easier than missing something.
- **One sheet and one column always stay.** An empty file helps nobody. Without the tag the app warns, and lets you.
- **What you choose stays on this phone.** It is no part of the farm's records.
- **A sale of several cattle now says "R 45 000 for 3 cattle"** in the history of each. Before, it looked like the price of one.
- **Repaired on the way:** when some cattle stayed behind in a new group, the news named the wrong camp for the group that moved.

## Still open

Nothing.
