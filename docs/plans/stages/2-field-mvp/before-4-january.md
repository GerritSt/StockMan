---
title: Stage 2 · What Gerrit does before 4 January
summary: The few steps for Ignus's version that no agent can do, in order, with the decisions that wait.
status: living
share: true
updated: 2027-01-01
---

# What Gerrit does before 4 January

**The app is built, with [all seventeen common jobs](../../../build-log/all-jobs-day.md).** The copy to try now is `mvp.13`. It has the [settings](../../../build-log/settings-page.md) behind the gear, the [photos](../../../build-log/photos.md), the whole app in Afrikaans, your bull as the icon, and everything of 25 December: [lists from Excel](../../../build-log/load-excel-list.md), the [visit of the vet](../../../build-log/vet-visit.md), the [simple features](simple-features.md) and [old weights](../../../build-log/old-weights.md). [All its automatic tests pass](../../../releases/v1.0.0-mvp.9.md). The copy for 2 January is made on the evening of 1 January. Nothing in the app has changed since `mvp.13`, so that one can be it, if Gerrit says so. Eight older copies stay ready. `mvp.12` is the same app with the plain bull as its icon, `mvp.11` is that one with the profile of before, `mvp.10` is that one with the first page of before and the medicine texts in English, `mvp.9` has no photos and no Afrikaans, `mvp.8` also without the old weights, `mvp.7` also without the simple features, and `mvp.6` also without the Excel list and the vet. `mvp.2` only weighs and vaccinates. What the app can do is in the [build log](../../../build-log/README.md). These steps are left for you, because they need your accounts, your key or your phones.

## Before 2 January, on your laptop

| | Step | Why |
| --- | --- | --- |
| 1 | **Done on 25 December: the [online service](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#put-it-online) is online.** Email and password are switched on. The first phone signed in on 27 December, with Google. Two phones have not shared a farm through it yet. | Without it nobody can make an account, so nobody gets into the app. |
| 2 | **Done on 25 December: the [signing key](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md) is made.** Keep a second copy of it before real cattle go in. | A phone only takes an update with the same key. If the key is lost, every tester has to remove the app and loses their records. |
| 3 | **Done on 25 December: GitHub has the [four secrets](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md#4-give-it-to-github)** and makes the signed files by itself. | So every new copy gets a file without any step from you. |

**Done on 25 December: [sign in with Google](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#let-people-sign-in-with-google) is switched on.** The way from StockMan to Google's page was tried in a browser on a computer. **On 27 December Gerrit signed in with it on his own phone, and it worked.** If it fails on another phone, email and password work.

Never paste a key, a password or the settings file in a chat.

## Try the newest copy on your own phone

**Done on 27 December with the newest copy, `mvp.13`:** it updated the older one on your phone, and signing in with Google worked. Still open there, if you have a minute: take a photo of an animal with the phone's camera. The steps below stay for a next copy.

1. On the laptop, open [the run of `mvp.13`](https://github.com/GerritSt/StockMan/actions/runs/52088649002), signed in to GitHub. Under **Artifacts**, download **StockMan-Demo** and extract the zip.
2. **Only if a StockMan Demo from before 25 December is on the phone: remove it first. Its records go with it,** because it was signed with another key. Write down or export first what you want to keep. This is needed only once.
3. Send the `.apk` file to yourself, for example on WhatsApp, and tap it on the phone. Allow the install when Android asks.

**From now on, install each new file over the old one** and don't remove the app. Then the records stay.

Older copies have their own runs: [`mvp.12`](https://github.com/GerritSt/StockMan/actions/runs/51942201764), [`mvp.11`](https://github.com/GerritSt/StockMan/actions/runs/51936430909), [`mvp.10`](https://github.com/GerritSt/StockMan/actions/runs/51867034074), [`mvp.9`](https://github.com/GerritSt/StockMan/actions/runs/51848731104), [`mvp.8`](https://github.com/GerritSt/StockMan/actions/runs/51834506822), [`mvp.7`](https://github.com/GerritSt/StockMan/actions/runs/51756025044), [`mvp.6`](https://github.com/GerritSt/StockMan/actions/runs/51742954262) and [`mvp.2`](https://github.com/GerritSt/StockMan/actions/runs/51668447459). A phone refuses to go back to an older file. Then use **Re-run all jobs** on that run, which gives the file a higher number.

## On 2 January, with two Android phones

1. Download the file from GitHub, as [App files for testers](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/tester-files.md#get-it-to-a-tester) says, and put it on both phones.
2. Follow [the test on 2 January](test-on-2-january.md), step by step. Its list [Have this ready](test-on-2-january.md#have-this-ready) says which phone is which. Download the [list with invented cattle](https://github.com/GerritSt/StockMan/raw/development/docs/plans/stages/2-field-mvp/cattle-list-for-2-january.xlsx) on phone A first, for step 37.

## What waits for your answer

| Question | What we suggest |
| --- | --- |
| **May the app code go into development?** It is on [feature/ignus-version](https://github.com/GerritSt/StockMan/compare/development...feature/ignus-version) now. | Yes, after the test of 2 January. |
| **The page for testers in [Afrikaans](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/testers/toets-stockman.md).** | Read it once as a native speaker. The words to look at are in [its task](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/tasks/2026-12-24-tester-files.md). |

The live hub shows `main`. It changes only when you say yes to that as well.
