---
title: The test by computer
summary: Someone who built none of the app tried it on a fixed copy and found no failure. The phones come on 2 January.
updated: 2026-12-24
---

# The test by computer

**Nothing failed.** An agent that built none of the app tried everything a computer can try. None of the fifteen checks is ticked off yet, because each also needs a phone or your own online project.

## What it does

There is now one fixed copy of the app, [test/v1.0.0-mvp.2](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.2). It does not change any more. It replaces a first copy of the same evening, because you chose that a very heavy first weight must be typed twice. The tests were done again on the new copy. The file for the phones is made from it, so you test exactly what the computer tested.

## Where to look

- The [full report](../releases/v1.0.0-mvp.2.md), with every number.
- [The test on 2 January](../plans/stages/2-field-mvp/test-on-2-january.md), which is your walk with two phones.

## How it was tested

- **Your walk, played on the computer.** Steps 2 to 14 and 17 to 24, in the whole app, with the real sign-in program and a local copy of the online service. Each step did what the page says.

  ![Ten moments of the walk](pictures/test-mvp-1-walk.png)

- **A first weight that can't be right.** 4120 kg for a new animal was not saved. The app asked to read the scale again, and then took 412.

  ![The app asks to read the scale again](pictures/test-mvp-2-first-weight.png)

- **2,400 invented farms.** Three phones each did 90 random things, often without signal, with lost answers and restarts. Every time all three ended with the same farm, and no record was lost or doubled.
- **People who should not get in.** A stranger, someone who was taken off and someone without an account were all refused by the online service.
- **The files.** Excel, Word and the printed page say the same: 0017 weighs 348.5 kg, and 17 weighs 315 kg and was 312 kg.

  ![The printed page and the Word file](pictures/test-mvp-1-paper-and-word.png)

- **The look.** The screens were compared with the design by eye. The design is on top and the app below. The differences were already written down in the pages of each piece.

  ![Design on top, app below](pictures/test-mvp-1-beside-design.png)

- **Is the code easy to follow?** You asked for that. Each folder has one job, and a test guards it. The files are short and have names from the farm, such as `move_group`. Start with [the guide](https://github.com/GerritSt/StockMan/blob/test/v1.0.0-mvp.2/stockman/README.md). Two packages that nothing uses can go, and five files are slightly longer than planned.

**Only a phone can show** the real keyboard, sunlight, installing, updating, printing and opening the files.

## What I decided

- **No check is marked as passed.** The computer part went well for all that it can cover, but a tick means that it also worked on the phones.
- **Everything that runs by itself was tested again,** although only one check in the app changed. The comparison with the design was not, because no other screen changed.

## Still open

- The file for the phones. It needs your [three steps](../plans/stages/2-field-mvp/before-4-january.md) first.
- Your walk on 2 January. If a step fails, tell the agent its number.
- Four small points for after 4 January, in the [report](../releases/v1.0.0-mvp.2.md#for-after-4-january).
