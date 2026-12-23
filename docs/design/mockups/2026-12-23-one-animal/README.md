---
title: Round 9 · One animal at any time
summary: Treat, death, missing and a new tag for one animal, from the herd list or during a session that now starts from groups.
status: draft
share: false
updated: 2026-12-23
---

# One animal at any time

**Built 23 December 2026. Waiting for Gerrit's view.** The second of the [capture screens](../stockman-design/README.md#capture-screens-in-order) in the order he agreed. Design only, no build approval.

Open [index.html](index.html) in a browser. All cattle and medicines are made up. The eight steps beside the phone tick themselves when they match.

## What his review of the whole session changed

[Screens](3-groups-and-adding.png).

| His note | Now |
| --- | --- |
| Sessions “based on groups and multiple groups can be chosen”, with camps still shown | The start page shows groups with a box to tick. The camp stands small below each name. |
| “simply choose the group and the activities and then it should immediately go to the herd list” | One page, one button, then the list. A vaccine or dewormer still asks for its bottle on that page. |
| A tag that is not on the list “should give the option to add cattle which ultimately also move that cattle from one group to another” | Searching a tag also looks in the other groups. The button says **Move 22 to Heifers and add**. With several groups in the session he chooses which one. |
| “once other fields are chosen after the weight, the keyboard should disapear” | The number pad goes away at the first other choice. The weight stays, marked not saved. |

**Added without being asked:** a second, smaller button adds the animal and keeps it in its own group, for a visitor. Otherwise a wrong move is easy. The page asks him whether to keep it.

Missing cattle are left out when a session starts. When one turns up, adding it marks it as found.

## The herd list

**My herd** opens from the opening page. It is the same ruled list, by group, with small tabs for each group and for what needs checking. A row shows the last weight and anything that needs attention, such as "No slaughter until 6 Jan 2027". A search also finds an animal by its former tag.

**To check** on the opening page lists cattle whose check is due and cattle that are missing.

## The animal's card, two versions

Only this part has versions. The forms behind it are the same, and the choice can change while he works.

| Version | How it works | Strong | Weak |
| --- | --- | --- | --- |
| [1 · Jobs on the card](1-jobs-on-the-card.png) | Treat, New tag, Missing and Death are on the card. The history opens below. | One tap less for each record | The history is a tap away, and more jobs will need more room |
| [2 · History on the card](2-history-on-the-card.png) | The card shows what happened to the animal. **Record** opens the jobs. | Earlier treatments are seen before a new one | One more tap for each record |

The last two columns are a judgement, not a test with farmers.

## The four jobs

[Screens](4-tag-death-missing.png). The fields follow the [common jobs design](https://github.com/GerritSt/StockMan/blob/claude/project-thread-ts70j9/docs/design/common-activities.md).

| Job | Asks | Then |
| --- | --- | --- |
| Treat | Problem, medicine, dose, days without slaughter, when to check again, when given | A last look with everything in it. A slaughter date and a check on the animal. |
| New tag | New number, and why the old one goes | Same animal and history. A number in the herd is refused, and 42 warns that 0042 exists. |
| Missing | When last seen, police case number if any | Stays in the herd, marked missing, until **Found** |
| Death | Cause, when found, a note if any | A last look with the herd count. Leaves the list, and the history stays under **Left**. |

- **Undo** shows after every record, on the card or below the list.
- **Check now** asks if it is better, the same or worse, and when to look again.
- **During a session** the same four jobs open from the animal's popup. A dead or missing animal skips its open jobs with that reason.
- **Leaving a half-filled form** asks first.

**Proposed here and not agreed:** recording a problem with no medicine, the reason for a new tag, filling in the days without slaughter from the last use of that medicine, and refusing the number of an animal that left the herd.

## Not drawn

Correcting a record later, the batch and expiry of a medicine, a new tag in another colour, several medicines at once, a full page for one animal, reminders outside the app, a new animal from the list, a failed save and what happens without signal. New cattle are the [next step](../stockman-design/README.md#capture-screens-in-order).

Days without slaughter come from what the farmer types. The rules for medicine records still need a vet.

## Result

No view yet.

## What was checked

All eight steps ran in desktop Chromium with both cards at 390 by 844, 375 by 667 and 320 by 600 pixels and matched. Tried separately at 390 by 844: two groups, a missing animal that turns up, adding without moving, an unknown tag, a duplicate and a similar number, a wrong dose, a date after today, leaving a form, undo for adding, treating, death and a new tag, a death during a session, finishing and switching cards. It has not been tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
