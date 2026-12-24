---
title: The app for Ignus
summary: All pieces are together. A test does a whole small day in the app, on one phone and on two, and opens every page.
updated: 2026-12-24
---

# The app for Ignus

## What it does

This was the last piece. It joined all the others and went through the app the way a farmer would.

- **The farm page is finished.** It has the farm, how many cattle there are of each kind, and each group with its camp. On a farm of one's own, **Set up the farm** stays until every animal has a group. Someone who doesn't use groups taps **Hide this list**.
- **The file for the phone** can be made on the laptop or on GitHub. See [Put StockMan on an Android phone](../development/phone.md) and [App files for testers](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/tester-files.md).

![Every page of the app](pictures/app-for-ignus-pages.png)

The farm page and the Work page, beside the design. The other pages are compared in the log of their own piece.

![The app beside the design](pictures/app-for-ignus-beside-design.png)

## Where to look

- `stockman/test/farm_day_test.dart`: a small day on one phone.
- `stockman/test/two_phones_day_test.dart`: the same with a farmer and someone else, each with a phone.
- `stockman/test/screens/every_page_test.dart`: every page for a farmer, a foreman and a worker.
- `stockman/lib/screens/farm/set_up.dart`: the list Set up the farm.

These tests read almost like a story, so they are a good way to see what the app can do.

## How it was tested

- **One phone.** Make an account, open the sample farm, find 0017, rename a group and move it, add cattle, weigh and vaccinate. Halfway the app is closed and opened again without signal. Then correct a weight, finish, and make the Excel and Word files. Every record is still there once.
- **Two phones.** A farmer moves a group while a worker weighs it, both without signal. After that both phones know the same, and the weights keep the camp the cattle stood in. When two people put one group in two camps, both are asked, and one answer settles it on both phones.
- **Every page** was opened as farmer, foreman and worker, on a phone of 360 and one of 320 pixels wide, with normal and with larger letters. Everything fits.
- All 703 tests of the app passed on the computer. One more is skipped, because it needs a local copy of the online service.
- **Nothing was tried on a real phone.** The checks for that are on the list for 2 January.

## What I decided

- **The sample farm doesn't show Set up the farm,** although five of its cattle have no group. It has its own three small jobs, and two lists would be too much. Those five are on top of the herd page.
- **Hiding that list counts for everyone on the farm,** because it is about the farm and not about one person.
- **A message at the bottom goes away when you open another page.** It covered the main button there.
- **The small job keeps its group.** After Group 2 was renamed, the job asked for a group that was not there any more.
- **One place says what something was before a change.** Four pages each worked that out for themselves, and the Work page could name the camp that the other person had chosen.
- **The build number in the code stays as it is.** Each file for testers gets the date and time as its number.
- **There is no switch to hide sharing.** Sharing is ready in time, so nothing has to be hidden.

## Still open

- **A first weight above 1500 kg has to be typed twice.** An animal without an earlier weight could get 4120 kg without a warning, because the check compares with an earlier weight. The 1500 kg is a suggestion that was not checked on real herds, and Gerrit has not answered it yet. The [code design](../plans/stages/2-field-mvp/mvp-code-design.md) still says there is no check. The number stands in one place, `_heaviestFirst` in `stockman/lib/farm/checks.dart`.
- What only Gerrit can do is in [What Gerrit does before 4 January](../plans/stages/2-field-mvp/before-4-january.md).
