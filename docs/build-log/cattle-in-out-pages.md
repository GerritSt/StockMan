---
title: A birth, buying cattle and selling cattle
summary: Three pages with which cattle join and leave the herd. Each can be undone, and an abattoir asks about the slaughter date.
updated: 2026-12-25
---

# A birth, buying cattle and selling cattle

## What it does

- **Birth.** You choose the mother, then whether the calf is a heifer or a bull. That is enough. The tag, weight, father and a note can be added. There can be up to three calves, alive or born dead. A calf joins the group of its mother and gets half of each parent's breed. Without a tag it waits under Needs attention.
- **Buy cattle.** You type the tags of cattle from one seller. They can go into a group straight away.
- **Sell cattle.** You tick the cattle, then fill in the buyer. When some may not be slaughtered yet, the page says until which day. An abattoir before that day needs a tick.
- **Herd.** Add cattle now asks how: Type the tags, Born here or Bought. The filter can show the cattle that were sold or died, with the day.

The button always says which animal or how many cattle. Buying and selling first show everything once more, with how many cattle the herd will have. After saving, Undo stands at the bottom.

![A birth, choosing the mother, and three calves](pictures/cattle-in-out-pages-birth-pages.png)

![Buying two cattle, and selling to an abattoir before the slaughter date](pictures/cattle-in-out-pages-buy-and-sell.png)

![Add cattle, the filter, and the cattle that left](pictures/cattle-in-out-pages-herd-page.png)

## Where to look

- `stockman/lib/screens/herd/in_and_out/birth.dart`, `buy.dart` and `sell.dart`: one file for each page. The small parts they use are beside them.
- `stockman/lib/screens/herd/in_and_out/slaughter_dates.dart`: the lines about the slaughter date.
- `stockman/lib/screens/look/leave_page.dart`: the question when you go back without saving.
- `stockman/lib/screens/herd/herd_filter.dart`: what the herd list shows.

## How it was tested

- The tests are in `stockman/test/screens/herd/in_and_out/`. They save each kind of birth, a purchase and a sale, and undo them.
- A tag that is in the herd, was typed twice, or belonged to an animal that left is refused.
- When the tick for an abattoir is given and another animal is added that is also too early, the page asks again.
- With a full phone nothing is saved, everything typed stays, and a second try works.
- Every page was opened on a phone 320 pixels wide with letters 1.3 times as large. Pictures at 360 pixels were laid beside the design.
- It was not tried on a real phone.

## What I decided

- **The tick for an abattoir counts only for the cattle it was given for.** Changing the cattle, the day or the buyer can make the page ask again.
- **"Not known" is chosen as the father at first,** because with several bulls nobody may know.
- **The colour of a calf's tag** is only asked once a tag is typed. It starts with the colour of the mother.
- **A calf above 80 kg** gets a warning to read the scale again. It can still be saved. The number is my guess.
- **A price such as 14,500** is refused, because it can mean fourteen rand fifty or fourteen thousand five hundred. 14 500 and 14500,50 are fine.
- **Missing cattle** can't be sold or chosen as a parent until they are found.
- **Going back** with something filled in asks first.
- **A worker** may record a birth, but not buy or sell.

## Still open

- A heifer that has calved stays a heifer in the herd. Should she become a cow by herself? Good to ask Ignus.
- Is 80 kg the right limit for the warning?
- A sale or purchase during a session is not possible. It was left out on purpose.
