---
title: Building the MVP foundation in small pieces
summary: What Ignus gets on 4 January, with sign-in, print and Word, and what comes after.
status: draft
share: true
updated: 2026-12-23
---

# Building the MVP foundation

**Draft for Gerrit to decide on. Nothing here is approved for building.** On 23 December 2026 he asked for a good foundation first, "look, feel and flow and data capture and setup", and for a first version that Ignus can play with on 4 January 2027. The feature list stays adjustable until they have talked.

**What the foundation gives.** On one phone, a farmer brings in the herd, sorts it into groups, and records any of the 17 jobs in the new design. Everything stays on the phone and survives a restart. It uses invented cattle in the Demo app, so it needs no store account, server or answer from Ignus.

## Ignus's version on 4 January

**He plays with it, with invented cattle.** It is not the farm's test week. No real cattle go in. A second person can join the same farm on another Android phone.

**He can work through one small day.** Register, sign in and start with a sample farm. Find 0017 beside 17. Rename a group and move it to another camp. Add his own made-up tags and sort them into groups. Weigh and vaccinate a group. Correct a weight, finish, and take the result as Excel, Word or paper.

**Gerrit added sign-in, print and Word on 23 December 2026.** He calls them fundamental. He also wants the design well discussed and reviewed first, and only then the tasks, which other AI agents will carry out.

### What that does to 4 January

**On 24 December 2026 Gerrit chose profiles and a shared herd for this version,** knowing that the date may slip. The version grew from ten tasks to fourteen. The new part is [how two phones share one farm](../../../architecture/sharing.md).

**Building starts after one yes for everything.** On 24 December Gerrit chose to wait for the [last screens](../../../design/mockups/2026-12-24-profiles-and-joining/README.md) instead of starting twelve tasks at once. The date now depends on that review: each day earlier is a day more for building.

| When | What |
| --- | --- |
| As soon as Gerrit can, at the latest the evening of Sunday 27 December | He reviews the last screens |
| Right after it | Small changes are worked in and he gives one "Build it" for all fourteen tasks |
| Until Friday 1 January, evening | Building. Each piece can be tried on his phone. **Then building stops** and one fixed test copy is made. |
| Saturday 2 January | The [fourteen checks](../../release.json), by an agent that built none of it, and by Gerrit with **two Android phones** |
| Sunday 3 January | Repairs only |
| Monday 4 January | On Ignus's phone and a second one |

**If "Build it" comes only on 28 December,** four days are left for fourteen tasks. Then sharing will probably miss 4 January.

### What can wait without harm

**The app works on one phone without any sharing,** because a farm goes online only when someone is invited. So Ignus gets a good version on 4 January even if sharing needs more days.

If building runs late, drop work in this order:

