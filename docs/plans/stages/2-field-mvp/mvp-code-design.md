---
title: Stage 2 · Code design for Ignus's version
summary: One farm record on the phone, shared between two phones, new screens beside the old ones, and how seventeen tasks fit together.
status: draft
share: true
updated: 2026-12-24
---

# Code design for Ignus's version

For the [4 January version](mvp-build-plan.md#ignuss-version-on-4-january). **Waiting for Gerrit's "Build it".** It is the first part of [how StockMan is built and what it keeps](../../../architecture/farm-record.md), which explains the layers, the records and how sharing fits later. Read that first. The screens are in [design round 17](../../../design/mockups/2026-12-24-fourth-review/README.md), which Gerrit accepted as the final design for this version on 24 December 2026. The screens for profiles, joining and two phones are in [round 18](../../../design/mockups/2026-12-24-profiles-and-joining/README.md), which he reviewed the same day. How two phones share a farm is in [its own design](../../../architecture/sharing.md), and how several agents build at once in [building together](mvp-build-together.md).

## Goal

- One phone holds 100 invented cattle in 6 groups and keeps every saved record through a closed app, airplane mode and an update (F1, F6).
- 0017 and 17 never mix (F2). A weight is saved once and a dose only after its own confirmation (F5).
- Finding a tag, opening an animal and saving a result feel immediate with 100 cattle and 1,000 events. Target: under 100 ms of work in the app for each, measured on a phone during the test.
- A farm stays on its phone until someone is invited (F1). Then its records go online, only for the people on that farm (F12).
- Two phones on one farm end the same after hours without signal (F11), and ask when they disagree (F14).
- A person signs in once with email and password and can then work without signal. Every record carries that person (F10).
- Excel, Word and print show the same result (F9).

## Structure

Everything is under `stockman/lib/src`.

| Part | Responsibility | May use |
| --- | --- | --- |
| `farm/` | **New.** The farm's records, the rules, the checks and what they add up to. No screens, files or internet. | |
| `store/` | **New.** Keeps the records and photos on the phone, one folder for each farm | `farm/`, `journal.dart` |
| `account/` | **New.** Register, sign in, stay signed in, sign out, through Supabase | `supabase_flutter` |
| `sharing/` | **New.** Sends and fetches the records of a shared farm | `farm/`, `store/`, `supabase_flutter` |
| `supabase/`, beside `stockman/` | **New.** The online service: tables, functions and their checks | |
| `output/` | **New.** Turns a session report into Excel, Word or a PDF page | `farm/`, `workbook.dart` |
| `app/` | **New.** The header, the pages Farm, Work and Herd, popups, sheets and every screen. Its start-up file connects the parts. | All of the above |
| `features/activities/journal.dart` | Reused unchanged as the file on the phone | |
| `features/activities/workbook.dart` | Its Excel writer is split from its session rows, so both sessions can use it. Current output stays the same. | |
| `main.dart` | The Demo opens the new app. Development keeps the old one. | |
| `docs/development/phone.md` | Says how the file for the phone is made and updated. | |
| `demo/demo_app.dart`, `demo/demo_data.dart` | Removed when the Demo switches. `demo_tools.dart` stays while old pages import it. | |

`farm/` imports none of the others. It names what it needs as interfaces, and `store/` provides them. Screens never write to the journal. The older pages and `ActivityBook` stay untouched for Development.

**Alternatives.** Extending `ActivityBook` was not enough. It holds sessions for one camp and knows no herd or groups. A database would search faster, but 100 cattle fit in memory, it adds a dependency and a schema, and the later sharing work may bring its own. The event list can be loaded into one then.

## Interfaces

`farm/farm_events.dart` holds `FarmEvent` with `v` (version of its kind), `id` (UUID), `farm`, `person`, `device`, `n` (number on this phone), `seen` (for each phone, the last number this phone already had), `on` (the day it happened), `at` (saved, UTC), `type` and `data`. Kinds for this version:

| Kind | Data |
| --- | --- |
| `farm.created`, `farm.renamed` | name, sample or not |
| `farm.colour-added` | a tag colour from the app's fixed list. Yellow, blue and green are there from the start. |
| `person.added`, `person.changed` | name, photo file. Never the email or password. The profile comes from the service, not from a record. |
| `camp.added` | camp, name |
| `group.added`, `group.renamed`, `group.moved`, `group.removed` | group, name or camp. Only an empty group can be removed. |
| `cattle.added` | for each animal: ID, tag, tag colour, kind, breed or none, group or none |
| `cattle.undone` | animals just added, only while nothing is recorded for them |
| `cattle.breed-added` | animal, breed. Only where it was unknown. |
| `cattle.grouped` | animals, group |
| `cattle.same`, `cattle.retagged` | two animals that are one, or an animal with another tag or none for now. Only after a question about one tag on two animals. |
| `question.answered` | the two records, and the one that counts. The first answer counts. |
| `product.saved` | product, version, name, use, dose on the label (ml, and for how many kg or for each animal), youngest age, days no slaughter |
| `session.started` | session, groups, animals, jobs, bottles |
| `session.animal-added` | session, animal |
| `session.recorded`, `session.skipped` | session, animal, job, value or reason. A dose carries a copy of product, batch, expiry and label dose. |
| `session.corrected` | the record it corrects, new value or none, reason |
| `person.joined`, `person.profile-changed`, `person.removed` | person, profile. Written after the service agreed, for the history and the first page. The service itself decides who may do what. |
| `session.asked`, `session.ask-ended`, `session.given` | session, person. Taking over. Only the person who has the session records in it. |
| `session.finished`, `session.discarded` | session, reason for what was left |

`farm/farm_store.dart` names the storage: `Future<List<FarmEvent>> read()`, `Future<void> add(FarmEvent)`, `Future<String> addPhoto(bytes)`. `store/phone_store.dart` implements it on `PhoneJournal`. A database can replace it later without touching another file.

`farm/farm_book.dart` is the only writer.

- `static Future<FarmBook> open(FarmStore store, {required String person, required String device})`
- `FarmState get state`, and it is a `Listenable` that reports after each saved event.
- One method per action: `addCamp`, `addGroup`, `renameGroup`, `moveGroup`, `removeGroup`, `addColour`, `addCattle(List<NewAnimal>)`, `undoCattle`, `addBreed`, `groupCattle`, `saveProduct`, `startSession`, `addToSession`, `record`, `skip`, `correct`, `finish`, `discard`, `answer`, `retag`, `askSession`, `stopAsking`, `giveSession`. Each returns after the event is on the phone.
- Every action passes one private `_may(person, action)`, which asks `may(profile, action)` in `farm/profile.dart`. That holds the [profiles table](../../../architecture/sharing.md#profiles) and is the only place for it. Screens ask it what to show. On a farm that is not shared, the person is the farmer.
- `receive(List<Received>)` takes records from another phone, each with the number of the service. With nothing unsent they are added to the state. Otherwise the state is built again.
- A broken rule throws `FarmRule(message)` and saves nothing. A failed write throws `NotSaved`.
- One user action is one line, also for many animals. It is saved whole or not at all.

`farm/checks.dart` has `List<Check> checksFor(FarmState, Draft)`. A `Check` has a short text, a reason, and whether the value must be typed again. In this version:

| Check | Rule |
| --- | --- |
| Unusual weight | Too far from what is expected, by the limits below. Without an earlier weight there is no check. |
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

Gerrit agreed in round 14 to typing a weight twice above 12%, and on 24 December 2026 to the wider limits after 30, 60 and 120 days. The column for fewer than ten animals is our addition. The limits come from [a trial on invented growing cattle](../../../research/weight-estimates.md#a-simple-rule-for-the-first-version), where they would stop about 3 correct weights in 100, and are not tested on a farm. The last row was not in the trial. It only catches a gross slip, such as an extra digit. The limits stand together in one place in the code, so they are easy to adjust.

A check never saves, changes or blocks. A dose far from the label belongs to treating a sick animal, which comes later. **Refusing a tag that is already in the herd is a rule,** so it lives in `farm_book.dart`.

`farm/breed.dart` has `Breed`: parts with a breed or "not known" and a share as two whole numbers that add up to exactly one, or "not sure" without shares. It gives the short name for lists and Excel, and `Breed.ofCalf(mother, father)`. If a parent has no shares, that half is "not known". The calf rule is used later and tested now, because it decides how shares are kept.

`account/account.dart` has `register`, `signIn`, `signOut`, and `Stream<Account?>`. `Account` has only an ID and an email. `app/start.dart` chooses what opens: register, the first minutes, or the farm.

`farm/farm_state.dart` answers questions only: `cattle`, `animal(id)`, `find(text)`, `groups`, `inGroup(id)`, `ungrouped`, `campOf(animal)`, `history(animal)`, `products`, `openSessions`, `session(id)`, `result(session, animal, job)`, `left(session)`, `colours`, `noSlaughterUntil(animal)`, and `records` in their order for the checks and questions.

`farm/questions.dart` finds the three [disagreements](../../../architecture/sharing.md#when-two-phones-disagree) from `seen`, with `List<Question> openQuestions(FarmState)`. A `Question` has its kind, the two records, and the answers to choose from. `FarmBook.answer(question, choice)` saves the answer. `FarmState` applies the first one.

`store/shared_store.dart` keeps the second file, with what came from the service and its numbers. `sharing/farm_service.dart` is the interface for the nine online functions, with one version for Supabase and one for tests. `sharing/farm_sharing.dart` has `FarmSharing(book, service, stores)` with `share()`, `join(code)`, `syncNow()`, and a `Listenable` state: waiting, last contact, removed. It decides when to send and fetch.

`farm/session_report.dart` has `SessionReport`, plain data that a test can fill by hand, and `SessionReport.of(FarmState, sessionId)`: title, date, groups, camps, people, bottles, one row per animal, jobs, skips and corrections. It is the only source for all three outputs.

`output/` has `sessionExcel(report)`, `sessionWord(report)` and `sessionPdf(report)`, each returning bytes, and `app/session_files.dart` has `SessionFiles(report)`, the buttons that make, save and print them.

`farm/sample_farm.dart` has `seedSampleFarm(FarmBook)`, which writes the invented herd once, into a farm marked as sample. Starting with own cattle opens a second, empty farm.

`app/farm_look.dart` holds the theme, sizes and `EarTag`. `app/farm_parts.dart` has `FarmHeader`, `showCard`, `showChoice`, `ReasonPicker` and `NumberPad`. `app/farm_app.dart` has `FarmApp(book)` and one file per page: `farm_page.dart`, `work_page.dart`, `herd_page.dart`. A group opens from the farm page in `group_page.dart`, and groups and camps are made under the three dots on the herd page. The other screens are `animal_card.dart`, `session_setup.dart`, `products.dart`, `session_page.dart`, `record_popup.dart`, `session_finish.dart`, `add_cattle.dart`, `breed_sheet.dart`, `sort_cattle.dart`, `account_pages.dart`, `first_minutes.dart` and `profile_page.dart`. The first task makes every file with a plain page. Later tasks only fill their own.

### One way in to each screen

`app/farm_scope.dart` has `FarmScope.of(context)` with `book`, `sharing` and `account`. No screen gets them in another way. A screen opens another one only through the function below. So a screen can be built before the one it opens.

| File | Way in |
| --- | --- |
| `start.dart` | `StartPage()`, the first thing the app shows |
| `account_pages.dart`, `first_minutes.dart` | `AccountPages()`, `FirstMinutes()` |
| `profile_page.dart`, `people_page.dart` | `openProfile(context)`, `openPeople(context)` |
| `join_farm.dart` | `openJoinFarm(context)` |
| `animal_card.dart` | `openAnimal(context, animalId)` |
| `group_page.dart` | `openGroup(context, groupId)`, `openNewGroup(context)`, `openNewCamp(context)` |
| `add_cattle.dart` | `openAddCattle(context, {groupId})`, `Future<String?> openUnknownTag(context, tag, sessionId)` |
| `sort_cattle.dart` | `openSortCattle(context)` |
| `breed_sheet.dart` | `Future<Breed?> pickBreed(context)` |
| `session_setup.dart` | `openNewSession(context)` |
| `products.dart` | `Future<Bottle?> pickBottle(context, use)` |
| `session_page.dart` | `openSession(context, sessionId)` |
| `record_popup.dart` | `openRecord(context, sessionId, animalId)`, also to skip and correct |
| `session_finish.dart` | `openFinish(context, sessionId)` |
| `session_files.dart` | `SessionFiles(report)`, shown on the page |
| `signal_sign.dart` | `SignalSign()`, shown in the header |
| `what_changed.dart` | `WhatChanged()`, shown on Farm and Work, empty when nothing changed |
| `question_card.dart` | `QuestionCards()`, shown on Farm and Work, and `openFirstTag(context, animalId)` |
| `take_over.dart` | `TakeOverBar(sessionId)`, shown on a session someone else records |

`features/activities/workbook.dart` offers `Uint8List workbookOf(List<List<Object>> rows)`.

## Data

The truth is one file, only added to, in the app's private storage under `stockman-farm-v1`. The state is rebuilt from it when the app opens.

- **Weights are whole grams.** Tags are text. A tag already in the herd is refused. Each animal has its own ID, so a new tag later keeps its history.
- **A camp belongs to the group,** never to the animal. History works out the group and camp of that day.
- **A correction points to the old event.** Both stay.
- **Unknown event types stop the app with a clear message** instead of being ignored.
- **The order** is the service's numbers first, then what this phone has not sent. Phone clocks are never used for it.

- **An account can hold more than one farm,** and later a farm more than one account. `store/` keeps a small list on the phone of which account opens which farm.
- **Signing out leaves the farm on the phone.** Another account on that phone doesn't see it.
- **The last signed-in person can open the app without signal,** also when the sign-in has expired. The app then works as usual, because nothing needs the service.
- **Android's automatic copy is off** for the Demo, in `stockman/android/app/src/demo/AndroidManifest.xml`. A copy restored on another phone would carry the same device ID, as if it were one phone.

The older app's online tables are not touched. The service runs in a new [project](mvp-build-plan.md#sign-in) and gets one migration, `supabase/migrations/20261228000000_shared_farm.sql`. Gerrit puts it there himself with a short guide. Its address and public key stand in the ignored `stockman/.env` on the laptop and are given while building, with `--dart-define-from-file=.env`. The app reads them with `String.fromEnvironment`. The Demo file never contains `.env` itself, which GitHub already checks. `stockman/pubspec.yaml` and `stockman/pubspec.lock` gain two packages:

| Package | Why | Version |
| --- | --- | --- |
| `pdf` | Draws the printed page | 3.12.0 |
| `printing` | Opens the phone's own print window | 5.14.3, because later ones need a newer Flutter than 3.32.8 |

Word needs no package. It is a zip of XML like the Excel file, made with `archive`. These versions fit the published limits, but a build with them has not been tried. The first task adds them, and GitHub builds the Android app right after it. That must succeed before any screen uses them. The app's own version becomes `1.0.0+4`, because a phone refuses a lower number. Records of the old Demo are not read. They are invented and stay in their own folder.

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
| Unusual weight | A weight beyond the limit under [Interfaces](#interfaces) must be typed again | Model and widget tests |
| Finish with work left | Shows the number, asks one reason and skips the rest | Model and widget tests |
| Two phones send at once, or a reply is lost | Every record once, in one order | Service checks in PostgreSQL, and the sharing test |
| Someone from another farm, or removed | Refused by the service. The phone closes that farm. | Service checks in PostgreSQL, and widget test |
| Two phones disagree | Both records stay and both people are asked | Model test, and on two phones |
| The service is down or paused | Work goes on. The small cloud shows how many records wait. | Widget test |
| Registering or signing in without signal | Says that this step needs it. What was typed stays. | Widget test |
| Opening later without signal, or with an expired sign-in | Opens the farm and any open session | Widget test, and on a phone |
| A record from a newer version of the app | Stops with a message to update. Nothing is overwritten. | Model test |
| No printer, or printing cancelled | Says so. The session stays finished. | Widget test, and on a phone |
| Same tag again | Refused, and what was typed stays. A similar tag, such as 17 beside 0017, only warns. | Model and widget tests |
| Damaged full line | Stops with a message. Nothing is overwritten. | Model test |
| Real keypad, file window, update, airplane mode | | Only on a phone, in the test |

## Gaps

| Gap | Task | Check |
| --- | --- | --- |
| Names and files are not agreed in code | [Frame](../../../../tasks/2026-12-24-farm-frame.md) | F6 |
| No single record of herd, groups, people and work | [Farm record](../../../../tasks/2026-12-23-farm-record.md) | F6 |
| No checks across the herd, questions or session report | [Checks and report](../../../../tasks/2026-12-24-farm-answers.md) | F5 |
| Old look, five tabs | [Look and pages](../../../../tasks/2026-12-23-look-and-pages.md) | F8 |
| The Demo has no account, and the older login leads to the online farm tables | [Account and start](../../../../tasks/2026-12-23-sign-in-and-people.md) | F10 |
| Herd is shown per camp and needs the server | [Herd and animal](../../../../tasks/2026-12-23-herd-and-animal.md) | F2 |
| Groups cannot move | [Groups and camps](../../../../tasks/2026-12-23-groups-and-camps.md) | F3 |
| No quick adding or first sorting | [Add by tag](../../../../tasks/2026-12-23-add-by-tag.md) | F4 |
| A session covers one camp | [A session](../../../../tasks/2026-12-23-group-session.md) | F5 |
| Excel only, no Word or print | [Excel, Word and print](../../../../tasks/2026-12-23-session-files.md) | F9 |
| No finishing with work left | [Correct and finish](../../../../tasks/2026-12-23-correct-and-finish.md) | F7 |
| Nothing keeps a farm online for several people | [Farm service](../../../../tasks/2026-12-24-farm-service.md) | F12 |
| Records never leave the phone | [Share between phones](../../../../tasks/2026-12-24-share-between-phones.md) | F11 |
| No invitations, everyone sees the same pages | [Profiles and joining](../../../../tasks/2026-12-24-profiles-and-joining.md) | F13 |
| Nobody sees what the other did | [Two phones disagree](../../../../tasks/2026-12-24-two-phones-one-herd.md) | F14 |
| A session belongs to one phone for good | [Take over a session](../../../../tasks/2026-12-24-take-over.md) | F15 |
| The Demo opens the old app, and no file for sharing was tried | [The app for Ignus](../../../../tasks/2026-12-23-app-for-ignus.md) | F1 |
