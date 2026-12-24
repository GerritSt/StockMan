---
title: Find any animal and see its history
summary: The herd is one list you can sort, search and filter. A tap on an animal opens its card with everything that happened to it.
updated: 2026-12-24
---

# Find any animal and see its history

## What it does

- **The Herd page is one list** with Tag, Kind, Group and Weight. Tap a heading to sort by it. Tap it again to turn the order around.
- **Search** finds a tag while you type. Type 17, and tag 17 comes first and 0017 below it, each with its own colour.
- **The filter button** shows only some groups, kinds, or cattle that need attention. Each filter in use gets a small label. A tap on the label takes it off.
- **A tap on an animal opens its card.** It shows the tag, kind, breed, group and camp, then its history with the newest on top. When another tag looks alike, the card says so: "0017, not 17".
- **An animal that may not be slaughtered yet** says so in the list and on its card, with the date.
- A corrected weight shows the new weight, the old one and the reason.

In each pair below, the approved design is on the left and the app on the right. The numbers differ because the app has its own invented cattle.

![The list, the filter and the card beside the design](pictures/herd-and-animal-beside-design.png)

Sorted by weight, a search for 17, and an animal that may not be slaughtered:

![Sorting, searching and the slaughter date](pictures/herd-and-animal-more.png)

## Where to look

All in `stockman/lib/screens/herd/`:

- `herd_page.dart` is the page itself, with the search.
- `herd_list.dart` draws the headings and one row. Other pages can use the same row.
- `herd_filter.dart` decides which cattle show and in what order.
- `animal_card.dart` is the card.
- `animal_history.dart` turns what was recorded into the lines of the history.

## How it was tested

All 280 tests of the app passed on the computer. 24 of them are for the herd list and the card:

- 0017 and 17 stay apart in the list, in the search and on the card, and a tap opens the right one.
- With 100 cattle only the rows on the screen are drawn. Sorting and searching stay far below a tenth of a second.
- A farmer sees the buttons to add and sort cattle into groups. A worker can only look.
- Corrected, skipped and discarded work reads correctly in the history.
- Everything fits on a very small phone with letters 1.3 times as large.

Seven faults were put in on purpose, one at a time. The tests caught all seven.

![A small phone with large letters](pictures/herd-and-animal-small-phone.png)

Not tried on a phone yet. A phone must show how the list scrolls and how it reads in the sun.

## What I decided

- **The history is open at once.** The design hid part of it behind an extra tap.
- **Cattle without a weight or group stay at the bottom,** in both directions. Otherwise turning the order around fills the top with empty rows.
- **A new sort or filter goes back to the top of the list.**
- **"Needs attention" is only in the filter when there is something:** no tag yet, or two phones that disagree.
- **Nothing disappears from the history.** Work from a discarded session stays, with the words that it does not count.
- **A name stands beside the work only when more than one person is on the farm.**
- **Small letters work too.** Typing b-04 finds B-04.
- **The page is five short files** instead of one long one, so that each does one thing.

## Still open

- **Add cattle**, **Put in a group**, **New group**, **New camp** and **First tag** open their pages, but other tasks fill those.
- The design has **Change group** on the card. Changing an animal was outside this task, so the button is left out until it works.
- The breed can't be added from the card yet.
- An animal that got a new tag is not found by its old tag. The old tag does stand in its history.
- Photos of animals come later.
