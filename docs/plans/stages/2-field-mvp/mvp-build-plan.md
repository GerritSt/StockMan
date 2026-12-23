---
title: Building the MVP foundation in small pieces
summary: Thirteen pieces for look, flow, data capture and setup on one phone, each one tried before the next.
status: draft
share: true
updated: 2026-12-23
---

# Building the MVP foundation

**Draft for Gerrit to decide on. Nothing here is approved for building.** On 23 December 2026 he asked for a good foundation first: "look, feel and flow and data capture and setup". The feature list stays adjustable until he and Ignus have talked.

**What the foundation gives.** On one phone, a farmer brings in the herd, sorts it into groups, and records any of the 17 jobs in the new design. Everything stays on the phone and survives a restart. It uses invented cattle in the Demo app, so it needs no store account, sign-in, server or answer from Ignus.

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
| 6 | **Load an Excel list** | Load a messy list, see what needs a check, undo it | 4 | Large |
| 7 | **A session** | Start from groups, slide through the jobs, weigh and vaccinate in the popup, add an unknown tag | 4 | Large |
| 8 | **Skip, correct, finish** | Correct with a reason, edit or discard an open session, finish and export to Excel | 7 | Medium |

**Stop here and test.** Run the [one-phone checks](field-mvp-testing.md#one-person-one-phone), with 100 invented cattle. They carry over what Alpha never proved on a phone. Repair before going on.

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
| Demo farm | Separate invented data on the phone | Keep it as the place to try each piece |

The older screens keep working in the Development app until their replacement is ready.

## To decide with Gerrit

1. **May the foundation have its own "Build it"?** Recommended. Sharing and statistics then get theirs later, and the feature list can stay open.
2. **When does building start?** After the [MVP design](../../../design/mockups/2026-12-23-mvp-design/README.md) is agreed. Whether that may be before the talk with Ignus is his choice. Only the [assumptions about groups](field-mvp.md#groups-and-camps) could change afterwards, mostly in piece 4.
3. **Where do the records live on the phone?** A small database is recommended over today's plain file, because the herd list, history and later sharing all search the same records. The code design compares both before piece 2 starts.
4. **What happens to old Demo sessions?** Recommended: leave them behind, because they are invented.

## Before the first piece

1. Gerrit agrees the MVP design, including its [open questions](../../../design/mockups/2026-12-23-mvp-design/README.md#to-agree).
2. Screens not drawn yet are drawn: loading a list, adding by tag and sorting the herd into groups the first time.
3. The [code design](../../../development/code-design-template.md) for part 1 is written, then the pieces become tasks.
4. Gerrit sees all three together and says "Build it", as in the [release procedure](../../release-stages.md#1-design).

Back to [what the field MVP is](field-mvp.md).
