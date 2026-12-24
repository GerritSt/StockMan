---
title: Farm record
summary: Cattle, groups, camps, bottles, people and sessions are kept in one list on the phone, with a sample farm of 100 cattle.
updated: 2026-12-24
---

# Farm record

## What it does

The app now knows everything Ignus's version needs about a farm. Most of it has no page yet, because the pages are the next eight tasks. They only have to ask.

| Subject | What can be done |
| --- | --- |
| Cattle | Add many in one go and undo it, sort into groups, add a breed or a tag colour, give a new tag |
| Groups and camps | Make, rename, move and remove. A few cattle can stay behind in another group when the rest move. |
| Sessions | Start, add an animal, record, skip, correct, take back, change the bottle, finish and discard |
| Medicine | A label is typed once. The app offers the last bottle again. |
| People | Join, change a profile, take someone off the farm, change your own name and photo |

The sample farm has 100 invented cattle in all: 95 in 6 groups and 5 that still have to be sorted. It has half a year of history: two weighings, one vaccination and a few moves. 0017 and 17 stand in the same group on purpose.

## Where to look

All in `stockman/lib/farm/`, one file for each subject. The top of each file is what the farm knows, the bottom is what a person can do.

- `groups.dart` is the easiest one to start with.
- `sessions.dart` is the most important one.
- `breed.dart` works out the eight parts, and a calf from two mixed parents.
- `sample_farm.dart` lists the invented cattle. Change a weight or a tag there and the next new sample farm has it.

## How it was tested

154 tests on the computer, all passed. Among them:

- Each of the 32 actions: done, opened again from what was saved, and on a phone that can't write. It is saved once, or nothing changes.
- Each action as farmer, foreman and worker, against the agreed table.
- Group 2 moves from Hill to Valley. A weight from before the move still says Hill.
- A weight corrected twice shows both older values. A dose taken back no longer keeps the animal from slaughter.
- 100 random stories with two phones that lose signal and replies. Both phones end the same and nothing is lost or doubled.
- A first example farm, saved as this version writes it. Every later version of the app has to be able to open it.

Seven faults were put in on purpose. The tests found all seven.

Not tried on a phone yet.

## What I decided

- **A move and those that stay behind are one record.** So an animal is never in between two groups.
- **A result belongs to the camp that the phone knew at that moment,** also when the news of a move reaches the service first.
- **A skipped job can still be done.** The result then counts, and the skip stays in the history.
- **A discarded session counts for nothing:** no weight, and no days without slaughter. Its records stay in the history with the reason. The screen has to ask clearly before it does this.
- **After a session is finished, anyone who records work may still correct it,** with a reason. While it is open, only the person who records in it may.
- **A worker may save a new bottle and a tag colour,** because both turn up at the crush.
- **Two groups, two camps or two products can't have the same name.**
- **The sample farm is saved in one go,** so a phone that stops halfway never has half a farm.
- **"Not sure" about a breed can be filled in later,** just like a breed that nobody entered. A real breed can't be changed.

## Still open

- Correcting a breed that was saved wrong.
- The days without slaughter count from the day after the dose. Check this once against a real label.
