---
title: Eight small fixes
summary: Old tags are found, camps can be changed, the dose stands in Excel, Word and print, and the app watches over checks, first calves and early sales.
updated: 2026-12-25
---

# Eight small fixes

You asked on 25 December for the simple things that were still missing. These eight needed no design, and you agreed to build them.

## What it does

| Where | What is new |
| --- | --- |
| Search | An old tag finds the animal. Typing 17 shows the animal that carries 17 now, and below it 206 with **Was 17**. In a session too |
| Herd, three dots | **Change a camp** gives it another name, or removes it when no group stands there. The history keeps the camp |
| Herd | What was just saved, with **Undo**, stands above **Add cattle** instead of over it. After adding cattle the list goes to the top, where **Put in a group** is |
| Signing in | A wrong password also reminds of Google, but only where the Google button works |
| Excel, Word and print | The dose that was given, such as 6.5 ml. **Given** stays where no dose was typed |
| Inspect | **Check again** puts the animal under Needs attention the next day. OK never takes away a check that a treatment asked for |
| Birth | A heifer becomes a cow with her first calf, also when it was born dead. Undo makes her a heifer again |
| Sold too early | When a treatment comes in from another phone after the sale, everyone is told: "0017 was sold to Karoo Auctions, but may not be slaughtered until 18 Jan." It stays until OK, and on the card for good |

![Finding an old tag](pictures/small-gaps-old-tag.png) ![Changing a camp](pictures/small-gaps-one-camp.png) ![Undo above Add cattle](pictures/small-gaps-undo-360-1.0.png) ![Sold too early](pictures/watch-over-sold-too-early.png)

## Where to look

- `farm/cattle.dart`, `find` and `foundBy`: old tags come last, so a number that someone else has now never opens the wrong animal.
- `screens/farm/change_camp.dart`: the new sheet.
- `farm/jobs/inspect.dart` and `farm/in_and_out.dart`: the check, the first calf, and `soldTooEarly`.
- `farm/session_report.dart` and `output/`: the dose in the files.

## How it was tested

The computer ran every test of the app and all passed, with about 20 new ones. They cover 0014 that became 205, a tag that another animal has now, two phones that treat and sell without signal in both orders, and small phones with large letters. Another program opened the Excel, Word and print files and read the same doses. Not tried on a real phone yet.

## What I decided

- **In Excel the dose stands under Result, with ml under Unit,** as a weight does with kg. The plan said a column of its own, but this can be added up just as well and changes no list you already have.
- **The warning of an early sale hangs on the dose.** So a second dose that comes in later warns again.
- **A session that was thrown away asks nothing.** Its checks don't count either.

## Still open

Ask Ignus whether his family also calls a heifer a cow after her first calf.
