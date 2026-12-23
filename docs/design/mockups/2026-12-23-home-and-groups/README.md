---
title: Round 11 · Home page and whole groups
summary: Three home pages with a different purpose, and moving, dipping, counting and sorting whole groups of cattle.
status: draft
share: false
updated: 2026-12-23
---

# The home page and whole groups

**Built and reviewed on 23 December 2026. Gerrit picked the farm page to work with and for looks, and calls it close.** The fourth of the [capture screens](../stockman-design/README.md#capture-screens-in-order), together with the home page he asked about. Design only, no build approval.

Open [index.html](index.html) in a browser. All cattle and products are made up. The seven steps beside the phone tick themselves when they match.

## The home page

He asked whether the home page was centred around the session. **It was.** The largest button started a session and the list below it held earlier sessions. Birth, buying, selling and groups were added around it later.

He named three possible goals. Each is now a home page of its own, with the same work behind it.

| Version | What it is for | Strong | Weak |
| --- | --- | --- | --- |
| [1 · Dashboard](1-dashboard.png) | What needs attention, what is coming up, where the groups are and what was done. **Record work** stays at the bottom. | Tells the farmer something without asking | The longest page. Recording takes one more tap. |
| [2 · Starting place](2-starting-place.png) | Every job is a button. The rest is one row each. | Fewest taps, and nothing to look for | Shows only how many things need attention, not which |
| [3 · Farm page](3-farm-page.png) | A large photo, the herd in numbers, groups with their camps and photos. Work, Herd and Groups have pages of their own, with buttons at the bottom. | Feels like the farmer's own farm. Every page is one tap away. | What needs attention is on the Work page, with only a number on the first page |

**Proposed:** start from the dashboard and give it the four bottom buttons of version 3. The columns above are a judgement, not a test with farmers.

## What his review of cattle in and out changed

| His note | Now |
| --- | --- |
| Filter buttons, but “a bit to animated” | Flat buttons in one ruled bar instead of round ones, and filtered rows no longer fly. This reads “animated” as both playful and moving. To confirm. |
| “In or out, is not really clear” | Gone. **Birth**, **Buy cattle** and **Sell cattle** are named with the other work. The plus in the herd says **Add cattle**, born here or bought. |
| Not everything should be “named clear” | Each item has its own answers: a check is better, same, worse or not needed. A missing animal is found, or still missing without reminders. A reminder is done or comes back later. A calf gets its tag or stays without one. |
| No accidental clearing, “maybe you can only clear an attention point from a cattle card” | A row only opens the card. There, **Update** or **Check** opens the answers, so it takes two deliberate taps, and Undo follows. |

The list of what needs attention is sorted by what it asks: to check, missing, reminders, no tag, groups. A count that did not match and cattle without a group are in it too.

## Work with a whole group

[Move and dip](4-move-and-dip.png), [count](5-count.png), [attention and sorting](6-attention-and-sorting.png). Each opens from the home page and from the group's own page, which also shows its history.

| Job | Asks | Then |
| --- | --- | --- |
| Move | Group, camp, who stays behind, when | The camp of the group changes, and with it the camp of every animal in it. Whoever stays behind goes into a new group, or into one that is already in that camp. |
| Dip | Groups, product, days without slaughter, who was not dipped, when | A last look with the number of cattle and the slaughter date. Every dipped animal gets it in its history. |
| Count | Group, and the number, typed or tapped once per animal | All there, short or too many. The number on the list shows only after saving, so nobody copies it. |
| Sort into groups | Tick cattle, then a group or a new one | For a list that was loaded without groups, and for adding cattle to a group |

- **A short count** offers to tick who is there. Whoever is not ticked is marked missing after a last look. Left alone, it stays under what needs attention.
- **Too many** offers to find who does not belong and puts them in this group.
- **Missing cattle** are left out of a move, a dip and a count, and the page says so.
- **An older slaughter date** is never shortened by a dip.
- **A move dated before the last one** is refused.
- **Undo** follows each of them.

**Proposed here and not agreed:** staying behind means another group, one product per dip without a batch number, and a dip as a group record without an amount per animal.

## Not drawn

A camp that is too full or has to rest, camps on a map, moving part of a group half-way, dip strength, a dip or count during a session, two people counting, a group with no cattle left, changing the farm photo, a failed save and what happens without signal.

## Result

| Question | His pick |
| --- | --- |
| Which home page would you rather work with? | 3 · Farm page |
| Which one looks best? | 3 · Farm page |
| Which one is best for farmers? | No pick |
| How close is this to what you have in mind? | Close |

**What the home page is for:** “I envision the home page as a place where the farmer lands and can see his farm and cattle and almost give him that proud feeling of a King watching over his land. Almost that feeling I get when playing Clash of Clans and viewing everything and feeling proud. I also like the idea of the Photos, this ties into him viewing his precious cattle.”

**His own taste:** “I like the different page setup better, feels more natural. We can still decide on the actual pages, such as for statistics etc.”

**For farmers:** “Having the groups to formal or strick might tip up farmers who does not necesseraly follow strick grouping and camping rules, just remeber this, nothing really to change except if you feel there is”

**Later:** “I don't think we need to perfect the home screen now, but things such as a map of the farm and camps and where cattle are could be a cool nice to have feature.”

All seven steps matched, in version 3, with 49 taps in 274 seconds.

**What came of it:** the farm page with Farm, Work, Herd and Groups at the bottom is the home page from here on, without another round now. Groups and camps became optional in [the next round](../2026-12-23-no-signal-two-phones/README.md#groups-and-camps-stay-optional).

## What was checked

All seven steps ran in desktop Chromium with each home page at 390 by 844, 375 by 667 and 320 by 600 pixels and matched, in 48 to 53 taps. Tried separately at 390 by 844: everyone or one animal staying behind, two groups in one camp, wrong dates and names, counts that are right, short and too many, a dip with 0 days, most answers to what needs attention (not better, same, worse, found or staying without a tag), sorting into a new group, starting a session from a group, a birth, a sale, undoing and switching home pages. It has not been tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
