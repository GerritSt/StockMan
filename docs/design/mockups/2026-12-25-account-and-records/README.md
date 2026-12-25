---
title: "Design round 24: your account, and taking your records out"
summary: Three working versions of the account page, and three of taking all records out in one Excel file.
status: draft
share: false
updated: 2026-12-25
---

# Design round 24: your account, and taking your records out

**Waits for Gerrit's review.** This is round C of the [simple features](../../../plans/stages/2-field-mvp/simple-features.md#the-account-page). Open [index.html](index.html) in a browser and switch between **Your account** and **Records out** at the top. Design only. It does not approve building.

All six start from the profile page as it is in the app, because Gerrit wants [one familiar feel](../../rules.md) throughout.

## Your account

Four things to do in each version: change the name, change the password, see what deleting the account does and keep it, and sign out and in again.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 Own page** | A page behind your name. What you change opens in a sheet | Room for more later, and it works like every other page | One page more to open |
| **2 Folds open** | It folds open below your name on the profile, and each line opens where it stands | The same as the card of an animal. No new page | The rest of the profile moves down |
| **3 One sheet** | A sheet with four large buttons | Everything at one glance | Long on a small phone |

![Own page](account-1-own-page.png)

![Folds open](account-2-folds-open.png)

![One sheet](account-3-one-sheet.png)

## Taking your records out

Three things to do in each version: see what the file says of 0017, save it, and send it to someone.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 Look first** | A page with the four sheets of the file and how much is in each. **See** opens the first lines | You know that nothing is missing before you save | One page more |
| **2 The file** | The file itself, as Excel will show it, with its sheets at the bottom | Someone who knows Excel sees at once what comes | The table is wider than the phone |
| **3 One tap** | A sheet over the profile with Save and Send | The quickest | You see how much is in it only when you ask |

![Look first](records-1-look-first.png)

![The file](records-2-the-file.png)

![One tap](records-3-one-tap.png)

## The same in every version

- Small actions are underlined words, and what saves is a full button.
- Changing the password asks the old one first and needs signal. The farm stays open throughout.
- Someone who came with Google sees that, and has no password line.
- **Delete my account** and the privacy policy have their place, but stay out of the app [until they really work](../../../../tasks/2026-12-24-account-for-the-stores.md).
- The file has four sheets: cattle, weights, medicine with slaughter dates, and everything else. 0017 stays 0017, and cattle that were sold or died are in it.

## Asked

- For each part: which to work with, which looks best, and which suits farmers?
- Who may take the records out? Suggested: a farmer and a foreman.

## Checked

A computer did everything in all six versions at 390, 360 and 320 pixels wide. Nothing falls off the page. No password is typed on this page: a tap fills in an example.
