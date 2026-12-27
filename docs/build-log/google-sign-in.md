---
title: Sign in with Google
summary: One tap on Continue with Google makes an account or signs in. Email and password stay.
updated: 2026-12-27
---

# Sign in with Google

Gerrit asked for this on 25 December 2026, "so that we can really quickly, easily sign in".

## What it does

The first page has a new button, **Continue with Google**. It opens Google's page in the phone's browser. The farmer taps their account there and is back in StockMan, signed in. No name to type and no password to remember. The first time this makes a StockMan account with the name from Google.

- **Email and password work as before.** Someone who made an account with email and later taps Google with the same address comes to the same account and the same farm.
- **The button only shows when Google is switched on** in the online service. Without signal the app can't know that, so then it shows the button and a tap says "This needs signal."
- **After that the app opens without signal,** as it did.
- **Coming back without choosing** says "You did not choose a Google account." Nothing else changes.

![The first page, and the same page after coming back without choosing](pictures/google-sign-in-pages.png)

## Where to look

In `stockman/lib/`:

- `account/google_sign_in.dart` is the whole way to Google and back.
- `account/phone_browser.dart` opens the browser and hears when the person comes back.
- `account/supabase_account.dart` turns the answer into a signed-in person, in the same way as with a password.
- `screens/start/google_button.dart` is the button.

## How it was tested

- **All 912 tests on the computer pass.** 19 are new: each thing that can go wrong, two sizes of phone and large letters.
- **With Supabase's own sign-in program** on the computer: a new person, the same person again, the same address by email and by Google, and Cancel.
- **On a simulated Android 13 phone,** from the tap on the button, through the browser and back: choosing, cancelling, going back without choosing, no signal, and opening again without signal. It also works when Android closes StockMan while the browser is open, which happens on phones with little memory.

**Google's own page was played by a stand-in,** because the real one was not switched on yet. The first real sign-in was on 27 December 2026, on Gerrit's own phone, and it worked.

## What I decided

- **Google's page opens in the browser, not in a small window inside the app.** That window needs the sign of the signing key in Google's settings, and fails without a clear reason when it is not right. The browser works with any key, and later on an iPhone too. It costs one extra tap. The window can come later without changing the pages.
- **Google always asks which account,** because a phone can have more than one.
- **The button is on top** and white, because it is the quickest way in. Create an account is below it with a white edge.

## Still open

- **Done: the first real sign-in, on a phone.** Google and Supabase are [switched on](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#let-people-sign-in-with-google) since 25 December. In a browser on a computer the online service sends you on to Google's page to choose an account. On 27 December Gerrit chose his account on his phone and came back in StockMan signed in. So the secret from Google is right. Not tried yet: going back without choosing an account, and a second phone.
- **The app stays on Testing at Google.** Publishing asks for a web page and a privacy policy first. Google [lets everyone in](https://support.google.com/cloud/answer/15549945) on Testing too, because StockMan only asks for a name and an email address.
- **Google's page says "to continue to" and the address of the Supabase project,** not StockMan. That needs our own web address, so it is for later.
- **Before real farms use it, switch Confirm email on.** While it is off, someone can make an account with another person's email address. If that person later comes with Google, both are in the same account.
- StockMan Try has no online service, so it has no Google button.
