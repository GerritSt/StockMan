---
title: Other jobs on the card of an animal
summary: Open an animal anywhere and record a treatment, a new tag, missing, a death or a reminder. Each can be undone.
updated: 2026-12-25
---

# Other jobs on the card of an animal

## What it does

Tap an animal in the herd list or in a group, and its card opens. The buttons on it are:

- **Treat.** You choose the problem and the medicine, then fill in the dose. The app works out the dose from the label and the last weight, and offers it. It also sets until when the animal may not be slaughtered.
- **New tag.** The animal and its history stay. The app refuses a number that is in use, and warns when another animal looks nearly the same.
- **Change group.** This was there already.
- **Remind me.** Your own words, today or on a later day and time.
- **Birth and Sell.** These open [their own pages](cattle-in-out-pages.md).
- **Missing.** The day it was last seen and a police case number, if any. The animal stays in the herd.
- **Death.** The cause, the day and a note. The animal leaves the herd and its history stays.

**What waits stands at the top,** in brown, with a button. "Lame, check today" asks how the animal is now. A missing animal can be found again. A reminder can be done, or come back later.

**Three guards against a mistake.** The tag stays at the top, and the button names the animal: "Mark 0017 as missing". A medicine and a death show everything once more before they are saved. A dose far from the label must be typed twice.

**After saving,** Undo stands at the bottom of the page for ten seconds. Going back with something filled in asks first.

**An animal that was sold or died** keeps its card. A farmer or foreman can put it back in the herd.

In each pair, the design is on the left and the app on the right:

![The card, Treat, New tag and the last look at a death beside the design](pictures/animal-jobs-beside-design.png)

A reminder, a missing animal, a check, an animal that died, and the card during a session:

![Remind me, found or still missing, a check, the card of 18 that died, and Undo at the top of the card](pictures/animal-jobs-later.png)

A very small phone with large letters:

![The card, Treat, New tag, Remind me and a reminder on a small phone](pictures/animal-jobs-small.png)

## Where to look

- `stockman/lib/screens/herd/animal_card.dart` is the card itself.
- `stockman/lib/screens/herd/animal_jobs/` has one file for each job, such as `treat.dart` and `death.dart`.
- `job_form.dart` in that folder is the frame that every job shares: the tag, the title and the one button.
- `job_buttons.dart` there says which buttons someone sees.
- `stockman/lib/screens/look/last_look.dart` shows everything once more. Selling and buying cattle use the same one now.

## How it was tested

All 849 tests of the app pass, and one is skipped because it needs the real online service. Of these, 46 are for the card and its jobs:

- Every job is saved and undone. The treatment of 0017 does not touch 17.
- A full phone: nothing is saved, what was typed stays, and a second try works.
- Another phone sells the animal while its death is being filled in. The form closes and the card says it was sold.
- A worker sees no Death, Sell, Change group or Put back in the herd.
- A quick second tap does not say yes to a medicine.
- A phone 320 pixels wide with letters 1.3 times as large.

Twenty-nine faults were put in on purpose, one at a time. Two slipped past the tests: the day of a death, and an animal that is better but was still asked about. Both have a test now.

Not tried on a real phone.

## What I decided

- **In a session the card stays open after saving,** with Undo at its top. The bottom of the page is covered there.
- **Birth and Sell are left out in a session,** because their pages would hide the animal you are weighing. Pick them from the herd.
- **The dose is offered, never filled in.** Another medicine clears the dose that was typed.
- **Fewer days than the label** before slaughter gives a warning, and can still be saved.
- **One reminder for each animal.** A new one takes the place of the old one, and the form says so.
- **A worker may give a tag,** also a first tag, treat, set a reminder and mark an animal as missing.
- **"Calving" as a cause of death** only shows for a cow or heifer.

## Still open

- Try it on a real phone, outside.
- Photos, the place of an injection and the picture of the label were left out on purpose.
- An animal has only one reminder. Good to ask Ignus if that is enough.
