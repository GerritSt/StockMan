---
title: App files for testers
summary: When GitHub makes a file, how you get it to a tester, who else can see it, and what changes in 2027.
status: living
share: false
updated: 2026-12-27
---

# App files for testers

**For Gerrit.** GitHub makes the signed **StockMan Demo** file. You download it and send it to each tester. Do [the signing key](signing-key.md) first.

## When a file is made

| When | Why |
| --- | --- |
| After a push to `development` that changes the app | App code only comes there with your yes. So this is the file after each change you accept. |
| When a `test/` branch is made | It holds one fixed copy for a trial, such as the one for Ignus on 4 January |

**Not** for `feature/ignus-version`, because several agents push there before you have seen the work. Not for plans and designs either, and never for a pull request. GitHub first runs all the tests of the app. When one fails, no file is made and you get GitHub's usual email.

Each file gets a higher number by itself. It is the date and time in London: 261224160 is 24 December 2026, just after 16:00 there and 18:00 here. Feedback from the app carries the same number, so you know which file someone has.

## Get it to a tester

1. On GitHub, open **Actions**, then **Files for testers**, and the newest run.
2. Check that the sign of the key on that page is [yours](signing-key.md#2-look-at-its-sign). You only need this the first time.
3. Under **Artifacts**, download **StockMan-Demo**. It is a zip with one file in it, such as `StockMan-Demo-261224160.apk`.
4. **Try it on your own phone first,** as an update over the previous one.
5. Send the `.apk` file, not the zip, by WhatsApp, with the page for testers: [English](../testers/try-stockman.md) or [Afrikaans](../testers/toets-stockman.md).

**Nothing there although the app changed?** The page of the run says why. If the secrets were not set yet, set them and choose **Re-run all jobs** on that run.

GitHub keeps a file for 90 days. Keep the one that a tester has.

## An update is the whole file again

**The tester gets the whole `.apk` each time, about 62 MB,** and taps it. It goes over the older one, and the records stay. Android can't install only the part that changed from a file that you send.

**Gerrit decided on 27 December 2026:** "Let's just keep it through WhatsApp, and then when we actually connect it to Google Play, we can handle it through Google Play". Google Play normally sends only what changed.

Not chosen: Firebase App Distribution, because it sends the whole file too, and Shorebird, which sends small updates but is one more service to look after.

## Who can see it

**This project is public, so anyone with a GitHub account can download these files,** also people you never invited. Someone who isn't signed in to GitHub can't, so most testers need the file from you.

- In the file are the app, the address of the Supabase project and its publishable key. Those are made to be in an app. The signing key, its password and the farm records of testers are not in it.
- A stranger could install it and make an account. They can't see another farm, because the [farm service](../../supabase/README.md#for-the-app) checks every question. That was tested on a computer, not yet online. It is one more reason for invented cattle only.

If you want only your testers to have the file, it has to come from another place, such as Google's test channel below.

## From 2027

Google is going to check who made an app, also when it doesn't come from a store. It says this [spreads to all countries](https://developer.android.com/blog/posts/android-developer-verification-2027) during 2027, from January. It names no date for South Africa.

**Once it works here, a phone refuses a file from a maker that Google doesn't know, [and also its updates](https://developer.android.com/developer-verification/guides/faq).** The app and its records then stay as they are. There are three ways on:

- **Installing by cable** keeps working without any check.
- **A free Google account for small groups** covers 50 phones, without an identity document. Opening it is up to you. Google asks which key you use, so keep the key.
- The tester can [allow it on their own phone](https://support.google.com/android/answer/17588095), which takes 24 hours. Don't ask farmers for that.

## How this fits the plan

**Decided on 27 December 2026.** These files, sent by WhatsApp, are the bridge until the business account at Google is open, which waits for Ignus after 4 January. Then testers move to Google's test channels, as in [the path to the stores](../plans/stages/2-field-mvp/mvp-to-stores.md). The permanent app ID is not chosen yet. A new ID is a new app on the phone, so what testers recorded before does not go along.

## For agents

The steps are in [`tester-files.yml`](../../.github/workflows/tester-files.yml), and the file is made by [`tester_file.dart`](../../stockman/tool/tester_file.dart). [`check-tester-file.sh`](../../tools/check-tester-file.sh) refuses a file with the wrong app, number or key. `android-review.yml` runs the same on `feature/ignus-version` with a key that lives only in that run, so it needs no secret.
