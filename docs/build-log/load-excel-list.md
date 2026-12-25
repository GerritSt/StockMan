---
title: Load a cattle list from Excel
summary: Choose an Excel or CSV file, check what each column is, answer what is not clear and load the whole herd. The load can be taken back.
updated: 2026-12-25
---

# Load a cattle list from Excel

**This is in Ignus's version since 25 December.** Gerrit said “Yes, bring them in”. The copy that has it is `mvp.7`.

## What it does

**Add cattle now asks how.** From an Excel list stands beside typing the tags, a birth and a purchase. It opens from the Herd page, and from the Farm page while the farm is still empty.

**The app shows your own sheet with its names on top.** It knows Afrikaans and English headings, such as Oormerk nr, Kleur and Date of birth. It asks only about a column that it does not know. You can give such a column your own name, such as Dipped, and it then stands on the animal. The next file with the same headings needs no questions.

![How to add cattle, choosing the sheets, a question about one column, and all columns named](pictures/load-excel-list-step-1.png)

**Nothing is saved before you see what will happen.** One page counts what is ready, what stays out and why, and what your list does not say. Crossed out rows, a tag that is there twice and a row without a tag are questions. You can answer them now, or load the rest and find them later under Needs attention.

![Before you load, a double tag, what was read, and the questions on the Work page](pictures/load-excel-list-step-2.png)

**A load can be taken back** until something is recorded for one of its cattle. Loading the same file again adds only what is not in the herd yet.

![Questions that waited, the card of an animal, and taking a load back](pictures/load-excel-list-step-3.png)

## Where to look

- `stockman/lib/input/` opens the file and gives plain rows.
- `stockman/lib/farm/list/farmer_words.dart` has the Afrikaans and English words. Add a word here when a farmer's heading is not known.
- `stockman/lib/farm/list/list_check.dart` decides what is ready, what is a question and what stays out.
- `stockman/lib/farm/list/load_list.dart` puts the cattle in the herd and takes them out again.
- `stockman/lib/screens/herd/from_list/` has the pages.

## How it was tested

All lists were invented. No farmer's own file was used.

| Tried | Result |
| --- | --- |
| An Afrikaans Excel file with 100 cattle on three sheets, a title above the headings, a total below, and a sheet of sold cattle | All 100 rows are accounted for: 90 ready, 6 in questions, 4 sold or dead |
| An English CSV file with 40 rows, and a CSV with semicolons from an older Excel | Right, also the letters ê and é |
| 0017 and 17 in one list | Two animals |
| A tag twice, two rows without a tag, two crossed out rows | Asked, and nothing is loaded before the answer |
| The same list loaded again, also with a new row in it | Only the new row is added |
| The app closed and opened, then the questions answered | Everything is there once |
| Taken back, then loaded again | The herd is as it was before, then loaded once |
| A full phone while saving | Nothing is loaded, the app says so, and trying again works |
| Two phones that load the same list without signal | Both end the same, and taking one of the two loads back clears the double tags |
| A list of 5000 cattle | Loaded in less than a second on a computer |
| A PDF, a file with a password, an old Excel file, half a file | Each gets a plain sentence that says what to do |
| The steps for this on 2 January, on the sample farm and with the same file | Each did what the page says |
| Lists, visits of the vet, sales, treatments and undo in any order on two phones without signal, on 120 invented farms | Both phones always ended the same, also after closing the app |
| Every page at 320, 360 and 412 wide, the smallest with letters 1.3 times as large | Everything fits |

**Not tested:** a real phone, its own window to choose a file, and the real list of a farmer.

## What I decided

- **The phone's own window chooses the file.** The design showed the files on the phone as a list, but Android does not let an app look for files by itself.
- **A tag belongs to one animal.** When you say that a double tag is two animals, the first keeps it. The second comes in without a tag, and the app asks you to give it one.
- **What the app can't read stays in your words.** "Einde winter" stands on the animal as its birth date, and so does "Bonsmara x Angus" as its breed.
- **A birth date shows the month by name,** such as 5 Mar 2024, so that a wrong day and month is seen at once.
- **A mother is linked only when her tag is exactly the same.** Otherwise her number stands on the animal.
- **A group in your list is used when it exists, and made when it does not.** Groep 1 and Group 1 are the same.

## Still open

- **Old weights** come in with the list since the evening of 25 December. They have [a page of their own](old-weights.md). `mvp.9` is the first copy that loads them. Older copies only count them.
- **A list that only says male or female.** The app keeps that word on the animal, but can't tell a cow from a heifer.
- **Birth date, kind and mother can't be added on the animal later.** No agreed screen has a place for it. Only the breed can.
- **Your own columns** are on the animal's card, and not yet in Excel files that the app makes.
