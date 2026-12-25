---
title: Wean calves
summary: One list with the calves that go and the calves that stay, their weights, and the group they go to.
updated: 2026-12-25
---

# Wean calves

The list in two parts that you picked on 25 December in [round 23](../design/mockups/2026-12-25-weaning-list/README.md).

## What it does

- **Wean** stands on the Work page, and on the page of a group that has calves.
- **Going** and **Staying** show who is where, each with its number. Both headings stay in view. **Stays**, **Goes** or a tap on the words of a calf moves it to the other part.
- **A tap on the weight** opens the number pad of a session. A weight is never needed. An odd one is typed twice.
- **A calf that nobody knows the sex of** is asked for once, in its own row.
- **To** is a group of the farm, a new group, or the group they are in.
- **Wean 7 calves** saves it all at once. A heifer calf becomes a heifer, a bull calf a bull, and a castrated calf a steer. **Undo** stands at the bottom afterwards.
- **The weight counts everywhere:** in the herd list, for a dose by weight, and to notice an odd weight later.
- **The history** of the calf says what it became, and that of its mother says **Calf 031 weaned**.

![The list](pictures/wean-calves-list.png) ![The weight](pictures/wean-calves-weight.png) ![Where they go](pictures/wean-calves-where.png) ![Ready to save](pictures/wean-calves-ready.png)

## Where to look

- `farm/weaning.dart`: what is saved.
- `screens/farm/wean.dart`: the page. `wean_parts.dart` and `wean_row.dart` draw the list, and `wean_weight.dart` asks a weight.

## How it was tested

The computer ran every test of the app and all passed, with 18 new ones. They cover a calf that stays, one of which nobody knows the sex, one whose mother was sold, an odd weight, two quick taps, a phone that can't save, undoing and weaning again, and small phones with large letters. The example farm of this version has a weaning in it. Not tried on a real phone yet.

## What I decided

- **The day can be yesterday or earlier.** That line was not in the drawing. It is the same one as for a dip or a birth.
- **After saving you are back on the Work page** with Undo at the bottom, as after a dip or a sale. The drawing had a page of its own for that.
- **It is one record for all of them.** Taking it back later goes for all the calves, and the card says so.
- **A farmer and a foreman may wean,** a worker not, the same as for moving cattle.
- **Missing calves are left out.**

## Still open

- **For Ignus:** are the calves weighed when they are weaned, and do they get a group of their own?
