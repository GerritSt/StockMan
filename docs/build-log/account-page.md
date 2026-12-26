---
title: Your account
summary: Your name, your email, how you sign in and your password fold open on the profile, and there you sign out.
updated: 2026-12-25
---

# Your account

**Since 26 December 2026 the profile is called [Settings](settings-page.md),** with a gear at the top right.

Folds open, which you picked on 25 December in [round 24](../design/mockups/2026-12-25-account-and-records/README.md#result).

## What it does

- **A tap on your name** on the profile folds your account open below it. **Close** folds it away.
- **Change** beside your name opens it where it stands. The button says it back: **Call me Anna Botha**.
- **Change** beside your password asks the old one first, then a new one of at least 8 characters. The button says what is still missing.
- **You stay signed in** on this phone and the farm stays open, whatever happens. On another phone you sign in again with the new password.
- **Someone who came with Google** sees that, and has no password line.
- **Sign out** stands here now, with the version of the app and the credit for the farm photo.

![Folded open](pictures/account-page-open.png) ![Another password](pictures/account-page-password.png) ![Large letters on a small phone](pictures/account-page-small.png)

## Where to look

- `screens/people/my_account.dart`: what folds open. `edit_account.dart` holds the two forms.
- `account/supabase_account.dart`: asks the online service whether the old password is right, and only then saves the new one.
- `screens/look/fix_line.dart`: the line that opens. The card of an animal uses the same one.

## How it was tested

The computer ran every test of the app and all passed, with 13 new ones. A stand-in for the online service gave a wrong old password, no signal, a password it doesn't take, and an answer that got lost on the way. Someone who signed in with an older version stays signed in. Tried on small phones with large letters.

**Not tried with the real service or on a real phone.** The live service was not changed.

## What I decided

- **When the answer gets lost,** nobody knows which password is right now. The app says so, and trying again finds out. If the new one was saved after all, it says that your password is changed.
- **Another phone has to sign in again** after a new password. That is what our service does as far as I know, so check it on the walk of 2 January.

## Still open

- **Delete my account, the privacy policy and a forgotten password** wait for [the account for the stores](../../tasks/2026-12-24-account-for-the-stores.md).
