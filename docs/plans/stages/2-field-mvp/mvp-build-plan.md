---
title: Building the MVP foundation in small pieces
summary: Seven pieces on Ignus's phone on 4 January, then six more, each one tried before the next.
status: draft
share: true
updated: 2026-12-23
---

# Building the MVP foundation

**Draft for Gerrit to decide on. Nothing here is approved for building.** On 23 December 2026 he asked for a good foundation first, "look, feel and flow and data capture and setup", and for a first version that Ignus can play with on 4 January 2027. The feature list stays adjustable until they have talked.

**What the foundation gives.** On one phone, a farmer brings in the herd, sorts it into groups, and records any of the 17 jobs in the new design. Everything stays on the phone and survives a restart. It uses invented cattle in the Demo app, so it needs no store account, sign-in, server or answer from Ignus.

## Ignus's version on 4 January

**He plays with it, with invented cattle.** It is not the farm's test week. No real cattle go in, and nothing is shared between phones.

**He can work through one small day.** Look around the four pages. Find 0017 beside 17. Rename a group and move it to another camp. Add his own made-up tags and sort them into groups. Weigh and vaccinate a group in one session, correct a weight, finish and open the Excel file.

### Dates

| When | What |
| --- | --- |
| Sunday 27 December, evening | **Design stops** for this version. Later wishes wait until Ignus has tried it. |
| On Gerrit's "Build it" | The farm record is built first, because no screen decision changes it. |
| 28 to 31 December | The screens, one piece at a time. Gerrit can try each one on his phone. |
| Friday 1 January | **Building stops.** One fixed test copy is made. |
| 1 and 2 January | The [eight checks](../../release.json), by a chat that built none of it, and by Gerrit on a phone |
| Sunday 3 January | Repairs only |
| Monday 4 January | On Ignus's phone |

### What must be in, and what waits

| | Pieces |
| --- | --- |
| **Must be in** | 1 look and pages, 2 farm record, 3 herd and animal, 4 groups and camps, 5 add by tag, 7 a session with weigh and vaccinate, 8 skip, correct and finish |
| **Only if the first seven are ready by 31 December,** in this order | 6 Excel list, 9 more jobs in a session, 10 one animal any time, 11 cattle in and out, 12 dip and count |
| **Not in this version** | 13 print and Word, sign-in, two phones, statistics, photos, adding a real farm |

**If the seven are late,** drop work in this order. Sorting several tags at once goes first, then reopening a finished session's list, then the farm page beyond its totals and open work. **Never drop** the restart check, the separate dose step or the Excel check. If those fail on 3 January, Ignus gets the browser design to play with, and the app follows when it is right.

Anything from the second row needs its own short yes from Gerrit. The [release record](../../release.json) covers only the seven.

### Getting it onto his phone

**Ignus has an Android phone,** so the app can be installed directly, without a store.

