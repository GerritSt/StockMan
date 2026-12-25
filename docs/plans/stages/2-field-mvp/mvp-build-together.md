---
title: Stage 2 · Building Ignus's version with several agents
summary: The message that starts an agent, which tasks run side by side, and what an agent does when it is stuck.
status: living
share: true
updated: 2026-12-24
---

# Building Ignus's version with several agents

**Gerrit said "start with the building" on 24 December 2026.** This page is all an agent needs to begin.

## Start an agent

Give every agent the same message. It picks its own task. Gerrit prefers Opus 5.6 on high effort.

> Continue StockMan. Work in GerritSt/StockMan. Read docs/plans/stages/2-field-mvp/mvp-build-together.md on the development branch first and follow it. Claim one available task, finish it and bring it into feature/ignus-version. Then take the next one, until none is available.

| When | Agents that can work at once |
| --- | --- |
| At the start | 2, on tasks 1 and 2 |
| After task 3, the first slice | 3, on tasks 4 and 5 and what is left of 2 |
| After tasks 4 and 5 | Up to 8 |

Counted in the sizes of the tasks, one agent needs 81, two 44, three 38 and eight 31. More than four gains little. These are sizes, not hours.

## Where the work goes

| What | Where |
| --- | --- |
| **App code and the online service** | **`feature/ignus-version`.** Never on development, until Gerrit has said yes to it. |
| Plans, designs and this page | development |
| The build log | Written with the task. `node tools/team.mjs log TASK_ID` puts a copy on development, so Gerrit sees it after one `git pull`. |

## How far it is

Run `node tools/team.mjs board`. The finished pieces are in the [build log](../../../build-log/README.md).

## What waits for what

Each task names what it waits for under `depends`, and the board shows it as WAITING, AVAILABLE or BUSY. A task opens by itself when the last one it waits for is finished.

```mermaid
flowchart LR
  t1["1 Clear out the old app"] --> t3["3 First working slice"]
  t3["3 First working slice"] --> t4["4 Farm record"]
  t3["3 First working slice"] --> t5["5 Look and pages"]
  t4["4 Farm record"] --> t6["6 A session"]
  t5["5 Look and pages"] --> t6["6 A session"]
  t4["4 Farm record"] --> t7["7 Share between phones"]
  t2["2 Farm service"] --> t7["7 Share between phones"]
  t4["4 Farm record"] --> t8["8 Account and start"]
  t5["5 Look and pages"] --> t8["8 Account and start"]
  t4["4 Farm record"] --> t9["9 Checks and report"]
  t4["4 Farm record"] --> t10["10 Herd and animal"]
  t5["5 Look and pages"] --> t10["10 Herd and animal"]
  t5["5 Look and pages"] --> t11["11 Excel, Word and print"]
  t4["4 Farm record"] --> t12["12 Add by tag"]
  t5["5 Look and pages"] --> t12["12 Add by tag"]
  t4["4 Farm record"] --> t13["13 Groups and camps"]
  t5["5 Look and pages"] --> t13["13 Groups and camps"]
  t6["6 A session"] --> t14["14 Correct and finish"]
  t9["9 Checks and report"] --> t14["14 Correct and finish"]
  t11["11 Excel, Word and print"] --> t14["14 Correct and finish"]
  t12["12 Add by tag"] --> t14["14 Correct and finish"]
  t9["9 Checks and report"] --> t15["15 Two phones disagree"]
  t7["7 Share between phones"] --> t15["15 Two phones disagree"]
  t13["13 Groups and camps"] --> t15["15 Two phones disagree"]
  t8["8 Account and start"] --> t16["16 Profiles and joining"]
  t7["7 Share between phones"] --> t16["16 Profiles and joining"]
  t14["14 Correct and finish"] --> t17["17 Take over a session"]
  t7["7 Share between phones"] --> t17["17 Take over a session"]
  t10["10 Herd and animal"] --> t18["18 The app for Ignus"]
  t15["15 Two phones disagree"] --> t18["18 The app for Ignus"]
  t16["16 Profiles and joining"] --> t18["18 The app for Ignus"]
  t17["17 Take over a session"] --> t18["18 The app for Ignus"]
  t18["18 The app for Ignus"] --> t19["19 The other jobs"]
  t19["19 The other jobs"] --> t20["20 Session jobs"]
  t19["19 The other jobs"] --> t21["21 One animal"]
  t19["19 The other jobs"] --> t22["22 In and out"]
  t19["19 The other jobs"] --> t23["23 Dip and count"]
  t20["20 Session jobs"] --> t24["24 All jobs, one day"]
  t21["21 One animal"] --> t24["24 All jobs, one day"]
  t22["22 In and out"] --> t24["24 All jobs, one day"]
  t23["23 Dip and count"] --> t24["24 All jobs, one day"]
```

