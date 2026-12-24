---
title: Stage 2 · Building Ignus's version with several agents
summary: The message that starts an agent, which tasks run side by side, and what an agent does when it is stuck.
status: draft
share: true
updated: 2026-12-24
---

# Building Ignus's version with several agents

**The tasks below may still change.** Gerrit wants to discuss [code that lasts](../../../architecture/lasting-code.md) first.

**Building starts with Gerrit's "Build it".** The board shows whether it was given: until then it says DESIGN, and nobody claims anything. This page is all an agent needs to begin.

## Start an agent

Give every agent the same message. It picks its own task.

> Continue StockMan. Work in GerritSt/StockMan on the development branch. Read docs/plans/stages/2-field-mvp/mvp-build-together.md first, then claim one available task, finish it and bring it into development. Then take the next one, until none is available.

**Three agents is a good number.** By the size of the tasks, one agent would need 79 units of work, two 42, three 34 and eight 29. More than three gains little, because some tasks must wait for others. These are sizes, not hours.

**Start with two.** Only tasks 1 and 4 are open at first. The third can start when task 1 is done.

## What waits for what

An agent never has to work this out. Each task names what it waits for under `depends`, and `node tools/team.mjs board` shows it as WAITING, AVAILABLE or BUSY. A task opens by itself when the last one it waits for is finished on development.

```mermaid
flowchart LR
  t1["1 Frame"] --> t2["2 Farm record"]
  t1["1 Frame"] --> t3["3 Look and pages"]
  t2["2 Farm record"] --> t5["5 A session"]
  t3["3 Look and pages"] --> t5["5 A session"]
  t2["2 Farm record"] --> t6["6 Share between phones"]
  t4["4 Farm service"] --> t6["6 Share between phones"]
  t2["2 Farm record"] --> t7["7 Account and start"]
  t3["3 Look and pages"] --> t7["7 Account and start"]
  t2["2 Farm record"] --> t8["8 Checks and report"]
  t2["2 Farm record"] --> t9["9 Herd and animal"]
  t3["3 Look and pages"] --> t9["9 Herd and animal"]
  t3["3 Look and pages"] --> t10["10 Excel, Word and print"]
  t2["2 Farm record"] --> t11["11 Add by tag"]
  t3["3 Look and pages"] --> t11["11 Add by tag"]
  t2["2 Farm record"] --> t12["12 Groups and camps"]
  t3["3 Look and pages"] --> t12["12 Groups and camps"]
  t5["5 A session"] --> t13["13 Correct and finish"]
  t8["8 Checks and report"] --> t13["13 Correct and finish"]
  t10["10 Excel, Word and print"] --> t13["13 Correct and finish"]
  t11["11 Add by tag"] --> t13["13 Correct and finish"]
  t8["8 Checks and report"] --> t14["14 Two phones disagree"]
  t6["6 Share between phones"] --> t14["14 Two phones disagree"]
  t12["12 Groups and camps"] --> t14["14 Two phones disagree"]
  t7["7 Account and start"] --> t15["15 Profiles and joining"]
  t6["6 Share between phones"] --> t15["15 Profiles and joining"]
  t13["13 Correct and finish"] --> t16["16 Take over a session"]
  t6["6 Share between phones"] --> t16["16 Take over a session"]
  t9["9 Herd and animal"] --> t17["17 The app for Ignus"]
  t14["14 Two phones disagree"] --> t17["17 The app for Ignus"]
  t15["15 Profiles and joining"] --> t17["17 The app for Ignus"]
  t16["16 Take over a session"] --> t17["17 The app for Ignus"]
```

