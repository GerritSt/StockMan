---
title: First working slice
summary: Weigh 0017, close the app, find the weight again and make the Excel file. Every part of the new app exists once.
updated: 2026-12-24
---

# First working slice

## What it does

The app opens with a small sample farm. You start a session with a group, tap 0017, type 348,5 and tap **Save 348.5 kg for 0017**. After closing and opening the app the weight is still there, once. The session can be saved as an Excel file.

It looks plain on purpose. The real look is the next task. Most other screens open, but say "Not built yet".

![Typing the weight](pictures/first-slice-weigh.png) ![After reopening](pictures/first-slice-session.png)

## Where to look

Read [how the code is laid out](../../stockman/README.md) first. Then these five, in this order:

- `farm/record.dart` is one line in the diary. This is the one part that can never be changed back later.
- `farm/farm.dart` works out the farm from those lines.
- `farm/farm_book.dart` is the only part that writes.
- `farm/jobs/weigh.dart` is a whole job in 40 lines.
- `screens/work/record_popup.dart` is the popup where the weight is typed.

## How it was tested

28 tests on the computer, all passed. Among them:

- The whole path above, on real files, with a restart in the middle and two quick taps on Save. One weight is saved.
- When the phone can't write, nothing changes and the same weight can be saved again.
- A tag that is already in the herd is refused, also when two are added at the same moment. 0017 and 17 stay apart.
- A record from a newer version of the app is kept and still counts.
- A correction stands in the place of the old record, and both stay in the history.
- A worker can start a session but not add a group.
- 1,000 records open within a second.
- A test reads which part of the code uses which, and fails when a part uses one it may not.

Three faults were put in on purpose to see if the tests notice. They did, each time.

Not tried on a phone yet.

## What I decided

- **Each farm on each phone gets its own person and phone number in the records.** Two people who share one phone would otherwise count as one. The agent of the farm service found this.
- **A rule is checked at the moment of saving, not when the button is shown.** So two quick actions can't slip past it.
- **A failed save is looked up again.** The app reads the file to be sure whether the line is there, before it says "Not saved".
- **The app takes the address of the online service while it is built,** not from a file inside the app.
- **Words for the farmer stand in one folder,** so another language later touches only that.

## Still open

- Sample farm, look, checks, sign-in and sharing are plain or empty until their own tasks.
- The Excel file has only the basic columns. Its task comes later.
