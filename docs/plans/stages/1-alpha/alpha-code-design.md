---
title: Stage 1 · Alpha code design
summary: How the agreed look and screens are built while a repeated tap can still never record a dose.
status: draft
share: true
updated: 2026-12-22
---

# Alpha code design

The [first version](https://github.com/GerritSt/StockMan/blob/b45d113/docs/plans/stages/1-alpha/alpha-code-design.md) covered the animal page and is built. On 22 December 2026 Gerrit saw that the app did not look like the agreed design and said yes to building the look and the missing screens before the phone test. This version covers that work. The [design study](../../../design/mockups/alpha-session.html) shows every screen. The [build list](build-list.md) names what still waits.

## Goal

The app looks and reads like the study, and keeps what the first version proved.

- Each Activities screen matches the study side by side at 360 pixels: colours, header, ear tag, cards, buttons and words.
- Two taps at any Save, Start or Finish position record one result, no dose and no finished session (A3, A4), at 320, 360, 390 and 412 pixels and with text enlarged 1.3 times.
- Sessions saved by an earlier Demo open unchanged (A5). Both rehearsal workbooks still match the known answers (A8).

## Structure

Work stays in `stockman/lib/src/features/activities` unless a path is given.

| Part | Change |
| --- | --- |
| `look.dart` | **New.** Colours, theme, StockMan header, ear tag, job marks, cards and note boxes. Knows cattle and results, never the journal. |
| `animal_page.dart` | New look. Correct, Skip and Do now follow the study, inside the job's own card. |
| `session_view.dart` | The cattle list: marks for every job, outstanding first, then skipped, then finished. |
| `session_review.dart` | **New.** Review, finish, then export. Takes finish and export over from the list. |
| `setup.dart` | Three steps: plan, choose cattle, check the list with the bottle read back. |
| `cattle_register.dart`, `Pages/Activities/activities_page.dart`, `Pages/main_page.dart` | Use the look. One StockMan header above every tab. |
| `activity_book.dart` | A new session also keeps each animal's sex and breed. Nothing else changes. |
| `journal.dart`, `workbook.dart` | No change. |

Screens depend on `look.dart` and the book. Neither depends on a screen.

**Differences from the study, on purpose.** The study opens a dose, a correction and a skip as separate screens and blocks taps for a moment. The app opens them inside the job's card, because the position of the buttons then prevents the second tap and no timer is needed. The app also keeps a free reason beside the listed ones, animal history and the bottom tabs. It has no expiry date, print, Word, session editing or Home, which wait.

**Simpler alternative.** Only change the colours. That leaves the missing screens Gerrit asked for.

## Interfaces

- `herdbookTheme()` returns the theme for every Activities route.
- `StockHeader({String note, Widget? action})` is the deep green bar. `MainPage` shows it for all tabs. `ActivitiesPage(header: false)` leaves it out there.
- `TagBadge(Cattle animal)` shows the full tag in its colour. `animalTitle(Cattle)` returns `Blue · Bonsmara cow`. `animalDetail` keeps the group and ID.
- `JobMarks({FieldSession session, Cattle animal})` writes one line per job with its mark and words.
- `SessionReview({ActivityBook book, FieldSession session})` replaces the export and finish part of the list.
- `sessionOrder(Iterable<Activity>)` returns Weigh, Check ear tags, custom activities, Vaccinate.
- `ActivityBook.record`, `start`, `finish` and `AnimalPage` keep their parameters.

## Data

The journal on the phone stays the only copy. The start line of a new session gains `sex` and `breed` for each animal, because the design names the animal by them and a session must never look them up again later. The reader already accepts both, and lines without them still open and show colour, group and ID. No migration. The workbook does not change.

The version in `stockman/pubspec.yaml` becomes `1.0.0+3`. The superseded test build was number 2, and a phone refuses a lower number. No new dependency.

## Efficiency

Alpha has no speed target. The list builds only the rows on screen. Opening an animal reads nothing from the file. One save adds one line.

## Reliability

| Moment | Behaviour | Proof |
| --- | --- | --- |
| Second tap on Save | The saved card keeps its place and height. Buttons are off while saving. | Widget test at four widths |
| Second tap on Open for a dose | Open sits in the card's heading. Product, batch and Confirm appear below it. | Widget test at four widths |
| Keypad closes inside the full app | The page keeps its scroll range by measuring its own space, also under the header and tabs. | Widget test inside an outer screen |
| Second tap on Finish session | The confirmation puts Keep open under the finger. | Widget test |
| Second tap on Review cattle | The check step puts Edit list under the finger. | Widget test |
| Wrong bottle | Start stays off until the operator ticks that the bottle was compared. A changed product or batch clears the tick. | Widget test |
| Leaving with something typed | Asks first. | Existing test |
| Save, start or finish fails | The entry or plan stays and the careful message shows. | Widget test |
| Export cancelled or failed | Says so, and that the results are still on the phone. | Widget test |

## Gaps

| Gap | Task | Check |
| --- | --- | --- |
| The app has its own colours, no StockMan header and no ear tags. Correct does not show old and new or offer reasons. | [Agreed look and animal page](../../../../tasks/2026-12-22-agreed-look.md) | A3 |
| The list has no marks and mixes skipped with finished. Finish hides under export. | [Cattle list and finish](../../../../tasks/2026-12-22-cattle-list-finish.md) | A6 |
| Setup is one long page. The bottle is never read back and the order follows the taps. | [Three setup steps](../../../../tasks/2026-12-22-three-step-setup.md) | A1 |

They run in this order, because each one uses the one before.