1. Gerrit's laptop builds one Demo file from the fixed copy. It installs beside the Development app and replaces an older Demo.
2. **Best way: Gerrit connects the phone by cable and installs it from the laptop.** That avoids Android's checks on downloaded apps.
3. **If they are not together,** Gerrit sends the file, for example on WhatsApp. Android asks Ignus to allow the install and may warn about an unknown developer. Send it by 2 January. Google starts [checking developers worldwide](https://developer.android.com/developer-verification) from 2027, and [one report](https://digitaltrends.com/phones/google-to-make-sideloading-harder-android-developer-checks-january) says an unchecked app then needs a 24-hour wait. We don't know when this reaches South Africa.
4. **Every update comes from the same laptop.** Android refuses an update signed on another computer, and removing the app deletes its records.

A Demo file made for sharing has not been tried yet. It is part of the last task, and is first tried on Gerrit's phone.

**An iPhone waits until before the farm's test week,** because one of the farm's two phones may be one. That is not confirmed. It needs the paid Apple account, a Mac to build on and Apple's TestFlight, as in the [path to the stores](mvp-to-stores.md). On 4 January an iPhone owner can use the browser design.

### If the design review changes something

The plan follows the [MVP design](../../../design/mockups/2026-12-23-mvp-design/README.md) as drawn.

| A change to | Touches |
| --- | --- |
| Background, header, colours | Piece 1 only |
| The four pages at the bottom | Piece 1, and where later pages open from |
| The herd list or animal card | Piece 3 |
| The session table, popup or number pad | Piece 7, the largest screen |
| Finishing with cattle left, taking back a dose, or the unusual weight limit | Pieces 2, 7 and 8, because these are rules |
| How a group works | Pieces 2 and 4 |

Adding by tag and the first sorting are being drawn now. Piece 5 waits for Gerrit's view of them.

### How it is built

The [code design](mvp-code-design.md) says how. The tasks are [farm record](../../../../tasks/2026-12-23-farm-record.md), [look and pages](../../../../tasks/2026-12-23-look-and-pages.md), [herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md), [groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md), [add by tag](../../../../tasks/2026-12-23-add-by-tag.md), [a session](../../../../tasks/2026-12-23-group-session.md), [correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) and [the app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md).

## The pieces

Each piece ends with something Gerrit can try on his phone. The size is a judgement, not a time.

### Part 1 · One working day on one phone

| | Piece | What he can try | Needs | Size |
| --- | --- | --- | --- | --- |
| 1 | **Look and pages** | The simple header, the four pages Farm, Work, Herd and Groups, and the list, popup and sheet that every later screen uses | | Medium |
| 2 | **One farm record** | Nothing new to see. Cattle, groups, camps and every job are kept in one place on the phone, with full history. | | Large |
| 3 | **Herd and animal** | Find 0017 beside 17 in one herd list, open the card, see its history | 1, 2 | Medium |
| 4 | **Groups and camps** | Make and rename a group, move it to another camp, give an animal another group | 3 | Medium |
| 5 | **Add by tag** | Set the shared details once, then type one tag after another | 4 | Small |
| 6 | **Load an Excel list** | Load a messy list, see what needs a check, undo it. This is [phase 1 of loading](../../../architecture/farm-data-loading.md), without AI. | 4 | Large |
| 7 | **A session** | Start from groups, slide through the jobs, weigh and vaccinate in the popup, add an unknown tag | 4 | Large |
| 8 | **Skip, correct, finish** | Correct with a reason, edit or discard an open session, finish and export to Excel | 7 | Medium |

**Stop here and test,** also when piece 6 waits. Run the [one-phone checks](field-mvp-testing.md#one-person-one-phone), with 100 invented cattle. They carry over what Alpha never proved on a phone. Repair before going on.

### Part 2 · The other 15 jobs

| | Piece | Jobs | Needs | Size |
| --- | --- | --- | --- | --- |
| 9 | **More jobs in a session** | Ear tags, condition, inspect, pregnancy, deworm | 8 | Medium |
| 10 | **One animal, any time** | Treat, new tag, missing, death | 3 | Medium |
| 11 | **Cattle in and out** | Birth, buy, sell | 10 | Medium |
| 12 | **Whole groups** | Dip, count. Moving a group is already in piece 4. | 4 | Small |
| 13 | **Print and Word** | A finished session on paper or in Word | 8 | Small |

Pieces 1 and 2 can be built side by side. So can 5, 6 and 7, and later 10, 12 and 13.

## What comes after

1. **Sharing.** Sign-in, two phones on one farm, sending when there is signal, and handing over.
2. **Statistics.**
3. **[Ready before other testers](field-mvp.md#ready-before-other-testers).**

The [path to the stores](mvp-to-stores.md) still applies. No real cattle go in before sharing, backup and the [safety checks](field-mvp-testing.md#step-1--safety-with-invented-cattle) work.

**This turns the earlier order around.** The plan had sharing first, because everything else is saved through it. The foundation now comes first, as Gerrit asked. The risk is that records must be changed later so that two phones can share them. Piece 2 limits that: from the first day every record gets its own permanent ID, the person, the time and the farm, and nothing is ever overwritten. A [separate experiment](../../../architecture/sync.md) already shared weights saved that way between two simulated phones.

## What the app has today

| Part | Today | Plan |
| --- | --- | --- |
| Sessions, weights, vaccinations, corrections | Saved safely on the phone in one file per person. Tested by computer. | Keep the rules and tests. Move the records into piece 2. |
| Excel export | Works | Keep |
| Herd, add cattle, cattle information | Older screens that ask the server each time and stop without signal | Replace in pieces 3 to 5 |
| Groups | A word on each animal, beside a camp | Replace in piece 4 |
| Loading a list | Does not exist. The app can open the phone's file picker. | New in piece 6 |
| Demo farm | Separate invented data on the phone | Becomes the new app, with its own fresh records |

The older screens keep working in the Development app until their replacement is ready.

## To decide with Gerrit

1. **"Build it" for the seven pieces.** One yes covers the screens, the code design, the tasks and bringing these seven into development after their checks.
2. **Is the [MVP design](../../../design/mockups/2026-12-23-mvp-design/README.md) right,** including its [open questions](../../../design/mockups/2026-12-23-mvp-design/README.md#to-agree)? Needed by 27 December.
3. **Are adding by tag and the first sorting right?** Being drawn.

Two technical choices are made in the code design. Records stay in one plain file that is only added to, not a database. Old Demo sessions are left behind, because they are invented.

Back to [what the field MVP is](field-mvp.md).
