---
title: Skip, correct and finish a session
summary: Skip a job, change a weight, take back a dose, finish with one reason for what is left, or throw a session away.
updated: 2026-12-24
---

# Skip, correct and finish a session

## What it does

**Skipping.** Under each job that is still to do stands a small "Skip". The app asks why, with two answers to tap and a line to type your own.

**Correcting a weight.** Beside a saved weight stands "Change". You type the new weight, see "448 kg to 438 kg", and pick a reason. The old weight and the reason stay below the new one. After two corrections, both older weights are there. A weight for the wrong animal can be removed.

**A dose ticked by mistake.** "Change" beside the dose asks why it was not given. After that it no longer counts, the days without slaughter are gone, and it can still be given.

![Skip, change, two corrections, a dose taken back, and the bar with Change](pictures/correct-and-finish-change.png)

**Finishing.** "Check and finish" counts what is done, skipped and not done for each job. It shows the tags of cattle with something left, and what was changed. A tap on a tag opens that animal. What is left needs one reason before the session can finish. Then comes the page with the results and Print, Word and Excel.

**Also in the session.** The three dots give the files without finishing, and "Discard session" for a session that was a mistake. A tag that nobody knows can be added from the search and recorded straight away.

![Finish with work left, finish with changes, the results, the three dots, discard, and an unknown tag](pictures/correct-and-finish-finish.png)

In each pair here, the design is on the left and the app on the right.

![Skip and change beside the design](pictures/correct-and-finish-beside-popup.png)

![Finish and discard beside the design](pictures/correct-and-finish-beside-finish.png)

## Where to look

All in `stockman/lib/screens/work/`:

- `record_popup.dart` is the popup of one animal. `job_state.dart` shows where one job stands, and `job_line.dart` is how such a line looks.
- `ask_why.dart` holds every question that needs a reason, with its words.
- `typed_twice.dart` is the rule that an unusual weight must be typed again.
- `finish_session.dart` is "Check and finish", and `finished_page.dart` the page after it. Both show `session_summary.dart`.
- `changed_results.dart` lists what was changed in a session, and why.
- `session_menu.dart` has the three dots and discard.

## How it was checked

- One test does a whole morning from the first tap to the Excel file, as farmer and as worker. It has a wrong weight corrected twice, a dose taken back and given later, a dose taken back for good, a new tag, a skipped animal and work left at the end. The app is closed in the middle. At the end each mistake must still be in the report and in the Excel file.
- Other tests cover each step apart, saving that fails, quick taps, and small phones with large letters.
- Five faults were put in on purpose, such as finishing without a reason. The tests found all five.
- It was not tried on a real phone.

![Finishing on small phones with large letters](pictures/correct-and-finish-small.png)

**A fault that was found and repaired.** When a dose was taken back and then given after all, the files showed only that it was given. Now they also show that it was taken back, and why.

## Choices

- **One popup for recording and correcting.** Changing a weight uses the same number pad, with "Was 448 kg" below it. The question why takes the place of the jobs, so nothing else can be tapped while it is open.
- **"Needs review" also skips the job.** When a result is taken back for that reason, somebody looks at it later, so it does not come back as work to do now. With every other reason it does.
- **An unusual weight is also typed twice when correcting.**
- **Discard asks for a reason and deletes nothing.** The design said that the results are deleted. The agreed rule is that everything that happened is kept, so the results stop counting and stay in the history.
- **"Done" instead of "Back to home".** The button goes back to the Work page, where the session was opened.
- **No changes after finishing,** as the design says. The farm record itself could do it, so this can be added later.

## Not done yet

- Changing the jobs of an open session. This was left out of this version on purpose.
- The photo with the name on it is now a shared part, `look/land_photo.dart`. The farm page still has its own copy.
