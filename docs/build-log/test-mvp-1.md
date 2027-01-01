---
title: The test by computer
summary: Someone who built none of the app tried it on a fixed copy and found no failure. The phones come on 2 January.
updated: 2027-01-01
---

# The test by computer

**Nothing failed in `mvp.6`, the last copy that was tested this way.** It has all seventeen jobs, the three small repairs that you chose and sign-in with Google. An agent that built none of the app tried everything a computer can try. **`mvp.7` to `mvp.13` came after it.** `mvp.7` adds the Excel list and the visit of the vet, `mvp.8` the [simple features](../plans/stages/2-field-mvp/simple-features.md), `mvp.9` the [old weights](old-weights.md), `mvp.10` the [photos](photos.md), Afrikaans and the new icon, `mvp.11` a clean first page and the medicine texts in Afrikaans, `mvp.12` the [settings](settings-page.md), and `mvp.13` the [icon with depth](../design/mockups/2026-12-26-icon-depth/README.md). All their automatic tests pass, but this test by another agent was not repeated for them. On 1 January the [steps of the walk were played on `mvp.13`](../releases/v1.0.0-mvp.13.md#the-walk-of-2-january-played-on-the-computer), and nothing failed. The chat that did it had made the signing and the icon, but none of the features. None of the twenty checks is ticked off yet, because each also needs a phone or your own online project.

## What it does

There are nine fixed copies of the app. They don't change any more, and the file for the phones is made from them. So you test exactly what the computer tested.

- **[mvp.13](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.13)** has everything of `mvp.12`, with the [bull of the icon raised off the green](../design/mockups/2026-12-26-icon-depth/README.md). Take this one to try, until the copy of 1 January is there.
- **[mvp.12](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.12)** has everything of `mvp.11`, with [settings](settings-page.md) in the place of the profile, and photos of cattle and people that open large.
- **[mvp.11](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.11)** has everything of `mvp.10`, with a clean first page where the photo opens large, and the medicine texts in [Afrikaans](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/build-log/afrikaans.md).
- **[mvp.10](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.10)** has everything of `mvp.9`, with [photos](photos.md), Afrikaans and Gerrit's bull as the icon.
- **[mvp.9](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.9)** has everything of 25 December, with the old weights.
- **[mvp.8](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.8)** is the same app without the old weights.
- **[mvp.7](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.7)** has everything of `mvp.6`, [loading a list from Excel](load-excel-list.md) and the [visit of the vet](vet-visit.md).
- **[mvp.6](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.6)** has all seventeen common jobs, the [three small repairs](three-small-repairs.md) and [sign-in with Google](google-sign-in.md). It stays ready if only the two newest parts fail. It replaces `mvp.3`, `mvp.4` and `mvp.5`.
- **[mvp.2](https://github.com/GerritSt/StockMan/tree/test/v1.0.0-mvp.2)** only weighs and vaccinates. It stays ready for Ignus if one of the new jobs fails on the phones.

## Where to look

- The full report of [mvp.13](../releases/v1.0.0-mvp.13.md), of [mvp.12](../releases/v1.0.0-mvp.12.md), of [mvp.11](../releases/v1.0.0-mvp.11.md), of [mvp.10](../releases/v1.0.0-mvp.10.md), of [mvp.9](../releases/v1.0.0-mvp.9.md), of [mvp.8](../releases/v1.0.0-mvp.8.md), of [mvp.7](../releases/v1.0.0-mvp.7.md), of [mvp.6](../releases/v1.0.0-mvp.6.md) and of [mvp.2](../releases/v1.0.0-mvp.2.md), with every number.
- [The test on 2 January](../plans/stages/2-field-mvp/test-on-2-january.md), which is your walk with two phones.

## How sign-in with Google was tested

- **With Supabase's real sign-in program.** Only Google's own page was played by a stand-in, because a computer can't try the real one. So your first tap on **Continue with Google**, on a phone, is still a real test.
- **One person stays one person.** Someone made an account by email, and later came with Google and the same address. It was the same person with the same farm.
- **When it goes wrong.** Cancel, coming back without choosing, no signal, and Android closing the app in the middle. Each time the app says what happened, or goes on where it was.
- **Without signal afterwards.** The farm opens, and the right name stands on each record.
- **Everything else again.** The whole walk, the invented farms, an older farm file, phones with an older copy and 2,000 cattle, all on `mvp.6`.

  ![The first page on a very small phone, coming back without choosing, a new person, the same farm by email and Google, and the page when Google is not switched on](pictures/test-mvp-6-google.png)

## How the three repairs were tested

- **One repair had a fault, and the test found it.** A cow was missing while a session was finished. When she was found, the finished session said again that she had two jobs to do. That was in `mvp.4`. It is repaired in `mvp.5`, and a finished session now stays as it is.
- **Boxes with a field.** Eight of them were opened on small and large phones, with the keyboard up. The box stays in its place, and the keyboard covers no button.
- **Everything else again.** The whole walk, the invented farms, an older farm file and 2,000 cattle were done again on `mvp.5`. Phones that still have an older copy can work on the same farm.

  ![A sold and a missing cow in a session, the finished session, and two boxes with the keyboard up](pictures/test-mvp-5-repairs.png)

## How the seventeen jobs were tested

- **The new steps of your walk.** Steps 25 to 36, in the whole app. Each step did what the page says. The older steps were played again too, and still work.

  ![Seven jobs in one session, from the start to the finish](pictures/test-mvp-3-seven-jobs.png)

  ![A check, a treatment, a new tag, a missing cow and a death](pictures/test-mvp-3-other-jobs.png)

  ![A birth, a purchase, a sale, a dip and a count](pictures/test-mvp-3-in-and-out.png)

- **A sale on one phone and a treatment on the other.** Both phones had no signal. Afterwards both said that the animal was sold, and both showed the treatment in its history.
- **1,200 invented farms with all seventeen jobs.** Three phones each did 110 random things. They always ended the same, and every undo put the farm back exactly as it was.
- **An older farm file.** A farm made with `mvp.2`, with a session still open, went on in the new app without losing anything.
- **2,000 cattle instead of 100.** Everything still worked. One Save took less than half a second on the test computer.

  ![2,000 cattle in one session, and some small moments](pictures/test-mvp-3-big-list.png)

- **Is the code still easy to follow?** Each new job has its own file with a farm name, such as `dip`. Two files have grown too long and are worth splitting later. [The guide](https://github.com/GerritSt/StockMan/blob/test/v1.0.0-mvp.6/stockman/README.md) covers all the jobs.

## How the first version was tested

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

- **The other small points wait until after 4 January.** None of them breaks a check, and each repair needs a new copy and all the tests again.
- **No check is marked as passed.** The computer part went well for all that it can cover, but a tick means that it also worked on the phones.
- **For `mvp.2`, everything that runs by itself was tested again,** although only one check in the app had changed.

## Still open

- A test of the last copy before 2 January, by an agent that built none of it.
- The file for the phones. It needs your [last steps](../plans/stages/2-field-mvp/before-4-january.md) first.
- Your walk on 2 January. If a step fails, tell the agent its number.
- Small points for after 4 January: [nine](../releases/v1.0.0-mvp.6.md#for-after-4-january) and [four older ones](../releases/v1.0.0-mvp.2.md#for-after-4-january).
