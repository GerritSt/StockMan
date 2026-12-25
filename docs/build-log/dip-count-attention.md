---
title: Dip, count and what needs attention
summary: You can dip and count whole groups, start other jobs from the Work page, and see in one list what is waiting.
updated: 2026-12-25
---

# Dip, count and what needs attention

## What it does

- **Six buttons on the Work page:** Move a group, Dip, Count, Birth, Buy cattle and Sell cattle. A worker sees Dip, Count and Birth.
- **Dip** takes one or more groups at once. You choose the product, the days without slaughter, and who was not dipped. Before it is saved you see how many cattle it is, and until when they can't be slaughtered.
- **Count** has one big area to tap, once for each animal. You can also type the number. The number that should be there shows only after you save, so nobody counts towards it.
- **Too few?** You tick who is there. The app asks "Mark 2 cattle as missing?" and only does that after your yes.
- **Too many?** You choose which animals don't belong, and they are put in the group where you counted them.
- **Needs attention** is one list on the Work page: animals to check, missing cattle, reminders, cattle without a tag and groups with a wrong count. The first five show, and "Show all" gives the rest. The number on the Work button is the length of that list.
- **Dip and Count are also on the page of a group.** A wrong count stays at the top of that page until it is solved.

A count never changes the herd by itself. It is only written down.

In each pair, the approved design is on the left and the app on the right. The numbers differ because the app has its own invented cattle.

![Dipping, a short count, a group and the whole list, beside the design](pictures/dip-count-attention-beside-design.png)

The Work page, and the question before cattle are marked as missing:

![The Work page](pictures/dip-count-attention-work.png) ![Mark as missing](pictures/dip-count-attention-missing.png)

## Where to look

In `stockman/lib/screens/farm/`:

- `dip.dart` is the page for dipping.
- `count.dart` is the page for counting, with its result.
- `find_who.dart` finds who is missing, or who does not belong.
- `pick_groups.dart` draws the groups to choose from. Moving a group uses it too.

In `stockman/lib/screens/work/`:

- `work_tiles.dart` has the six buttons.
- `attention_list.dart` makes the list. The number on the button comes from the same place, so the two can't differ.

Two small parts are shared by several pages, in `stockman/lib/screens/look/`: `sign_button.dart` draws a button with a sign, and `leave_page.dart` asks before you leave a page that is not saved.

## How it was tested

All 849 tests that run on the computer passed. One more needs a local copy of the online service and was left out. The tests for this part check, among other things:

- A dip of two groups without one animal. That animal keeps its own slaughter date, and a dip never makes a date earlier.
- A short count, one animal too many, and a missing animal that came back.
- A phone that can't save. Everything you filled in, tapped or ticked stays.
- A worker can dip, count and say who is missing, but can't put an animal in another group.
- The list and the number on the button, with one of every kind waiting.
- Everything fits on a very small phone with letters 1.3 times as large.

Three faults were put in on purpose: forgetting who was not dipped, marking an animal as missing without asking, and showing the list to a worker. The tests caught all three.

![A small phone with large letters](pictures/dip-count-attention-dip-small.png)

Not tried on a phone yet.

## What I decided

- **"Show all" opens its own page.** In the design it opens the herd list with a filter. But groups and things to try are not animals, so they don't fit in the herd list.
- **A row only opens the animal or the group.** You answer there, where you can see the rest of its story. So giving an animal its first tag takes one more tap than before.
- **A worker has no such list,** and no number on the button. Their page shows their own work of today, as in the design.
- **Someone who was missing can turn up in a count.** When there are too many, missing cattle can be chosen too, and then they are no longer missing.
- **A count, a dip and an answer can be undone** for a few seconds, with Undo at the bottom.
- **Missing cattle are left out of a dip.** The page shows their tags, so you see who.
- **A farm without groups** can make its first one on the page for dipping or counting.
- **With large letters the name stands above the field,** on every page with a form. Beside it, "slaughter" was cut in two.
- **Some older tests were changed** because the Work page is longer or a tap was added. They scroll down first or close one more page. What they check is the same.

## Still open

- The vet's visit has no page yet. It is planned for after 4 January.
