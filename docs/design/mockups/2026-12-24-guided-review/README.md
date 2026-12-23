---
title: "Design round 14: one guided review"
summary: Every screen for the version Ignus tries on 4 January 2027, the Excel list and the later stages, in 32 short steps with one question each. Built from shared parts so that one change reaches every screen.
status: draft
share: false
updated: 2026-12-23
---

# Design round 14: one guided review

**Drawn on 23 December 2026 for Gerrit's review on 24 December.** Gerrit asked: “Maybe you need some bulk designing and then a good way to guide me through that and review it”. Open [index.html](index.html) in a browser. All cattle, people and lists are made up. Design only. It does not approve building.

It carries on from [the MVP design](../2026-12-23-mvp-design/README.md) and adds signing in, adding cattle by tag, sorting them into groups, the printed page, the Word file, the Excel list, the farm's numbers and a view for each person.

Screens: [the review on a laptop](1-the-review.png), [who is working](2-who-is-working.png), adding by tag as [only numbers](3-only-numbers.png), [one big tag](4-one-big-tag.png) or [all at once](5-all-at-once.png), [the printed page](6-printed-page.png), an Excel list [one by one](7-one-by-one.png), as [your sheet](8-your-sheet.png) or [as cattle](9-as-cattle.png), [the worker's view](10-worker.png), [the farm's numbers](11-numbers.png).

Real files of the same session: [Word](samples/session.docx), [printed as one table](samples/session-one-table.pdf), [printed job by job](samples/session-job-by-job.pdf).

## The steps

The first four count for many screens, so they are asked first. The suggestions are Claude's.

**For Ignus, 4 January**

| Step | Screen | Question | Suggested |
| --- | --- | --- | --- |
| 1 | The farm page | Which background? | White |
| 2 | Record in a session | How is recording? | Good |
| 3 | The order of the list | Listed by tag, and To do hides those that are done? | Yes |
| 4 | Find an animal | How is the herd list? | Good |
| 5 | An unusual weight | Must a weight more than 12% from what is expected be typed twice? | Yes |
| 6 | A dose ticked by mistake | Should a mistaken dose go back to not given, with the reason kept? | Yes |
| 7 | Skip, correct and finish | How are correcting and finishing? | Good |
| 8 | Finish with cattle not done | May a session finish with cattle not done, all skipped with one reason? | Yes |
| 9 | Start a session | How is starting a session? | Good |
| 10 | A tag that is not in the herd | How is adding an animal while you work? | Good |
| 11 | Sign in | When should the app ask for the PIN? | Only when someone else takes the phone |
| 12 | A name and a PIN | Is a name and PIN on this phone enough for now, where everyone may do everything? | Yes |
| 13 | Someone else carries on | How is changing person during a session? | Good |
| 14 | Add cattle, tag after tag | Which would you rather work with? | 1 Only numbers |
| 15 | Sort a herd without groups | How is the first sorting? | Good |
| 16 | Groups and camps | How are groups and camps? | Good |
| 17 | The printed page | Which printed page? | 1 One table |
| 18 | The Word file | Should Word look the same as the printed page? | Yes, the same |
| 19 | If time runs short | May sorting into groups drop out first, then adding by tag? | Yes |

**Only if time is left**

| Step | Screen | Question | Suggested |
| --- | --- | --- | --- |
| 20 | Check an Excel list | Which would you rather work with? | 3 As cattle |
| 21 | Before the cattle are loaded | How is this last check? | Good |
| 22 | When the Excel list comes | If the rest is ready by 30 December, may this be added for Ignus? | Yes |

**More jobs, next**

| Step | Screen | Question | Suggested |
| --- | --- | --- | --- |
| 23 | One animal, any time | How is it? | Good |
| 24 | Birth, buy and sell | How is it? | Good |
| 25 | Dip and count | How is it? | Good |
| 26 | What needs attention | How is it? | Good |

**Later stages**

| Step | Screen | Question | Suggested |
| --- | --- | --- | --- |
| 27 | A view for each person | Does each person see the right things first? | Good |
| 28 | When the views come | Do these views come in the Beta, when farms with staff join? | Yes |
| 29 | The farm's numbers | Which helps a farmer most? | Coming up |
| 30 | No signal and two phones | How is it? | Good |
| 31 | Hand over between phones | One person records in a session, and several people live in one session comes later? | Yes |
| 32 | The whole design | How close is it to what you have in mind? | None |

## Rules in the new screens

All of these are proposals until Gerrit answers.

- **Signing in.** Name the farm, type your own name and choose a PIN of four numbers, twice. There are no roles and everyone may do everything. It works without signal. The initial at the top right opens the people on this phone, where someone is added or removed, gets a new PIN or takes over the phone. Someone who forgot a PIN gets a new one from another person on the phone.
- **Whose record it is.** Every result keeps the name of the person who recorded it, also when someone else carries on with the session.
- **Adding by tag.** Kind and tag colour stay as chosen until they are changed, so only numbers are typed. Each tag is saved as it is added. In “All at once” the tags are saved together at the end. A wrong tag is renamed and the animal keeps its kind and colour. A tag that is already in the herd is refused.
- **Sorting.** Cattle without a group are put in one by typing the tags or by ticking the rest. Groups and camps stay optional.
- **Print and Word** show the farm, date, group, camp, vaccine, every result, skips and changes with their reasons, the average weight and who recorded. There is a line for a signature.
- **An Excel list** is read as it is, without a template and without artificial intelligence. The app names what each column is and the farmer corrects it. Weights are shown but not loaded. Cattle marked as sold are left out. The whole list can be taken back until work is recorded on it.

## For a later stage

Farmer, foreman and worker views wait for another product stage. Gerrit's starting point: “make a farmer and foreman the same permissions and worker only able to spawn working sessions and do work with the cattle. I think the main difference would come where these 3 profiles have different views and pages etc.” Steps 27 and 28 show a first idea.

## Change one part, reach every screen

Gerrit: “if I see a change to be made it could affect other pages and designs as well and therefore the designs need to change easily”. So each thing is defined once in [src](src/), and `node src/build.mjs` joins the parts into `index.html`. Never edit `index.html` itself.

| To change | Edit |
| --- | --- |
| Colours, lines, buttons and sizes | `look.css`, the colours are at the top |
| The made-up farm, groups and cattle | `1-sample-farm.js` |
| Farm page, sessions, animal card, herd and groups | `2-app.js` |
| Adding by tag and sorting | `3-add-and-sort.js` |
| Signing in and people | `4-people.js` |
| Print and Word | `5-print-and-word.js` |
| The Excel list | `6-excel-list.js` |
| Numbers and views per person | `7-later-stages.js` |
| The steps, questions and suggestions | `8-review-steps.js` |

After a change, add `c:{r:2,x:'what changed'}` to the entry of each step whose screen changed. Only those steps ask for another look. The answers to all other steps stay.

## Result

No answers yet.

## What was checked

Every step and its main task were run in desktop Chromium at 390 by 844, 320 by 600, 820 by 600, 1366 by 560, 1366 by 640 and 1536 by 730 pixels, without errors or cut-off text. On a laptop size the whole phone stays in view beside the question. Saving, coming back, carrying over marks from the MVP design and asking for another look at a changed step were tried with a stand-in for the shared page. The Word file was opened in LibreOffice, not in Word. Nothing was tried on a phone, on a printer, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
