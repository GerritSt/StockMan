---
title: Building the MVP foundation in small pieces
summary: What Ignus gets on 4 January, with sign-in, roles, print and Word, and what comes after.
status: draft
share: true
updated: 2026-12-23
---

# Building the MVP foundation

**Draft for Gerrit to decide on. Nothing here is approved for building.** On 23 December 2026 he asked for a good foundation first, "look, feel and flow and data capture and setup", and for a first version that Ignus can play with on 4 January 2027. The feature list stays adjustable until they have talked.

**What the foundation gives.** On one phone, a farmer brings in the herd, sorts it into groups, and records any of the 17 jobs in the new design. Everything stays on the phone and survives a restart. It uses invented cattle in the Demo app, so it needs no store account, server or answer from Ignus.

## Ignus's version on 4 January

**He plays with it, with invented cattle.** It is not the farm's test week. No real cattle go in, and nothing is shared between phones.

**He can work through one small day.** Sign in as the farmer and add a foreman and a worker. Find 0017 beside 17. Rename a group and move it to another camp. Add his own made-up tags and sort them into groups. Let the worker weigh and vaccinate a group. Correct a weight, finish, and take the result as Excel, Word or paper.

**Gerrit added sign-in, profiles for farmer, foreman and worker, print and Word on 23 December 2026.** He calls them fundamental. He also wants the design well discussed and reviewed first, and only then the tasks, which other AI agents will carry out.

### What that does to 4 January

**It is still possible, but there is no spare time.** The version grows from eight tasks to ten, and three more sets of screens must be reviewed. It holds if two things are true:

1. **All designs are reviewed by the evening of Sunday 27 December.** A later review moves Ignus's date by about as much. Shortening the test instead is not advised.
2. **Sign-in works on the phone itself,** as [described below](#sign-in-and-roles). Online accounts need a server, farm access rules and checks that one farm never sees another. That does not fit before 4 January.

| When | What |
| --- | --- |
| Until Sunday 27 December | **Design and review.** The [MVP design](../../../design/mockups/2026-12-23-mvp-design/README.md), adding cattle by tag, sign-in and roles, the printed page and Word. |
| Monday 28 December | The tasks are made final and Gerrit gives his "Build it" |
| 28 December to 1 January | Building. Each piece can be tried on his phone. |
| Friday 1 January, evening | **Building stops.** One fixed test copy is made. |
| Saturday 2 January | The [ten checks](../../release.json), by an agent that built none of it, and by Gerrit on a phone |
| Sunday 3 January | Repairs only |
| Monday 4 January | On Ignus's phone |

### What must be in, and what moves out

| | Pieces |
| --- | --- |
| **Must be in** | Sign-in and roles, 1 look and pages, 2 farm record, 3 herd and animal, 4 groups and camps, 5 add by tag, 7 a session with weigh and vaccinate, 8 skip, correct and finish, 13 Excel, Word and print |
| **Moved out to protect the date** | 6 Excel loading, 9 more jobs in a session, 10 one animal any time, 11 cattle in and out, 12 dip and count. They come right after 4 January. |
| **Not in this version** | Online accounts, two phones on one herd, statistics, photos, a real farm |

**If building runs late,** drop work in this order: the first sorting into groups, then adding by tag, then everything on the farm page except totals and open work. The invented herd is already sorted, so Ignus can still play. **Never drop** the restart check, the separate dose step or the check that the files are right. If those fail on 3 January, Ignus gets the browser design to play with, and the app follows when it is right.

### Sign-in and roles

**Proposed for this version.** The farmer opens the app, enters the farm's name and their own, and chooses a PIN. They add people with a name, a role and a PIN. Each person taps their name and types their PIN. It works without signal, and every record carries the name of the person who made it.

**What this does not do.** It is not yet protection for real farm data, it does not connect two phones, and nobody can recover the farm on a new phone. Online accounts bring that before the farm's test week. The people, roles and records are kept in a form that can be linked to them.

| | Farmer | Foreman | Worker |
| --- | --- | --- | --- |
| See the herd and history | Yes | Yes | Yes |
| Record and skip in a session | Yes | Yes | Yes |
| Add an unknown tag during a session | Yes | Yes | Yes |
| Correct a result, with a reason | Any | Any | Their own, until the session is finished |
| Start, finish or discard a session | Yes | Yes | No |
| Add cattle, make, rename and move groups | Yes | Yes | No |
| Make the Excel, Word or printed list | Yes | Yes | No |
| Add people, change a role or PIN, remove someone | Yes | No | No |
| Later: buy, sell, birth, death | Yes | To decide | No |

Nobody can erase history. An action someone may not do is left out of their screens. This table is for Gerrit to change in the design review. The roles match the administrator, manager and recorder in [farm access](../../../architecture/access.md).

### Excel, Word and print

**One result, three forms.** All three are made from the same finished session, so they can't disagree. Excel keeps one row per animal and job. Word and print share one page with a row per animal and a column per job, followed by skips, corrections, products, batches and the names of those who recorded. Print opens the phone's own print window, which can also save a PDF. The layout is being drawn.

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
| Who may do what | One list of rules in piece 2, and the sign-in screens |
| The printed page | Piece 13 only |

Adding by tag, sign-in with roles, and the printed page are being drawn now. Their tasks stay drafts until Gerrit has reviewed them.

### How it is built

The [code design](mvp-code-design.md) says how the parts fit. Each task below is written so that an AI agent without any other context can do it. **They are drafts.** They become final after the design review.

| | Task | Waits for |
| --- | --- | --- |
| 1 | [Farm record](../../../../tasks/2026-12-23-farm-record.md), with people and what each may do | |
| 2 | [Look and pages](../../../../tasks/2026-12-23-look-and-pages.md) | |
| 3 | [Sign-in and people](../../../../tasks/2026-12-23-sign-in-and-people.md) | 1, 2 |
| 4 | [Herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md) | 1, 2 |
| 5 | [Groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md) | 1, 2 |
| 6 | [A session](../../../../tasks/2026-12-23-group-session.md) | 1, 2 |
| 7 | [Excel, Word and print](../../../../tasks/2026-12-23-session-files.md) | 1, 2 |
| 8 | [Add by tag](../../../../tasks/2026-12-23-add-by-tag.md) | 4, 5 |
| 9 | [Correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) | 6, 7, 8 |
| 10 | [The app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md) | 3, 9 |

Two agents can start at once, then five.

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
| 13 | **Print and Word,** moved forward into Ignus's version | A finished session on paper or in Word | 2 | Medium |

Pieces 1 and 2 can be built side by side. So can 5, 6 and 7, and later 10, 12 and 13.

## What comes after

1. **Sharing.** Online accounts, two phones on one farm, sending when there is signal, and handing over.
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

1. **Is signing in on the phone itself enough for 4 January?** Recommended. Online accounts follow before the farm's test week.
2. **Is the [MVP design](../../../design/mockups/2026-12-23-mvp-design/README.md) right,** including its [open questions](../../../design/mockups/2026-12-23-mvp-design/README.md#to-agree)?
3. **Are the new screens right,** once drawn: adding by tag, sign-in and roles, the printed page and Word?
4. **"Build it",** after that review. One yes covers the screens, the code design and the ten tasks. Bringing the checked code into development can be part of it.

Two technical choices are made in the code design. Records stay in one plain file that is only added to, not a database. Old Demo sessions are left behind, because they are invented.

Back to [what the field MVP is](field-mvp.md).