| | Task | Waits for | Check |
| --- | --- | --- | --- |
| 1 | [Clear out the old app](../../../../tasks/2026-12-24-clear-old-app.md) | nothing | F6 |
| 2 | [Farm service](../../../../tasks/2026-12-24-farm-service.md) | nothing | F12 |
| 3 | [First working slice](../../../../tasks/2026-12-24-first-slice.md) | 1 | F6 |
| 4 | [Farm record](../../../../tasks/2026-12-23-farm-record.md) | 3 | F6 |
| 5 | [Look and pages](../../../../tasks/2026-12-23-look-and-pages.md) | 3 | F8 |
| 6 | [A session](../../../../tasks/2026-12-23-group-session.md) | 4, 5 | F5 |
| 7 | [Share between phones](../../../../tasks/2026-12-24-share-between-phones.md) | 4, 2 | F11 |
| 8 | [Account and start](../../../../tasks/2026-12-23-sign-in-and-people.md) | 4, 5 | F10 |
| 9 | [Checks and report](../../../../tasks/2026-12-24-farm-answers.md) | 4 | F5 |
| 10 | [Herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md) | 4, 5 | F2 |
| 11 | [Excel, Word and print](../../../../tasks/2026-12-23-session-files.md) | 5 | F9 |
| 12 | [Add by tag](../../../../tasks/2026-12-23-add-by-tag.md) | 4, 5 | F4 |
| 13 | [Groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md) | 4, 5 | F3 |
| 14 | [Correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) | 6, 9, 11, 12 | F7 |
| 15 | [Two phones disagree](../../../../tasks/2026-12-24-two-phones-one-herd.md) | 9, 7, 13 | F14 |
| 16 | [Profiles and joining](../../../../tasks/2026-12-24-profiles-and-joining.md) | 8, 7 | F13 |
| 17 | [Take over a session](../../../../tasks/2026-12-24-take-over.md) | 14, 7 | F15 |
| 18 | [The app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md) | 10, 15, 16, 17 | F1 |
| 19 | [The farm remembers the other common jobs](../../../../tasks/2026-12-24-other-jobs-record.md) | 18 | F16 |
| 20 | [Five more jobs in a session](../../../../tasks/2026-12-24-session-jobs.md) | 19 | F16 |
| 21 | [One animal at any time: treat, new tag, missing, death and a reminder](../../../../tasks/2026-12-24-animal-jobs.md) | 19 | F17 |
| 22 | [Cattle in and out: birth, buy and sell](../../../../tasks/2026-12-24-cattle-in-out-pages.md) | 19 | F18 |
| 23 | [Dip, count and what needs attention](../../../../tasks/2026-12-24-dip-count-attention.md) | 19 | F19 |
| 24 | [All jobs on one farm day](../../../../tasks/2026-12-24-all-jobs-day.md) | 20, 21, 22, 23 | F20 |

**Tasks that can run at the same time never own the same file.** This was checked for every pair.

## How an agent works

