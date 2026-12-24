---
title: Stage 2 · Code design for Ignus's version
summary: The folders of the new app, what each may use, what is saved, and what must never break.
status: living
share: true
updated: 2026-12-24
---

# Code design for Ignus's version

For the [4 January version](mvp-build-plan.md#ignuss-version-on-4-january). Gerrit asked for "code that is easy for me to understand therefore modular and in good structure". New here? Read [how the code is laid out](../../../../stockman/README.md) first. It says the same in plain words, with one example.

This page says what is fixed. **The [first working slice](../../../../tasks/2026-12-24-first-slice.md) shows how it looks in code,** and the names in that code are the ones to use. The screens are final in [design round 17](../../../design/mockups/2026-12-24-fourth-review/README.md) and [round 18](../../../design/mockups/2026-12-24-profiles-and-joining/README.md). The reasons are in [how StockMan is built](../../../architecture/farm-record.md), [code that lasts](../../../architecture/lasting-code.md) and [how two phones share one farm](../../../architecture/sharing.md).

## Goal

- One phone holds 100 invented cattle in 6 groups and keeps every saved record through a closed app, airplane mode and an update (F1, F6).
- 0017 and 17 never mix (F2). A weight is saved once and a dose only after its own confirmation (F5).
- Finding a tag, opening an animal and saving a result take under 100 ms of work in the app with 100 cattle and 1,000 records.
- A farm stays on its phone until someone is invited (F1). Then its records go online, only for the people on that farm (F12).
- Two phones on one farm end the same after hours without signal (F11), and ask when they disagree (F14).
- A person signs in once and can then work without signal. Every record carries that person (F10).
- Excel, Word and print show the same result (F9).

## Structure

The old app leaves the project first. The new one is in `stockman/lib`, one folder for each job the code has.

| Folder | Its one job | May use |
| --- | --- | --- |
| `farm/` | The farm: what happened, the rules, the checks and the answers. Plain Dart only. | Nothing else |
| `farm/jobs/` | One file for each job, such as weigh and vaccinate | `farm/` |
| `storage/` | Keep records and photos on the phone | `farm/` |
| `account/` | Register, sign in, stay signed in, sign out | Nothing else |
| `sharing/` | Send and fetch the records of a shared farm | `farm/`, `storage/` |
| `output/` | Turn a session report into Excel, Word or a printed page | `farm/` |
| `screens/` | What the farmer sees and taps, in folders by place: `farm/`, `herd/`, `work/`, `people/`, `start/`, `together/`. `look/` holds shared parts and `words/` the sentences. | All of the above |
| `main.dart` | Connects the parts and starts the app | All of the above |

**A test guards this table.** It reads every import and fails when a file uses a layer it may not. In `farm/` it also refuses Flutter, files, the internet and the clock. `supabase/`, beside `stockman/`, holds the online service. Tests mirror the folders.

**Small and plain.** One subject for each file, about 300 lines at most. Names a farmer would understand. Only comments that say why. No package, helper or layer for something that is used once.

**Alternatives.** Building beside the old app keeps 14,000 lines that agents read and copy. A database searches faster, but 100 cattle fit in memory, and the records can be loaded into one later.

## Interfaces

**A `Record` is one thing that happened.** It has its ID, farm, person, phone, number on that phone, what this phone already knew of the others, the day it happened, the time it was saved, its kind and version, what it is about, what was typed, and **what it changed**. A record that corrects another names it with a reason.

**A `Change` is one thing that is different afterwards,** such as "the group of 0017 is now 2". Changes come from one short fixed list in `farm/record.dart`. Adding to that list needs a new code design. Adding a kind of record does not.

**`Farm` answers questions** and is worked out only from the changes. So it needs no knowledge of jobs. Each subject file, such as `groups.dart`, adds its own questions and actions to it.

| Rule of `Farm` | |
| --- | --- |
| A kind it doesn't know | Kept, and what it changed still counts. The history says "Update the app to see this." |
| A correction | Its changes take the place of the original's. Without changes, the original counts as taken back. Both stay in the history. |
| Two phones disagree | When both changed the same camp or group, or gave the same tag to two animals, and neither knew of the other |
| An answer | A change marked as the answer. The first one counts. |
| No slaughter until | The latest day of all doses that still count |

**`FarmBook` is the only one that writes.** It opens from storage, holds the `Farm`, checks the rule and whether this person may do it, saves the record and then tells the screens. One action by a person is one record, also for many animals. It is saved whole or not at all. `receive` takes records from other phones. A broken rule gives a `FarmProblem` with a code, never a sentence. `screens/words/` turns a code into words.

**A `Job` is one file** with its name in the records, its version, what is typed, what it changes, whether it needs its own confirming step, how an older version is read, and the parts that the table, the popup, the correction and the files show. The first two are weigh and vaccinate.

**`may(profile, action)` in `farm/people.dart`** holds the [profiles table](../../../architecture/sharing.md#profiles) and is the only place for it. Screens ask it what to show.

**Each screen has one way in,** a function such as `openAnimal(context, animalId)`, and gets the farm from `FarmScope.of(context)`. What the app needs from the phone and the internet comes from `AppScope.of(context).phone`. The slice makes nearly all of them, with a plain page behind those that are not built yet. So a screen can be built before the one it opens.

**Behind an interface,** with a stand-in for tests: the storage, the account, the online service, the clock and the maker of IDs.

### Checks

`farm/checks.dart` looks at what is typed and gives a list of checks, each with a code, its facts, and whether the value must be typed again. A check never saves, changes or blocks.

| Check | Rule |
| --- | --- |
| Unusual weight | Too far from what is expected, by the limits below. Without an earlier weight, only one above 1500 kg must be typed again. Gerrit chose this on 24 December 2026. |
| Dose for this animal | Works out ml from the label and the last weight, and shows that weight with its date. It never fills in the dose. |
| Too young | Younger than the label's youngest age. Without a birth date it says that the age is not known. |
| Given before | The same product within 14 days |
| Expired bottle | Warns and still allows the work |
| Similar tag | Such as 0017 beside 17 |

**What weight is expected.** Take the 10 animals weighed just before this one in the session whose last weighing falls in the same row below. For each, divide today's weight by its last weight. The middle of those ten, times this animal's last weight, is what is expected. With fewer than ten, the last weight itself is expected and the wider limit is used.

| Days since the last weighing | Limit with ten animals before it | Limit with the last weight only |
| --- | --- | --- |
| Up to 30 | 12% | 17% |
| 31 to 60 | 17% | 27% |
| 61 to 120 | 26% | 49% |
| More than 120 | 49% | 49% |

Gerrit agreed to 12%, and on 24 December 2026 to the wider limits after 30, 60 and 120 days. The column for fewer than ten animals is our addition. The limits come from [a trial on invented growing cattle](../../../research/weight-estimates.md#a-simple-rule-for-the-first-version) and are not tested on a farm. They stand together in one place in the code.

**Refusing a tag that is already in the herd is a rule,** not a check, so it lives with the action that adds cattle.

### Breeds, reports and files

- **A breed** is a list of parts, each a breed or "not known" with a share as two whole numbers, that make exactly one. Or it is "not sure", without shares. A calf gets half of each parent.
- **A session report** is plain data that a test can fill by hand: title, date, groups, camps, people, bottles, a row for each animal, jobs, skips and corrections. Excel, Word and print read only that.
- **Files** are made as bytes in `output/`. Screens save, share or print them.

## Data

The truth is one file for each farm, only added to, in the app's private storage. The farm is worked out from it when the app opens.

- **Weights are whole grams.** Tags are text. Each animal has its own ID, so a new tag later keeps its history.
- **Names in the records are neutral,** such as `animal` and not `cattle`.
- **A camp belongs to the group,** never to the animal. History works out the group and camp of that day.
- **A dose carries a copy** of the product, batch, expiry and label dose.
- **The order** is the service's numbers first, then what this phone has not sent. Phone clocks are never used for it.
- **Old records stay readable for good.** A saved line is never rewritten. When the shape of a job changes, its file says how the old one is read. For every version given to someone, one example farm file is kept in `stockman/test/old_farms/`, and a test opens all of them.
- **Whether a person's records are shared** never changes a record.
- **A small list on the phone** says which account opens which farm. Signing out leaves the farm on the phone, and another account doesn't see it.
- **Android's automatic copy is off,** in `stockman/android/app/src/main/AndroidManifest.xml`. A copy restored on another phone would look like the same phone twice.

The older app's online tables are not touched. The service gets one file for a new project, `supabase/migrations/20261228000000_shared_farm.sql`. Gerrit puts it there himself with a short guide.

**The online address and public key** stand in the ignored `stockman/.env` on the laptop and are given while building with `--dart-define-from-file=.env`. The app reads them with `String.fromEnvironment`. The file itself is never inside the app.

**Packages.** `stockman/pubspec.yaml` and `stockman/pubspec.lock` lose those for maps, location, Google sign-in, links, the number wheel and settings files, which nothing uses. They gain two:

| Package | Why | Version |
| --- | --- | --- |
| `pdf` | Draws the printed page | 3.11.3, because later ones need a newer Flutter than 3.32.8 |
| `printing` | Opens the phone's own print window | 5.14.3 |

Word needs no package. It is a zip of XML like the Excel file, made with `archive`. The app's version becomes `1.0.0+4`, because a phone refuses a lower number. Records of the old Demo are not read. They are invented.

**Going back** means installing the older file, which Android allows only after removing the app. Invented records are lost then.

## Efficiency

| Path | Limit | How |
| --- | --- | --- |
| Open the app | 1 second for 1,000 records | One read, one pass |
| Search a tag | 100 ms for 100 cattle | In memory, exact match first |
| Save a result | One added line | The farm takes in that one record. No full rebuild. |
| Session table | Smooth with 100 cattle and 5 jobs | Build only visible rows |

A computer test guards the first two. The phone gives the real answer.

## Reliability

| Moment | Behaviour | Proof |
| --- | --- | --- |
| App stops during a save | The unfinished line is dropped and earlier records stay | Storage tests |
| Save fails | The typed value stays, the screen says it was not saved | Widget test |
| Two fast taps on Save | One weight. The dose button never appears under the finger. | Widget test at 320, 360, 390 and 412 px, and text at 1.3 times |
| Dose | Opens its own sheet with tag, product and batch | Widget test |
| Unusual weight | Must be typed again | Test of the check, and widget test |
| Finish with work left | Shows the number, asks one reason and skips the rest | Farm and widget tests |
| Two phones send at once, or a reply is lost | Every record once, in one order | Service checks in PostgreSQL, and the sharing test |
| Someone from another farm, or removed | Refused by the service. The phone closes that farm. | Service checks, and widget test |
| Two phones disagree | Both records stay and both people are asked | Farm test, and on two phones |
| The service is down or paused | Work goes on. The small cloud shows how many records wait. | Widget test |
| Registering or signing in without signal | Says that this step needs it. What was typed stays. | Widget test |
| Opening later without signal, or with an expired sign-in | Opens the farm and any open session | Widget test, and on a phone |
| A record from a newer version of the app | Kept and passed on. Its changes count. | Farm test |
| Same tag again | Refused, and what was typed stays | Farm and widget tests |
| Damaged full line | Stops with a message. Nothing is overwritten. | Storage test |
| No printer, or printing cancelled | Says so. The session stays finished. | Widget test, and on a phone |
| Real keypad, file window, update, airplane mode | | Only on a phone, in the test |

## Gaps

| Gap | Task | Check |
| --- | --- | --- |
| 14,000 lines of an older app stand in the way | [Clear out the old app](../../../../tasks/2026-12-24-clear-old-app.md) | F6 |
| Nothing keeps a farm online for several people | [Farm service](../../../../tasks/2026-12-24-farm-service.md) | F12 |
| No example of the new layers in working code | [First working slice](../../../../tasks/2026-12-24-first-slice.md) | F6 |
| No single record of herd, groups, people and work | [Farm record](../../../../tasks/2026-12-23-farm-record.md) | F6 |
| Old look, five tabs | [Look and pages](../../../../tasks/2026-12-23-look-and-pages.md) | F8 |
| A session covers one camp | [A session](../../../../tasks/2026-12-23-group-session.md) | F5 |
| Records never leave the phone | [Share between phones](../../../../tasks/2026-12-24-share-between-phones.md) | F11 |
| No account, and the older login leads to the online farm tables | [Account and start](../../../../tasks/2026-12-23-sign-in-and-people.md) | F10 |
| No checks across the herd, questions or session report | [Checks and report](../../../../tasks/2026-12-24-farm-answers.md) | F5 |
| Herd is shown per camp and needs the server | [Herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md) | F2 |
| Excel only, no Word or print | [Excel, Word and print](../../../../tasks/2026-12-23-session-files.md) | F9 |
| No quick adding or first sorting | [Add by tag](../../../../tasks/2026-12-23-add-by-tag.md) | F4 |
| Groups can't move | [Groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md) | F3 |
| No finishing with work left | [Correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) | F7 |
| Nobody sees what the other did | [Two phones disagree](../../../../tasks/2026-12-24-two-phones-one-herd.md) | F14 |
| No invitations, everyone sees the same pages | [Profiles and joining](../../../../tasks/2026-12-24-profiles-and-joining.md) | F13 |
| A session belongs to one phone for good | [Take over a session](../../../../tasks/2026-12-24-take-over.md) | F15 |
| No file for sharing was tried | [The app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md) | F1 |
