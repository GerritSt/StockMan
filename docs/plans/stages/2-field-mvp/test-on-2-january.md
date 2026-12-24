---
title: Stage 2 · The test on 2 January
summary: The fifteen checks of Ignus's version as one walk with two Android phones, and what the computer checks first.
status: living
share: true
updated: 2026-12-24
---

# The test on 2 January

Fifteen checks decide whether Ignus gets this version on 4 January. They are written down in the [release record](../../release.json) as F1 to F15. **Every one has to pass on the same file.**

- **An agent that built none of the app** first does everything a computer can do. It follows [how a release is tested](../../release-stages.md#3-test), makes the fixed copy and writes the report.
- **Gerrit** then does the walk below, with two Android phones. Allow about an hour and a half.

First do the [three steps before 2 January](before-4-january.md). Use invented cattle only.

**Stop and take a picture when a record is lost, doubled or on the wrong animal.** Don't remove the app, because the records go with it.

## One phone

Call this phone **A**. Write down its name and its Android version.

| | Do this | This must happen | Check |
| --- | --- | --- | --- |
| 1 | Install the file. If your older Demo is on it, remove that first. | **StockMan Demo** stands beside any other StockMan. | F1 |
| 2 | Create an account, then **Try a sample farm**. | 100 invented cattle and 6 groups. | F10 |
| 3 | Search for **17**, then for **0017**. | 17 is an Angus heifer and 0017 a Bonsmara cow. Each has its own card. | F2 |
| 4 | Open Group 1 on the Farm page and move it to another camp. Then give it another name. | It takes its 11 cattle along. The card of 0017 still says where it stood before. | F3 |
| 5 | On Herd, tap **Add cattle** and type ten tags of your own. Also try 17 again, and 017. | Ten new cattle. 17 is refused, and 017 warns that 17 and 0017 are there too. | F4 |
| 6 | Put those ten in Group 2. | The ones without a group go down by ten. | F4 |
| 7 | Start a session with the renamed group, **Weigh** and **Vaccinate**, with **Sample Vaccine**. | It says how many cattle before you start. | F5 |
| 8 | Weigh 0017 at **348.5**. Tap Save twice, as fast as you can. | The button said **Save 348.5 kg for 0017**. One weight is saved, and no dose. | F5 |
| 9 | Give 0017 its dose. | It is saved only after **Yes, vaccine given**. | F5 |
| 10 | Weigh 17 at **900**. | The app asks you to type it again. Go back, and save **312**. | F5 |
| 11 | Close the app from the recent apps. Switch on flight mode and open it again. | You are still signed in. The session goes on, with every weight and dose there once. | F6, F10 |
| 12 | Weigh another animal, still in flight mode. Change the weight of 17 to **315** and say why. Skip one animal. | The old weight and both reasons stay visible. | F7 |
| 13 | Tap **Finish session**. | It says how many are left and asks one reason for them. | F7 |
| 14 | Make the Excel and the Word file, and print. | All three open on the phone and say the same: 0017 weighs 348.5, and 17 weighs 315. | F2, F9 |
| 15 | Look at every page, outside in the sun, and type in every field. | You can read it, and the phone's keyboard covers no button. | F8 |

## An update

16. Start a session with Group 2 on phone A. Type **4120** for one of your own ten. The app must ask you to type it again, because no animal is that heavy (**F5**). Go back, save **412**, and leave the session open. Then install a newer file over the app, without removing it. **Re-run all jobs** on GitHub makes one from the same copy, with a higher number. The session must still be there. This is the rest of **F1**.

## Two phones

Phone **B** is the second one. Start with the file and an account with another name and email.

| | Do this | This must happen | Check |
| --- | --- | --- | --- |
| 17 | On A, open your profile, **People**, **Invite someone**, **Worker**. On B, tap **Join a farm** and type the code. | B shows the same herd. It has only Work and Herd at the bottom. | F13 |
| 18 | On A, make that person a foreman. | B gets the Farm page too. | F13 |
| 19 | Flight mode on both. Start a session with a different group on each phone and weigh a few. Then switch flight mode off on B, and later on A. | Both phones show both sessions, with the right names, and every weight once. | F11 |
| 20 | Do step 19 again, with A first. | The same. | F11 |
| 21 | Flight mode on both. Move Group 3 to two different camps. Put 0017 in two different groups. Add the same new tag on both. Then switch flight mode off. | Both phones ask about all three. The first answer counts, on both phones, and the history shows both records. | F14 |
| 22 | Start a session on A and weigh two animals. Open that session on B. | B can look and can't record. | F15 |
| 23 | On B, tap **Take over**, with the app open on A. | A stops recording in it. B goes on with both weights there. | F15 |
| 24 | On A, take the other person off the farm. | B loses the farm once it has signal. What that person recorded stays on A. | F12 |

**Two things that are meant to be so.** One person who signs in on two phones counts as one, so both phones can record in the same session. And a phone that is switched off can't give its session up, so the other one waits.

## What the computer covers

These can't be seen well by hand, so the agent has to show them in its report.

- **F12.** Someone who isn't on a farm, someone who was taken off, and someone without an account are each refused by the online service itself.
- **F11 and F15.** Records that arrive in every order, twice, or after a lost answer of the service.
- **F9.** Every number in Excel, Word and on paper beside the known answers.
- **The code.** Whether it was built the way the [code design](mvp-code-design.md) says, and whether it is easy to follow, because Gerrit asked for that.

## After the walk

Tell the agent the number of each step that went wrong, in your own words. **One failed check means a repair on 3 January and a new file,** and then the check is done again on that file.

A wish, or a word that could be better, is not a failure. It goes on the list for after 4 January.
