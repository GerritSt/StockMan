---
title: Stage 2 · What Gerrit does before 4 January
summary: The few steps for Ignus's version that no agent can do, in order, with the decisions that wait.
status: living
share: true
updated: 2026-12-24
---

# What Gerrit does before 4 January

The app is almost built. What is finished is in the [build log](../../../build-log/README.md). These steps are left for you, because they need your accounts, your key or your phones.

## Before 2 January, on your laptop

| | Step | Why |
| --- | --- | --- |
| 1 | **[Put the online service online](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#put-it-online).** About ten minutes. Use a new, empty Supabase project. | Without it nobody can make an account, so nobody gets into the app. |
| 2 | **[Make the signing key](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md)** and keep it in two places. | A phone only takes an update with the same key. If the key is lost, every tester has to remove the app and loses their records. |
| 3 | **[Give GitHub the four secrets](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/signing-key.md#4-give-it-to-github)** from steps 1 and 2. | Then GitHub makes the file by itself as soon as the fixed test copy is made. |

Never paste a key, a password or the settings file in a chat.

**Your phone has an older StockMan Demo.** It was signed with another key, so it has to be removed once, and its records go with it. Do that just before you install the new file.

## On 2 January, with two Android phones

1. Download the file from GitHub, as [App files for testers](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/development/tester-files.md#get-it-to-a-tester) says, and put it on both phones.
2. Go through the [test plan](field-mvp-testing.md). An agent that built none of it does the same on the computer.
3. Look hardest at what only a phone can show:
   - whether the keypad covers a button, and whether you can read it in the sun
   - whether Excel, Word and print open from the phone
   - two phones without signal that both change something, and then get signal again
   - an update over an open session

## What waits for your answer

| Question | What we suggest |
| --- | --- |
| **May the app code go into development?** It is on [feature/ignus-version](https://github.com/GerritSt/StockMan/compare/development...feature/ignus-version) now. | Yes, after the test of 2 January. |
| **A first weight that can't be right.** An animal without an earlier weight can get 4120 kg without a warning, because the approved check compares with an earlier weight. | Ask for it twice above 1500 kg. |
| **The page for testers in [Afrikaans](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/testers/toets-stockman.md).** | Read it once as a native speaker. The words to look at are in [its task](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/tasks/2026-12-24-tester-files.md). |

The live hub shows `main`. It changes only when you say yes to that as well.
