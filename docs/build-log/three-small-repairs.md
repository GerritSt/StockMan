---
title: Three small repairs
summary: A second tap can't choose another mother, a sold animal has no jobs to do on the other phone, and a line below a grey button can be read.
updated: 2026-12-25
---

# Three small repairs

The computer test of the version with all seventeen jobs found no failed check, but these three small faults. Two are in [its report](https://github.com/GerritSt/StockMan/blob/development/docs/releases/v1.0.0-mvp.3.md), and the first came up when StockMan Try was walked through on a simulated phone.

**These repairs are on their own branch, `fix/popup-stays-put`.** They are not in the tested copy, and go into Ignus's version only on Gerrit's yes.

## What was repaired

- **Another mother than you wanted.** Under Birth you search for the mother. When the keyboard came up, the whole box jumped up, and the first cow of the list then lay where the search field had been. A quick second tap chose that cow. The button to save did show her tag. The box now stays in its place, here and everywhere else where a box with a field lies over the page.
- **Work on an animal that is gone.** Someone starts a session without signal, and on another phone a cow of that group is sold. The session kept saying that she had jobs to do. Now they are skipped by themselves, with the reason Sold. The same goes for Died and Missing. A weight that was saved before stays, and with Undo the jobs come back.
- **White words on a grey button.** With several jobs, the small line below "Choose what to check again" was hard to read. It is dark now while the button is grey.

## How it was tested

- All 887 tests pass. Each repair has its own test, and without the repair that test fails.
- The sale, the death and the missing cow are tested on two phones, with either phone finding signal first.
- It was not tried on a real phone.

## Where to look

- `stockman/lib/screens/look/popup.dart`: the place of the box.
- `stockman/lib/farm/sessions.dart`: `_whyGone` finds out why an animal is not there any more.
- `stockman/lib/screens/work/save_entered.dart`: the words on the button.

## Still open

Someone who lets the phone read the screen aloud hears the whole box for the mother as one field. That is for after 4 January.