1. Taking over a session from another phone
2. The smaller parts of [what the review added](#what-the-review-added)
3. **Sharing as a whole.** The button to invite is then left out, and it follows as an update.
4. The first sorting into groups, then adding by tag

**Never drop** the restart check, the separate dose step, the check that the files are right, or the check that one farm can't see another. If sharing fails that last one, it stays out.

**Not in this version:** Excel loading, which comes right after 4 January, more jobs in a session, one animal at any time, cattle in and out, dip and count, statistics, photos of cattle, phones that link directly, and a real farm.

**The second phone must be an Android phone.** An iPhone can't take part on 4 January, as explained [below](#getting-it-onto-his-phone).

### Sign-in

**One account per person, with email and password.** Agreed by Gerrit for planning on 23 December 2026. In the [guided review](../../../design/mockups/2026-12-24-guided-review/README.md#result) on 23 December 2026 Gerrit asked for a login as modern apps have it, and saw no use for changing person on one phone. That replaces the name and PIN planned before.

- **It fits before 4 January,** because the older app already registers and signs people in through Supabase, the online service it uses. The new screens can reuse that. It has not been tried against the live service for this version.
- **The herd stays on the phone until someone is invited.** The new app does not use the older app's online tables.
- **Signal is needed once,** to register or sign in. After that the app opens without signal, also when the sign-in has expired. This must be tested on a phone.
- **Each account has its own records on the phone.** Signing out leaves them there. A new phone gets a shared farm back after signing in. A farm that was never shared is not on it, and the app says so.
- **Everyone may do everything.** Profiles for farmer, foreman and worker are proposed for the [Beta](../3-beta/beta.md#profiles-for-farmer-foreman-and-worker).

**What it needs from Gerrit,** in the Supabase dashboard:

1. **A new, empty project** for accounts and shared farms. Recommended over the older one, because nobody has checked who can read the farm tables there. It takes only invented cattle for now.
2. **Switch off Confirm email** in that project while Ignus plays. The [built-in email service](https://supabase.com/docs/guides/auth/auth-smtp) sends only to members of the project's own team, and two messages an hour, so Ignus would never get the confirmation.
3. **Put the project's address and public key** in the settings file on the laptop. They never go into Git or a chat.
4. **Paste one file into the project,** once the [farm service](../../../../tasks/2026-12-24-farm-service.md) is built and checked. A short guide comes with it.

**Two limits.** A forgotten password can't be reset by email until an email service is set up, so the version for Ignus offers no such link and Gerrit helps by hand. A free project [pauses after about a week with little use](https://supabase.com/docs/guides/platform/free-project-pausing). Check that it runs on 3 January. Records on the phone are not touched by a pause.

### What the review added

**All of these are settled** in [round 17](../../../design/mockups/2026-12-24-fourth-review/README.md), the final design for this version. The last column says what goes first if building runs late.

| New piece | Smallest version that is still good | If time runs short |
| --- | --- | --- |
| Email login | Register, sign in, stay signed in, sign out | Stays |
| Sample farm or own cattle at the start | One choice on the first screen | Stays. It is little work. |
| Used products to choose from | Vaccines used before, with their product name. Batch and expiry are filled in again for a new bottle. | Drops third |
| Breed on every added animal | One tap for a breed, or **Not sure** | The breed stays |
| Breed mixes in eight parts | Up to four breeds. Gerrit chose this way on 24 December. | **Drops first.** The record already keeps shares. |
| Profile and settings page | Name, farm name and sign out | **Everything else drops second** |

After these come sorting into groups and adding by tag, as below. Gerrit left this order to our recommendation on 23 December 2026.

**Three pages at the bottom: Farm, Work and Herd.** Gerrit removed the Groups page the same day, because managing groups is not complex enough for a page of its own. Tapping a group on the farm page still opens it, and that page stays clean. Groups and camps are made under the three dots on the herd page. Gerrit said yes on 24 December.


**The Excel list moves to right after 4 January.** Its check screen was not clear to Gerrit and must be drawn again.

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
| The pages at the bottom | Piece 1, and where later pages open from |
| The herd list or animal card | Piece 3 |
| The session table, popup or number pad | Piece 7, the largest screen |
| Finishing with cattle left, taking back a dose, or the unusual weight limit | Pieces 2, 7 and 8, because these are rules |
| How a group works | Pieces 2 and 4 |
| The printed page | Piece 13 only |

Gerrit accepted [round 17](../../../design/mockups/2026-12-24-fourth-review/README.md) as the final design for this version on 24 December 2026.

### How it is built

The [code design](mvp-code-design.md) says how the parts fit. Each task below is written so that an AI agent without any other context can do it. They wait for Gerrit's "Build it".

| | Task | Waits for |
| --- | --- | --- |
| 1 | [Farm record](../../../../tasks/2026-12-23-farm-record.md), with people | |
| 2 | [Look and pages](../../../../tasks/2026-12-23-look-and-pages.md) | |
| 3 | [Sign-in and people](../../../../tasks/2026-12-23-sign-in-and-people.md) | 1, 2 |
| 4 | [Herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md) | 1, 2 |
| 5 | [Groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md) | 1, 2, 4 |
| 6 | [A session](../../../../tasks/2026-12-23-group-session.md) | 1, 2 |
| 7 | [Excel, Word and print](../../../../tasks/2026-12-23-session-files.md) | 1, 2 |
| 8 | [Add by tag](../../../../tasks/2026-12-23-add-by-tag.md) | 4, 5 |
| 9 | [Correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) | 6, 7, 8 |
| 10 | [Farm service](../../../../tasks/2026-12-24-farm-service.md) | |
| 11 | [Share between phones](../../../../tasks/2026-12-24-share-between-phones.md) | 1, 10 |
| 12 | [Profiles and joining](../../../../tasks/2026-12-24-profiles-and-joining.md), **waits for its screens** | 3, 5, 6, 8, 11 |
| 13 | [Two phones, one herd](../../../../tasks/2026-12-24-two-phones-one-herd.md), **waits for its screens** | 9, 11, 12 |
| 14 | [The app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md) | 3, 9, 11, 12, 13 |

Three agents can start at once, then four or five. If sharing drops out, task 14 goes on without 11 to 13.

## The pieces

Each piece ends with something Gerrit can try on his phone. The size is a judgement, not a time.

### Part 1 · One working day on one phone

| | Piece | What he can try | Needs | Size |
| --- | --- | --- | --- | --- |
| 1 | **Look and pages** | The simple header, the three pages Farm, Work and Herd, and the list, popup and sheet that every later screen uses | | Medium |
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

1. **Sharing, made ready for real cattle.** The [open list](../../../architecture/sharing.md#before-real-farm-data) and phones that link directly.
2. **Statistics.**
3. **[Ready before other testers](field-mvp.md#ready-before-other-testers).**

The [path to the stores](mvp-to-stores.md) still applies. No real cattle go in before sharing, backup and the [safety checks](field-mvp-testing.md#step-1--safety-with-invented-cattle) work.

**Records are made for sharing** in piece 2: from the first day every record gets its own permanent ID, the person, the time and the farm, and nothing is ever overwritten. A [separate experiment](../../../architecture/sync.md) already shared weights saved that way between two simulated phones.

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

1. **The [screens for profiles, joining and two phones](../../../design/mockups/2026-12-24-profiles-and-joining/README.md).**
2. **"Build it" for all fourteen tasks,** after that. One yes covers the screens, the code design and the tasks. Bringing the checked code into development can be part of it.

Two technical choices are made in the code design. Records stay in one plain file that is only added to, not a database. Old Demo sessions are left behind, because they are invented.

Back to [what the field MVP is](field-mvp.md).