| | Task | Waits for | Check |
| --- | --- | --- | --- |
| 1 | [Frame](../../../../tasks/2026-12-24-farm-frame.md) | nothing | F6 |
| 2 | [Farm record](../../../../tasks/2026-12-23-farm-record.md) | 1 | F6 |
| 3 | [Look and pages](../../../../tasks/2026-12-23-look-and-pages.md) | 1 | F8 |
| 4 | [Farm service](../../../../tasks/2026-12-24-farm-service.md) | nothing | F12 |
| 5 | [A session](../../../../tasks/2026-12-23-group-session.md) | 2, 3 | F5 |
| 6 | [Share between phones](../../../../tasks/2026-12-24-share-between-phones.md) | 2, 4 | F11 |
| 7 | [Account and start](../../../../tasks/2026-12-23-sign-in-and-people.md) | 2, 3 | F10 |
| 8 | [Checks and report](../../../../tasks/2026-12-24-farm-answers.md) | 2 | F5 |
| 9 | [Herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md) | 2, 3 | F2 |
| 10 | [Excel, Word and print](../../../../tasks/2026-12-23-session-files.md) | 3 | F9 |
| 11 | [Add by tag](../../../../tasks/2026-12-23-add-by-tag.md) | 2, 3 | F4 |
| 12 | [Groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md) | 2, 3 | F3 |
| 13 | [Correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) | 5, 8, 10, 11 | F7 |
| 14 | [Two phones disagree](../../../../tasks/2026-12-24-two-phones-one-herd.md) | 8, 6, 12 | F14 |
| 15 | [Profiles and joining](../../../../tasks/2026-12-24-profiles-and-joining.md) | 7, 6 | F13 |
| 16 | [Take over a session](../../../../tasks/2026-12-24-take-over.md) | 13, 6 | F15 |
| 17 | [The app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md) | 9, 14, 15, 16 | F1 |

**Tasks that can run at the same time never own the same file.** This was checked for every pair. The first task makes all files and names, so nobody has to guess or invent one.

## How an agent works

1. **Look.** `node tools/team.mjs board`. If nothing is AVAILABLE, say what is being waited for and stop.
2. **Claim.** `node tools/team.mjs claim worker`. It takes the first available task and makes its branch. If another agent was faster, look again.
3. **Read.** `node tools/team.mjs brief TASK_ID` prints the task with the [code design](mvp-code-design.md). Open the screens it names.
4. **Say it back.** Add `Understanding:` to the task in your own words, before any code.
5. **Build** only the files the task owns. Push often with a `Progress:` line, so that others can see you are busy.
6. **Prove it.** Run the task's tests and the whole app's tests. Add `Evidence:` and `Next:`, mark it done and run `node tools/team.mjs ready`.
7. **Bring it in.** Merge the latest development into your branch, run the tests again, wait for green checks on GitHub and push to development. Delete your branch.

The full rules are in [Continue StockMan from any chat](../../../development/parallel-agents.md#execute-one-task). Gerrit's "Build it" covers bringing checked code from these tasks into development. It does not cover `main`, the stores, the online project or anything outside the list.

## When something is in the way

| Situation | What to do |
| --- | --- |
| The code design is unclear, or a name is missing | Write `Blocked:` with one question and stop. Do not invent it, because another agent may be inventing it too. |
| You need a change in a file you don't own | The same. Name the file and the change. |
| Another task turns out to be wrong | Write it under `Next:` in your own task. Do not repair it quietly. |
| Development moved while you worked | Merge it in, run the tests again and go on |
| A check on GitHub fails | Repair it before anything else. Every failed run sends Gerrit an email, so run the checks yourself first. |
| Your own idea is better than the design | Write it under `Next:`. Build what is designed. |

## Good to know

- **Flutter 3.32.8** is what GitHub uses. A cloud machine can download it from `storage.googleapis.com`.
- **An Android file can't be made on every cloud machine.** GitHub builds one when `pubspec.yaml` or Android files change on development. Look at that run after tasks 1 and 17. The file for Ignus is made on Gerrit's laptop.
- **Only invented cattle, names and emails** in code, tests and logs. No keys.
- **Every button asks `may` first,** so a worker sees only what a worker may do.

## If time runs short

Building stops on Friday 1 January in the evening. The order in which work drops out is in the [plan](mvp-build-plan.md#what-can-wait-without-harm). Sharing can wait as a whole. Then tasks 6, 14, 15 and 16 stop. Task 17 is changed so that it goes on without them, and Gerrit approves that change.
