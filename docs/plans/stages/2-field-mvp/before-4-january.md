---
title: Stage 2 · What Gerrit does before 4 January
summary: The few steps for Ignus's version that no agent can do, in order, with the decisions that wait.
status: living
share: true
updated: 2026-12-25
---

# What Gerrit does before 4 January

**The app is built, with [all seventeen common jobs](../../../build-log/all-jobs-day.md).** The copy to use is `mvp.4`. It is `mvp.3`, in which the computer test [found no failure](../../../build-log/test-mvp-1.md), with [three small repairs](../../../build-log/three-small-repairs.md). The same test runs again on it. An older copy, `mvp.2`, only weighs and vaccinates, and was tested the same way. Ignus gets that one if a new job fails on the phones. What the app can do is in the [build log](../../../build-log/README.md). These steps are left for you, because they need your accounts, your key or your phones.

## Before 2 January, on your laptop

| | Step | Why |
| --- | --- | --- |
| 1 | **[Put the online service online](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#put-it-online).** About ten minutes. Use a new, empty Supabase project. | Without it nobody can make an account, so nobody gets into the app. |
| 2 | **[Make the signing key](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md)** and keep it in two places. | A phone only takes an update with the same key. If the key is lost, every tester has to remove the app and loses their records. |
| 3 | **[Give GitHub the four secrets](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md#4-give-it-to-github)** from steps 1 and 2. | Then GitHub can make the file for the phones. |

Never paste a key, a password or the settings file in a chat.

**Your phone has an older StockMan Demo.** It was signed with another key, so it has to be removed once, and its records go with it. Do that just before you install the new file.

**The fixed copy is already there.** So after setting the secrets, open [the run of `mvp.4` on GitHub](https://github.com/GerritSt/StockMan/actions/runs/51733056679) and choose **Re-run all jobs**. Only if the older copy is needed, do the same with [the run of `mvp.2`](https://github.com/GerritSt/StockMan/actions/runs/51668447459).

## On 2 January, with two Android phones

1. Download the file from GitHub, as [App files for testers](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/tester-files.md#get-it-to-a-tester) says, and put it on both phones.
2. Follow [the test on 2 January](test-on-2-january.md), step by step. The computer part comes first, and was [done on `mvp.3`](../../../releases/v1.0.0-mvp.3.md).

## What waits for your answer

| Question | What we suggest |
| --- | --- |
| **May the app code go into development?** It is on [feature/ignus-version](https://github.com/GerritSt/StockMan/compare/development...feature/ignus-version) now. | Yes, after the test of 2 January. |
| **The page for testers in [Afrikaans](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/testers/toets-stockman.md).** | Read it once as a native speaker. The words to look at are in [its task](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/tasks/2026-12-24-tester-files.md). |

The live hub shows `main`. It changes only when you say yes to that as well.
