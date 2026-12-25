---
title: Stage 2 · What Gerrit does before 4 January
summary: The few steps for Ignus's version that no agent can do, in order, with the decisions that wait.
status: living
share: true
updated: 2026-12-25
---

# What Gerrit does before 4 January

**The app is built, with [all seventeen common jobs](../../../build-log/all-jobs-day.md).** The copy to use is `mvp.7`. It also [loads a cattle list from Excel](../../../build-log/load-excel-list.md) and has the [visit of the vet](../../../build-log/vet-visit.md), which you asked for on 25 December. [All its automatic tests pass](../../../releases/v1.0.0-mvp.7.md). Two older copies stay ready, and [no computer test found a failure](../../../build-log/test-mvp-1.md) in them. `mvp.6` is the same app without those two parts. `mvp.2` only weighs and vaccinates. What the app can do is in the [build log](../../../build-log/README.md). These steps are left for you, because they need your accounts, your key or your phones.

## Before 2 January, on your laptop

| | Step | Why |
| --- | --- | --- |
| 1 | **Done on 25 December: the [online service](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#put-it-online) is online.** Email and password are switched on. No phone has used it yet. | Without it nobody can make an account, so nobody gets into the app. |
| 2 | **[Make the signing key](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md)** and keep it in two places. | A phone only takes an update with the same key. If the key is lost, every tester has to remove the app and loses their records. |
| 3 | **[Give GitHub the four secrets](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md#4-give-it-to-github)** from steps 1 and 2. | Then GitHub can make the file for the phones. |

**Done on 25 December: [sign in with Google](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#let-people-sign-in-with-google) is switched on.** The way from StockMan to Google's page was tried in a browser on a computer. Nobody has chosen an account yet, so step 2 of the [test](test-on-2-january.md) is the first real sign-in. It needs no new file. If it fails, email and password work.

Never paste a key, a password or the settings file in a chat.

**Your phone has an older StockMan Demo.** It was signed with another key, so it has to be removed once, and its records go with it. Do that just before you install the new file.

**The fixed copy is already there.** So after setting the secrets, open [the run of `mvp.7` on GitHub](https://github.com/GerritSt/StockMan/actions/runs/51756025044) and choose **Re-run all jobs**. Only if an older copy is needed, do the same with [the run of `mvp.6`](https://github.com/GerritSt/StockMan/actions/runs/51742954262) or [the run of `mvp.2`](https://github.com/GerritSt/StockMan/actions/runs/51668447459).

**A later copy may replace `mvp.7`,** when some of the [simple features](simple-features.md) come in before 2 January. This page then names it. Your key and secrets stay the same, and GitHub makes that file by itself.

## On 2 January, with two Android phones

1. Download the file from GitHub, as [App files for testers](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/tester-files.md#get-it-to-a-tester) says, and put it on both phones.
2. Follow [the test on 2 January](test-on-2-january.md), step by step. Download the [list with invented cattle](https://github.com/GerritSt/StockMan/raw/development/docs/plans/stages/2-field-mvp/cattle-list-for-2-january.xlsx) on phone A first, for step 37.

## What waits for your answer

| Question | What we suggest |
| --- | --- |
| **May the app code go into development?** It is on [feature/ignus-version](https://github.com/GerritSt/StockMan/compare/development...feature/ignus-version) now. | Yes, after the test of 2 January. |
| **The page for testers in [Afrikaans](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/testers/toets-stockman.md).** | Read it once as a native speaker. The words to look at are in [its task](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/tasks/2026-12-24-tester-files.md). |

The live hub shows `main`. It changes only when you say yes to that as well.