1. **Look.** `git fetch origin`, check out `feature/ignus-version` in a folder of your own and run `node tools/team.mjs board`. If nothing is AVAILABLE, say what is being waited for and stop.
2. **Claim.** `node tools/team.mjs claim worker`. It takes the first available task and makes its branch. If another agent was faster, look again.
3. **Read.** The task, [how the code is laid out](../../../../stockman/README.md) and the [code design](mvp-code-design.md). Open the screens it names. From task 4 on, read the first slice's code before writing any, and write yours the same way.
4. **Say it back.** Add `Understanding:` to the task in your own words, before any code.
5. **Build** only the files the task owns. Push your branch often with a `Progress:` line, so that others can see you are busy.
6. **Prove it.** Run the task's tests and the whole app's tests. For screens, make pictures at 360 pixels with `savePicture` in `stockman/test/pictures.dart`, look at them beside the design, and put them in the build log.
7. **Write it down.** Fill `docs/build-log/<task>.md` as the [build log](../../../build-log/README.md) shows. Add `Evidence:` and `Next:` to the task, set `status: done`, add `done: YYYY-MM-DD`, `actual: <hours you worked>` and `time: measured` to its header, and run `node tools/team.mjs ready`.
8. **Bring it in.** Merge the latest `feature/ignus-version` into your branch, run the tests again and push your branch. When its checks on GitHub are green, push to `feature/ignus-version`, run `node tools/team.mjs log TASK_ID` and delete your branch.

The full rules are in [Continue StockMan from any chat](../../../development/parallel-agents.md#execute-one-task). Nothing here covers development, `main`, the stores, the real online project or anything outside the list.

## Code that Gerrit can read

He asked for code that is "easy for me to understand therefore modular and in good structure". So:

- Plain names from the farm, small files, one subject for each.
- The obvious way, not the clever one. No general solution for something that happens once.
- A comment only where the reason is not evident.
- Your task says what is fixed and what you decide. Decide it, and write it in the build log. Don't ask about small things.

## When something is in the way

| Situation | What to do |
| --- | --- |
| A saved record, a safety step or what the farmer sees would have to change | Write `Blocked:` with one question and stop. |
| You need a small change in a file you don't own | First look whether it is open to every task, as said below. If not, write `Blocked:` with the file and the change. If its owner is finished, the coordinator can allow it. |
| Another task turns out to be wrong | Write it under `Next:` in your own task. Do not repair it quietly. |
| The build branch moved while you worked | Merge it in, run the tests again and go on |
| A check on GitHub fails | Repair it before anything else. Every failed run sends Gerrit an email, so run the checks yourself first. |
| Your own idea is better than the design | Write it under `Next:`. Build what is designed. |

## Good to know

- **Flutter 3.32.8** is what GitHub uses. A cloud machine can download it from `storage.googleapis.com`.
- **An Android file can't be made on every cloud machine.** GitHub builds one on `feature/ignus-version` when the packages or Android files change. The file for Ignus is made on Gerrit's laptop.
- **Tests of screens** use `testPhone()` and `MemoryFiles` from `stockman/test/stand_ins.dart`. If your task needs another stand-in, put it beside your own tests.
- **Some files are open to every task:** the shared parts in `stockman/lib/screens/look/`, the words in `stockman/lib/screens/words/`, the tests of the screens, and `stockman/test/stand_ins.dart`. A test of another page changes only when your page took the place of one that was not built yet. `open` in `tools/team.json` has the list. Add what your own part needs, push it early so that others can use it, and leave the rest as it is.
- **A page that gets too long** may be split. You may add a new file in a folder where you already own one, with its test, as long as no other task owns it. Tell the task that comes after yours under `Next:`.
- **Only invented cattle, names and emails** in code, tests, pictures and logs. No keys.

## What only Gerrit can do

None of this holds up the other tasks. The steps, in order and with their guides, are in [What Gerrit does before 4 January](before-4-january.md).

## If time runs short

Building stops on Friday 1 January in the evening. The order in which work drops out is in the [plan](mvp-build-plan.md#what-can-wait-without-harm). Sharing can wait as a whole. Then tasks 7, 15, 16 and 17 stop. Task 18 is changed so that it goes on without them, and Gerrit approves that change.
