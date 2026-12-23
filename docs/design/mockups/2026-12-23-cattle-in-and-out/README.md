---
title: Round 10 · Cattle in and out
summary: Birth, buying and selling, with one herd list for all cattle in two versions, names for groups and a Clear button for what needs attention.
status: draft
share: false
updated: 2026-12-23
---

# Cattle in and out

**Built and reviewed on 23 December 2026. Gerrit picked the filter buttons on all three questions and calls it close.** The third of the [capture screens](../stockman-design/README.md#capture-screens-in-order) in the order he agreed. Design only, no build approval.

Open [index.html](index.html) in a browser. All cattle, buyers and medicines are made up. The eight steps beside the phone tick themselves when they match.

## What his review of one animal changed

| His note | Now |
| --- | --- |
| My herd “should not be mainly split in groups but rather some other way to do filtering” | One list for the whole herd, in tag order. Two ways to filter it, [below](#my-herd-two-versions). |
| It should be easy to say that something no longer needs attention | **Clear** beside each line, on the opening page, in the list and on the animal's card. One tap, no reason asked, and Undo follows. |
| Showing what needs attention helps “a farmer remember things” | **Remind me** on the card takes a note of his own, for today or in 1, 3 or 7 days |
| “enable a farmer to change a group name” | **Groups** opens from the opening page. A group can get a name, move to another camp or be new. [Screens](5-attention-and-groups.png). |
| An animal kept apart: “he can simply make another group” | **Change group** on the card offers **New group** with its camp |
| Let me choose, for an animal from another group | Both buttons stay |

**What Clear leaves alone.** A slaughter date cannot be cleared, because it protects whoever eats the meat. A missing animal leaves the attention list but stays marked missing until it is found. The history says what was cleared.

**The card.** It keeps the jobs, now as small tiles because there are up to eight. Neither card looked best to him and he did not say why, so the page asks.

## My herd, two versions

Only this part has versions.

| Version | How it works | Strong | Weak |
| --- | --- | --- | --- |
| [1 · Filter buttons](1-filter-buttons.png) | Buttons above the list for Attention, Group, Kind and the order. Each row says in words what is going on. | Reads like sentences. The camp and any warning are in the row. | Fewer cattle fit on the screen |
| [2 · Columns](2-columns.png) | The table from the session, with Kind, Group, Weight and Attention. A heading reorders, and several headings work together. One Filter button hides the rest. | More cattle at once, and it works like the session he picked | Marks instead of words. The camp is only on the card. |

The last two columns are a judgement, not a test with farmers.

## The three jobs

They open from **In or out** on the opening page, the plus in My herd, and the animal's card. [Birth and buy](3-birth-and-buy.png), [sell](4-sell.png).

| Job | Asks | Then |
| --- | --- | --- |
| Birth | Mother, then heifer or bull, alive or born dead, tag and weight if known. Up to three calves. | A live calf joins its mother's group. Without a tag it shows as **No tag** and needs attention. The mother's history has the birth. |
| Buy | Tag and kind of each animal, seller, group, total price if known | A last look with every tag, the group's camp and the herd count |
| Sell | Cattle ticked in the same filtered list, buyer, total price if known | A last look with every tag and the herd count. They leave the list, and their history stays under **Sold or dead**. |

- **Slaughter dates at a sale.** An active date always shows. For an abattoir the button waits until **Sell before that date anyway** is ticked. It does not block. The app never says that an animal is safe.
- **Tag numbers.** A number already in the herd is refused, one entered twice is refused, and 42 warns that 0042 exists.
- **A tag nobody knows, during a session,** opens Buy with the number filled in. The animal then joins the session.
- **Undo** follows each of them and brings everything back.
- **Leaving a half-filled page** asks first.

**Proposed here and not agreed:** Clear without a reason although skipping and changing ask for one, Remind me, and leaving missing cattle out when choosing what to sell.

## Not drawn

The father of a calf, a calf's mother when another cow raises it, breed and tag colour of new cattle, an animal that comes back after a sale, sale and transport papers, payment, correcting a sale later, removing an empty group, a failed save and what happens without signal.

**For the next step, whole groups:** the farm's list probably has no groups, so 60 to 100 cattle need sorting into groups once. Ticking cattle in the filtered list, as for a sale, could do that.

## Result

| Question | His pick |
| --- | --- |
| Which herd list would you rather work with? | 1 · Filter buttons |
| Which one looks best? | 1 · Filter buttons |
| Which one is best for farmers? | 1 · Filter buttons |
| How close is this to what you have in mind? | Close |

**His own taste:** “Filter buttons would work better, but the current look is a bit to animated. Home page needs some attention, we need to decide what the goal of the home page is and what needs to be shown, it can either act as a dashboard, place to click everything from, or a simple showcase of the farm and then other pages show the different features, is the current home page centred around the session logic?. The needs attention clear buttons is not necessearly correct as attention items is sorted differently, than everyone just being named clear. And we need to ensure a farmer does not accedentally click clear. Maybe you can only clear an attention point from a cattle card.”

**For farmers:** “In or out, is not really clear, don't know if this is the correct place to put the button and also wording is not clear to what the point of the”. The note stops there.

**What should look different about the animal's card?** “It looks fine,”

All eight steps matched, in version 1, with 87 taps.

**What came of it:** [the home page and whole groups](../2026-12-23-home-and-groups/README.md).

## What was checked

All eight steps ran in desktop Chromium with both lists at 390 by 844, 375 by 667 and 320 by 600 pixels and matched. Tried separately at 390 by 844: clearing and undo in three places, a reminder for later, twins with one born dead, a calf without a tag that gets one, duplicate and similar numbers, a sale of a whole group with an active slaughter date, names that already exist, buying during a session, two headings at once and switching lists. It has not been tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
