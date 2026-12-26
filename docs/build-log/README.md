---
title: Build log
summary: What was built for Ignus's version, piece by piece, in plain words.
status: living
share: true
updated: 2026-12-25
---

# Build log

For Gerrit. Each piece that is finished gets one page here: what it does, how it was tested, what the agent decided, and what is still open. The newest news is also on the [board](../plans/stages/2-field-mvp/mvp-build-together.md#how-far-it-is). To find your way in the code, read [how the code is laid out](../../stockman/README.md).

**The code itself waits for Gerrit's yes.** It gathers on [feature/ignus-version](https://github.com/GerritSt/StockMan/compare/development...feature/ignus-version) and has not been brought into development.

## A page has these parts

Agents copy this. About one screen long, no code words without an explanation.

```
---
title: Farm record
summary: One sentence for the table below.
updated: 2026-12-30
---

# Farm record

## What it does
What a farmer can do now that was not possible before.

## Where to look
Two to five files, each with a few words.

## How it was tested
What was tried, and the result. What only a phone can show.

## What I decided
Each choice with its reason.

## Still open
What is missing, or "Nothing".
```

Pictures of screens go in `docs/build-log/pictures/`, and their name starts with the task, such as `farm-record-herd.png`. `savePicture` in `stockman/test/pictures.dart` makes them.

## Finished

| Task | What you get | Finished |
| --- | --- | --- |
| [Settings in the place of the profile](settings-page.md) | The gear opens one screen with you, the farm, and large blocks for the language, your records, another farm and talking to us. | 2026-12-26 |
| [Your account](account-page.md) | Your name, email and password fold open in the settings, and there you sign out. | 2026-12-25 |
| [Add cattle by tag, and sort them](add-by-tag.md) | Type tag after tag and each one is an animal at once, with the breed in eight parts. Cattle without a group can be typed or ticked into one. | 2026-12-24 |
| [One familiar feel](one-familiar-feel.md) | The older screens now look and work like the newer ones, moving a group can be undone, and the last day without slaughter can't be misread. | 2026-12-25 |
| [One farm day with all seventeen jobs](all-jobs-day.md) | Every common job works on one day, after the app is closed, and between two phones without signal. | 2026-12-25 |
| [Other jobs on the card of an animal](animal-jobs.md) | Open an animal anywhere and record a treatment, a new tag, missing, a death or a reminder. Each can be undone. | 2026-12-25 |
| [The app for Ignus](app-for-ignus.md) | All pieces are together. A test does a whole small day in the app, on one phone and on two, and opens every page. | 2026-12-24 |
| [A birth, buying cattle and selling cattle](cattle-in-out-pages.md) | Three pages with which cattle join and leave the herd. Each can be undone, and an abattoir asks about the slaughter date. | 2026-12-25 |
| [Clear out the old app](clear-old-app.md) | The old app is gone from the project. Its safe way of saving and its Excel writer stay. | 2026-12-24 |
| [Skip, correct and finish a session](correct-and-finish.md) | Skip a job, change a weight, take back a dose, finish with one reason for what is left, or throw a session away. | 2026-12-24 |
| [Brand, castrate and dehorn](crush-jobs.md) | Three more jobs in a session, each with one button that names the job and the tag. | 2026-12-25 |
| [Dip, count and what needs attention](dip-count-attention.md) | You can dip and count whole groups, start other jobs from the Work page, and see in one list what is waiting. | 2026-12-25 |
| [Checks and report](farm-answers.md) | The app notices an odd weight or dose, sees when two phones disagree, and sums up a session once for Excel, Word and print. | 2026-12-24 |
| [Farm record](farm-record.md) | Cattle, groups, camps, bottles, people and sessions are kept in one list on the phone, with a sample farm of 100 cattle. | 2026-12-24 |
| [Farm service](farm-service.md) | The online part of a shared farm. It passes records between phones, only for the people on that farm. | 2026-12-24 |
| [Three small jobs on the sample farm](first-jobs.md) | The sample farm shows three things to try under Needs attention, and each one goes when it is done. | 2026-12-24 |
| [First working slice](first-slice.md) | Weigh 0017, close the app, find the weight again and make the Excel file. Every part of the new app exists once. | 2026-12-24 |
| [Fix an animal, and what was recorded of it](fix-an-animal.md) | Put the details of an animal right, take back an earlier entry, or move a treatment to the right animal. | 2026-12-25 |
| [Sign in with Google](google-sign-in.md) | One tap on Continue with Google makes an account or signs in. Email and password stay. | 2026-12-25 |
| [Weigh and vaccinate in one session](group-session.md) | Pick the groups, the jobs and the bottle on one page, and record a weight and a dose for each animal. | 2026-12-24 |
| [Rename a group and move it to another camp](groups-and-camps.md) | A group has its own page. You can make a group, rename it, put cattle in it and move the whole group to another camp. | 2026-12-24 |
| [Find any animal and see its history](herd-and-animal.md) | The herd is one list you can sort, search and filter. A tap on an animal opens its card with everything that happened to it. | 2026-12-24 |
| [Load a cattle list from Excel](load-excel-list.md) | Load a whole herd from an Excel or CSV file, check it first, answer what is not clear, and take it back when it was wrong. | 2026-12-25 |
| [Look and three pages](look-and-pages.md) | The app now looks like the design you approved, with a Farm, a Work and a Herd page. Every later screen is made from the same parts. | 2026-12-24 |
| [Old weights with the cattle list](old-weights.md) | Weights from the farmer's list come in on the day they were weighed, with the questions on the farmer's own sheet. | 2026-12-25 |
| [The farm remembers the other common jobs](other-jobs-record.md) | The other fifteen jobs can be saved, undone and told back. The pages for them come next. | 2026-12-24 |
| [Medicine and feedback in the profile](profile-extras.md) | The profile shows the medicine you used before and lets you send feedback from your phone. | 2026-12-24 |
| [Photos of cattle, the farm and people](photos.md) | Photos on the card of an animal, your own photo of the farm on the first page, and one of each person. | 2026-12-26 |
| [Profiles and joining](profiles-and-joining.md) | The farmer invites someone with a code, and farmer, foreman and worker each see the pages for their work. | 2026-12-24 |
| [Take all your records out](records-out.md) | Everything on the farm in one Excel file. You decide which columns and sheets are in it. | 2026-12-25 |
| [Send the code, and ask what you think](send-code.md) | An invite code goes straight to WhatsApp or email, and the sample farm asks for feedback once the three small jobs are done. | 2026-12-24 |
| [Excel, Word and print](session-files.md) | One session comes out as an Excel file, a Word file or a printed A4 page, and all three say the same. | 2026-12-24 |
| [Seven jobs in one session](session-jobs.md) | Ear tags, condition, pregnancy, inspect and deworm stand beside weigh and vaccinate, with one Save. | 2026-12-25 |
| [Share between phones](share-between-phones.md) | Two phones on one farm send each other what was recorded, also after hours without signal. | 2026-12-24 |
| [Account and start](sign-in-and-people.md) | Someone makes an account once, picks the sample farm or their own, and after that the app opens without signal. | 2026-12-24 |
| [Eight small fixes](small-fixes.md) | Old tags are found, camps can be changed, the dose stands in the files, and the app watches over checks, first calves and early sales. | 2026-12-25 |
| [The whole app on a very small phone](small-phones.md) | Every step on a narrow phone with large letters, from the first tag to the Excel file. Seven faults were repaired. | 2026-12-24 |
| [Take over a session](take-over.md) | See how far someone else is with a session, and take it over. Never two people recording in one session. | 2026-12-24 |
| [Three small repairs](three-small-repairs.md) | A second tap can't choose another mother, a sold animal has no jobs to do on the other phone, and a line below a grey button can be read. | 2026-12-25 |
| [The test by computer](test-mvp-1.md) | Someone who built none of the app tried it on a fixed copy and found no failure. The phones come on 2 January. | 2026-12-25 |
| [When two phones disagree](two-phones-one-herd.md) | See what others did while you had no signal. When you both changed the same thing, the app asks one plain question. | 2026-12-24 |
| [Wean calves](wean-calves.md) | One list with the calves that go and the calves that stay, their weights, and the group they go to. | 2026-12-25 |
| [The Work page](work-page.md) | Work shows everything that was done, with who and when, and a worker has a Work page of their own. | 2026-12-24 |
| [Write down a visit of the vet](vet-visit.md) | Which vet came, what was done, the medicine with its days no slaughter, and the report as a photo now or later. | 2026-12-25 |
