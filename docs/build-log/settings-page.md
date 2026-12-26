---
title: Settings in the place of the profile
summary: The gear opens one screen with you, the farm, and large blocks for the language, your records, another farm and talking to us.
updated: 2026-12-26
---

# Settings in the place of the profile

**In Ignus's version since 26 December 2026.** Gerrit asked that morning to "change the your profile page to the settings page. And it should be seen in such a way that a farmer would understand it". He picked the large blocks in [round 32](../design/mockups/2026-12-26-settings/README.md#result), and said "Build it" to their finer look in [round 33](../design/mockups/2026-12-26-settings-blocks/README.md).

![The gear on the first page, Settings in English and in Afrikaans](pictures/settings-page.png)

## What it does

- **A gear** stands at the top right of the Farm and Work pages, where the round letter or photo stood. The photo of a person now shows in the settings and in the list of people.
- **Your details** fold open below your name: photo, name, email, how you sign in, password and **Sign out**. This is [your account](account-page.md) without the version and the credit of the photo.
- **The photo of the farm** opens a page with its name, its photo, the people and the medicine. A worker sees only the people and the medicine there, so no line that they can't change.
- **Language** says which one is on.
- **My records** says whether they are only on this phone or also online. A tap explains it, and there a farmer finds **Get my records in Excel**. When nothing is sent any more, the block says so in brown.
- **Another farm** has the way to the sample farm or back, and **Join a farm**.
- **Talk to us** is what was called Send feedback.
- **StockMan 1.0.0** at the bottom has the version, and who made the app's own photo.

![Your details open, the page of the farm, my records and another farm](pictures/settings-page-open.png)

## Words that changed

| Before | Now | In Afrikaans |
| --- | --- | --- |
| Profile | Settings | Instellings |
| Your account | Your details | Jou besonderhede |
| Send feedback | Talk to us | Praat met ons |
| Take my records out | Get my records in Excel | Kry my rekords in Excel |
| People, Medicine | People on the farm, Medicine we use | Mense op die plaas, Medisyne wat ons gebruik |
| Join a farm | The same | **Sluit aan by ’n plaas**, Gerrit's words, also in the message with the code and where the code is typed |

## Where to look

- `screens/settings/settings_page.dart` is the page and the gear. `settings_block.dart` is one block, `farm_settings.dart` the page of the farm, and `another_farm.dart` the sheet with the ways to another farm.
- `screens/people/my_account.dart` still holds what folds open.
- `closeThen` in `screens/look/popup.dart` closes a sheet and goes on. A second quick tap then never closes the page below it.

## How it was tested

| Tried | Result |
| --- | --- |
| All tests of the app, 26 December 2026 | 1242 passed, none failed |
| Every page and sheet as farmer, foreman and worker, in English and Afrikaans, on a phone of 360 by 780 and one of 320 by 600, with normal letters and letters 1.3 times as large | Everything fits, and no word is left in English |
| Two quick taps on a line in a sheet | Only the sheet closes. The page behind it stays |
| A worker on the page of the farm | Sees the people and the medicine, and nothing to change |

**Not tried on a real phone.** The live online service was not changed. The steps of [the test on 2 January](../plans/stages/2-field-mvp/test-on-2-january.md) have the new words. `mvp.11` and older copies still have the profile.

## What I decided

- **The photo of the farm stays in the settings too,** though it is changed on the first page. The first page has no words on it, so this is the only place that says it in words.
- **The blocks stand two beside each other,** also on a very small phone with large letters. The words then take more lines and nothing is cut off.

## Still open

- **Delete my account and the privacy policy** can stand in Your details and in About StockMan, with [the account for the stores](../../tasks/2026-12-24-account-for-the-stores.md).
