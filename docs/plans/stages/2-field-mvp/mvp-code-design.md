---
title: Stage 2 · Code design for Ignus's version
summary: One farm record on the phone, new screens beside the old ones, and how ten tasks fit together.
status: draft
share: true
updated: 2026-12-23
---

# Code design for Ignus's version

For the [4 January version](mvp-build-plan.md#ignuss-version-on-4-january). **A draft. The guided review on 23 December 2026 changed some of it.** The name and PIN become an [account with email](mvp-build-plan.md#sign-in), the Groups page goes away and its work moves to the herd page (to confirm), and animals get a breed or a mix. This page and the tasks are updated together once the next design round is settled. Screens follow the [MVP design](../../../design/mockups/2026-12-23-mvp-design/README.md). Rules without a decision use what that design does.

## Goal

- One phone holds 100 invented cattle in 6 groups and keeps every saved record through a closed app, airplane mode and an update (F1, F6).
- 0017 and 17 never mix (F2). A weight is saved once and a dose only after its own confirmation (F5).
- Finding a tag, opening an animal and saving a result feel immediate with 100 cattle and 1,000 events. Target: under 100 ms of work in the app for each, measured on a phone during the test.
- No server or live farm data (F1).
- Each person signs in on the phone, and every record carries their name (F10).
- Excel, Word and print show the same result (F9).

## Structure

Everything is under `stockman/lib/src`.

| Part | Responsibility | May use |
| --- | --- | --- |
| `farm/` | **New.** The farm's events, the rules, and what they add up to. No screens. | `journal.dart` |
| `app/` | **New.** The header, four pages, popups, sheets and every screen | `farm/` |
| `features/activities/journal.dart` | Reused unchanged as the file on the phone | |
| `output/` | **New.** Turns a session report into Excel, Word or a PDF page. No screens, no rules. | `farm/`, `workbook.dart` |
| `features/activities/workbook.dart` | Its Excel writer is split from its session rows, so both sessions can use it. Current output stays the same. | |
| `main.dart` | The Demo opens the new app. Development keeps the old one. | |
| `demo/demo_app.dart`, `demo/demo_data.dart` | Removed when the Demo switches. `demo_tools.dart` stays while old pages import it. | |

`farm/` never imports `app/`. Screens never write to the journal. The older pages and `ActivityBook` stay untouched for Development.

**Alternatives.** Extending `ActivityBook` was not enough. It holds sessions for one camp and knows no herd or groups. A database would search faster, but 100 cattle fit in memory, it adds a dependency and a schema, and the later sharing work may bring its own. The event list can be loaded into one then.

## Interfaces

`farm/farm_events.dart` holds `FarmEvent`, with `id` (UUID), `seq`, `type`, `at` (recorded, UTC), `on` (the day it happened), `by`, `farm` and `data`. Types for this version:

| Type | Data |
| --- | --- |
| `farm.created`, `camp.added` | id, name |
| `person.added`, `person.changed`, `person.removed` | person, name, PIN check value |
| `group.added`, `group.renamed`, `group.moved` | group, name or camp |
| `cattle.added` | animal ID, tag, colour, sex, breed, group or none |
| `cattle.grouped` | animals, group |
| `session.started` | session, groups, animals, jobs, bottle |
| `session.recorded`, `session.skipped` | session, animal, job, value or reason |
| `session.corrected` | the event it corrects, new value or none, reason |
| `session.finished`, `session.discarded` | session, reason for what was left |

`farm/farm_book.dart` is the only writer.

- `static Future<FarmBook> open(ActivityJournal journal)`
- `createFarm(name, farmerName, pin)`, `addPerson`, `changePerson`, `removePerson`, `bool signIn(personId, pin)`, `signOut()`, `Person? get me`. Only creating the farm works while nobody is signed in.
- `FarmState get state`, and it is a `Listenable` that reports after each saved event.
- One method per action: `addCamp`, `addGroup`, `renameGroup`, `moveGroup`, `addCattle(List<NewAnimal>)`, `groupCattle`, `startSession`, `record`, `skip`, `correct`, `finish`, `discard`. Each returns after the event is on the phone.
- Everyone signed in may do everything. Every action passes through one private check in `FarmBook` that someone is signed in. Profiles with their own rights can be added there later.
- A broken rule throws `FarmRule(message)` and saves nothing. A failed write throws `NotSaved`.
- One user action is one journal line, also for many animals. It is saved whole or not at all.

`farm/farm_state.dart` answers questions only: `cattle`, `animal(id)`, `find(text)`, `groups`, `inGroup(id)`, `ungrouped`, `campOf(animal)`, `history(animal)`, `openSessions`, `session(id)`, `result(session, animal, job)`, `left(session)`.

`farm/session_report.dart` has `SessionReport.of(FarmState, sessionId)`: title, date, groups, camps, people, bottles, one row per animal, jobs, skips and corrections. It is the only source for all three outputs.

`output/` has `sessionExcel(report)`, `sessionWord(report)` and `sessionPdf(report)`, each returning bytes, and `app/session_files.dart` has `SessionFiles(report)`, the buttons that make, save and print them.

`farm/sample_farm.dart` has `seedSampleFarm(FarmBook)`, which writes the invented herd once, after the farm is made.

`app/farm_look.dart` holds the theme, sizes and `EarTag`. `app/farm_parts.dart` has `FarmHeader`, `showCard`, `showChoice`, `ReasonPicker` and `NumberPad`. `app/farm_app.dart` has `FarmApp(book)` and one file per page: `farm_page.dart`, `work_page.dart`, `herd_page.dart`, `groups_page.dart`. Each page takes the `FarmBook`. Task 2 gives every page a plain first version, and later tasks fill in their own page.

`features/activities/workbook.dart` offers `Uint8List workbookOf(List<List<Object>> rows)`.

## Data

The truth is one file, only added to, in the app's private storage under `stockman-farm-v1`. The state is rebuilt from it when the app opens.

- **Weights are whole grams.** Tags are text. A repeated tag is allowed only after a warning, because each animal has its own ID.
- **A camp belongs to the group,** never to the animal. History works out the group and camp of that day.
- **A correction points to the old event.** Both stay.
- **Unknown event types stop the app with a clear message** instead of being ignored.
- Every event already carries what sharing needs: a permanent ID, person, time and farm. Order between two phones is not solved here.

- **A PIN is kept as a random salt and a PBKDF2 value,** never as typed. Four digits can still be guessed by someone who gets into the phone's files. This is a sign-in for invented data, not protection for a real farm.
- **The last person can't be removed.** Anyone signed in can set a new PIN for someone else. If nobody remembers a PIN, start a new farm in this version.
- **A removed person's name stays** on what they recorded.
- **A session belongs to the farm, not to one sign-in.** If someone else signs in, they can carry on, and each result keeps its own recorder.

No server or schema change. `stockman/pubspec.yaml` and `stockman/pubspec.lock` gain three packages:

| Package | Why | Version |
| --- | --- | --- |
| `pdf` | Draws the printed page | 3.12.0 |
| `printing` | Opens the phone's own print window | 5.14.3, because later ones need a newer Flutter than 3.32.8 |
| `crypto` | PBKDF2 for the PIN. Already used indirectly. | The locked 3.0.6 |

Word needs no package. It is a zip of XML like the Excel file, made with `archive`. These versions fit the published limits, but a build with them has not been tried. The first task that adds them builds the Android app before going on. The app's own version becomes `1.0.0+4`, because a phone refuses a lower number. Records of the old Demo are not read. They are invented and stay in their own folder.

**Going back** means installing the older file, which Android allows only after removing the app. Invented records are lost then.

## Efficiency

| Path | Limit | How |
| --- | --- | --- |
| Open the app | 1 second for 1,000 events | One read, one pass |
| Search a tag | 100 ms for 100 cattle | In memory, exact match first |
| Save a result | One added line | Update only what the event touches. No full rebuild. |
| Session table | Smooth with 100 cattle and 5 jobs | Build only visible rows |

A computer test guards the first two with 1,000 events. The phone gives the real answer.

## Reliability

| Moment | Behaviour | Proof |
| --- | --- | --- |
| App stops during a save | The unfinished line is dropped and earlier records stay | Existing journal tests, plus one with farm events |
| Save fails | The typed value stays, the screen says it was not saved | Widget test |
| Two fast taps on Save | One weight. The dose button never appears under the finger. | Widget test at 320, 360, 390 and 412 px, and text at 1.3 times |
| Dose | Opens its own sheet with tag, product and batch | Widget test |
| Unusual weight | More than 12% from the last weight must be typed again. This limit is an example from the design. | Model and widget tests |
| Finish with work left | Shows the number, asks one reason and skips the rest | Model and widget tests |
| An action while nobody is signed in | Refused by the farm record | Model test |
| Three wrong PINs | Wait 30 seconds | Widget test |
| The app comes back after closing | Asks who is there. The open session is still in place. | Widget test |
| No printer, or printing cancelled | Says so. The session stays finished. | Widget test, and on a phone |
| Same tag again | Warns, then needs a deliberate choice | Model and widget tests |
| Damaged full line | Stops with a message. Nothing is overwritten. | Model test |
| Real keypad, file window, update, airplane mode | | Only on a phone, in the test |

## Gaps

| Gap | Task | Check |
| --- | --- | --- |
| No single record of herd, groups, people and work | [Farm record](../../../../tasks/2026-12-23-farm-record.md) | F6 |
| Old look, five tabs | [Look and pages](../../../../tasks/2026-12-23-look-and-pages.md) | F8 |
| Demo users have no PIN | [Sign-in and people](../../../../tasks/2026-12-23-sign-in-and-people.md) | F10 |
| Herd is shown per camp and needs the server | [Herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md) | F2 |
| Groups cannot move | [Groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md) | F3 |
| A session covers one camp | [A session](../../../../tasks/2026-12-23-group-session.md) | F5 |
| Excel only, no Word or print | [Excel, Word and print](../../../../tasks/2026-12-23-session-files.md) | F9 |
| No quick adding or first sorting | [Add by tag](../../../../tasks/2026-12-23-add-by-tag.md) | F4 |
| No finishing with work left | [Correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) | F7 |
| The Demo opens the old app, and no file for sharing was tried | [The app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md) | F1 |
