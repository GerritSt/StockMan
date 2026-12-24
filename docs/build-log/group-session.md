---
title: Weigh and vaccinate in one session
summary: Pick the groups, the jobs and the bottle on one page, and record a weight and a dose for each animal.
updated: 2026-12-24
---

# Weigh and vaccinate in one session

## What it does

**Starting.** One page asks which cattle, which jobs and which bottle. The button at the bottom always says what is still missing, and at the end "Start with 5 cattle". A vaccine that was used before is in a list. The app reads the bottle back in large letters, and you tick that it matches the real one.

![Choosing the group, comparing the bottle, ready to start](pictures/group-session-start.png)

**Recording.** The session is a table with a row for each animal and a column for each job. Tap an animal, type the weight and save. The button names the weight and the tag, such as "Save 448 kg for 0011". A dose has its own step, with the tag, the vaccine and the batch in view. When both jobs are done the popup closes by itself.

![The table, the popup, the dose and the table afterwards](pictures/group-session-record.png)

**Looking twice.** These checks are in it:

- A weight far from expected must be typed again. The same number twice is saved.
- A dose that goes by weight is offered as a button, with the weight and its date. The app never fills it in by itself.
- An expired bottle, an animal too young for the label, the same vaccine within 14 days, and a tag that looks like another one, such as 17 and 0017, each give one short line.

An animal from another group can join the session through the search. It stays in its own group.

![An unusual weight, a dose by weight, and adding 204](pictures/group-session-checks.png)

In each pair here, the design is on the left and the app on the right.

![The bottle beside the design](pictures/group-session-beside-start.png)

![The session beside the design](pictures/group-session-beside-record.png)

## Where to look

All in `stockman/lib/screens/work/`:

- `new_session.dart` is the page to start, and `pick_bottle.dart` the popup for the bottle.
- `session_page.dart` is the page of a session, and `session_table.dart` its table.
- `record_popup.dart` is the popup for one animal, and `dose_sheet.dart` the step that confirms a dose.

The names of the jobs are in `stockman/lib/screens/words/job_words.dart`.

## How it was tested

All 276 tests of the app pass on the computer. 49 of them are for these pages.

- Twelve very quick taps on Save give one weight and no dose. This was tried at 320, 360, 390 and 412 wide, each also with letters 1.3 times as large.
- Two quick taps on "Give to 0011" give nothing.
- After closing and opening the app, the session goes on where it was.
- When the phone can't save, the typed weight stays and you can try again.
- A farmer and a worker can both do all of it. Someone who doesn't record in the session can only look.

Seven faults were put in on purpose. The tests caught five. The other two each took away one guard against saving twice, and a second guard still stopped it, so nothing went wrong.

This is the smallest phone with the large letters:

![A small phone with large letters](pictures/group-session-small.png)

Not tried on a phone yet. A phone must still show how it feels at the crush, with a thumb and in the sun.

## What I decided

- **After each save nothing reacts for less than half a second.** The same goes for the dose step right after it opens. So a second quick tap never lands on another button.
- **A typed weight never disappears by itself.** Closing the popup asks first whether to save it.
- **All jobs fit beside each other in the table.** The design lets you slide sideways when there are more. With the two jobs of now that is not needed, and up to four should fit.
- **The list goes by tag only.** Sorting by weight or by what is done is left out. **To do** hides what is done.
- **A new vaccine also asks the youngest age.** The task asked for it, the drawing didn't have it yet. Empty means any age.
- **A session with only cattle that have no group** is called "Cattle without a group".

## Still open

- Skipping, correcting, finishing and throwing away a session come with the next task. **Finish session** opens an empty page until then.
- A tag that is not in the herd can't be added from a session yet. That comes with the same task.
- "Add photo" and "Something else for 0011" in the design are not in the app.
- The other jobs of the design, such as deworm and pregnancy, are not shown.
