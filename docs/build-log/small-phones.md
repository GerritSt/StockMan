---
title: The whole app on a very small phone
summary: Every step on a narrow phone with large letters, from the first tag to the Excel file. Seven faults were repaired.
updated: 2026-12-24
---

# The whole app on a very small phone

I went through the app as a farmer with a phone 320 pixels wide, the narrowest that still gets apps, and letters 1.3 times as large. That was a new farm, the first cattle and group, a session with a dose by weight, a skip, a correction, finishing and the files, and then the profile, a new name and moving a group on the sample farm. I looked at a picture of about 80 steps. Everything could be done, but some of it was hard to read or to find.

## What was repaired

- **Words cut in two.** A saved weight read "348." with "5 kg" below it. "Skipped", "Given" and two choices of the feedback sheet broke in the middle too. They are whole now. "Change" moves below the result when there is no room beside it.
- **Buttons under the keyboard.** When you typed a dose, a note for a skip or feedback, the keyboard covered the button to go on. The page now moves up far enough.
- **A button below the edge.** You chose a reason to finish, and nothing seemed to happen, because "Skip 7 and finish" was lower down. The sheet now goes to it by itself.
- **No sign that there is more.** A sheet could end exactly above its button. A thin bar at the side now shows that it goes on.
- **A hidden warning.** While typing a tag, "Already in the herd" could be behind the keys. It now comes into sight. The big tag also keeps its size, so the page no longer jumps at the first key.
- **Shortened words.** "No group yet" and "Each animal" ended in dots.
- **Buttons with two lines** had their words at the left. They are in the middle now, on every page.

In each pair the left picture is from before and the right one from after.

![A saved weight, a skip and a dose](pictures/small-phones-animal.png)

![Finishing, feedback and a button with two lines](pictures/small-phones-pages.png)

## Where to look

- `stockman/lib/screens/look/popup.dart`: the bar at the side, and the room for a button above the keyboard.
- `stockman/lib/screens/look/look.dart`: words in the middle of a button.
- `stockman/lib/screens/work/job_line.dart`: the result of a job, with "Change" beside or below it.
- `stockman/lib/screens/work/ask_why.dart`: going to the button after a reason.

## How it was tested

- `stockman/test/screens/small_phone_test.dart` has eight tests on this small phone. They measure whether a word is cut and whether a button is really in sight, also with the keyboard up.
- Each repair was taken out again for a moment. The test for it then failed.
- It was not tried on a real phone. The keyboard in the tests is a stand-in of 250 pixels, and a real one can be higher.

## Left as it is, for Gerrit

These would change how a page looks, so I did not touch them. None of them stops the work, and they only show with very large letters.

- The top of an animal's popup takes much room when it has a warning about a tag that looks the same. While weighing, the vaccine line is then half behind the keys. It can be scrolled.
- On the sheet for a dose, the button is lower down until you scroll or type. Showing fewer lines about the bottle would bring it up.
- The coloured dots for a tag are 36 pixels wide. For thick fingers 44 is better, but then five don't fit in one row.
- A long email address in the profile breaks in the middle.
