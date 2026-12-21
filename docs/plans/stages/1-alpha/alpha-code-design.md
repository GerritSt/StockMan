---
title: Stage 1 · Alpha code design
summary: How the animal page is built so that a repeated tap can never record a dose.
status: draft
share: true
updated: 2026-12-22
---

# Alpha code design

**For Gerrit's approval, with the [task plan](build-list.md).** Read against the app at [cf6632b](https://github.com/GerritSt/StockMan/tree/cf6632b). The screens are in the [design](../../../design/brief.md#recording-screens-agreed).

## Goal

One animal page where nothing is recorded without its own deliberate tap.

- Two taps at any Save position record one result and no dose (A3, A4), at 320, 360, 390 and 412 pixels wide and with text enlarged 1.3 times.
- A saved result survives closing the app with no signal (A5).
- Both rehearsal workbooks match the known answers (A8).

## Structure

Work stays in `stockman/lib/src/features/activities`.

| Part | Change |
| --- | --- |
| `animal_page.dart` | **New.** The page for one animal and one card per job. Moved out of `session_view.dart` and rewritten. |
| `session_view.dart` | Keeps the cattle list, progress, export and finish. Opens the new page. |
| `activity_book.dart` | Gains one function that writes a weight as text. Nothing else changes. |
| `journal.dart`, `workbook.dart`, `setup.dart` | No change. |

The page depends on the book. The book never depends on a screen.

**Simpler alternative.** Only stop the jump to the next job in the current page. That repairs A4 but still shows one form at a time, so the page would be rewritten soon after for the agreed screens.

## Interfaces

- `AnimalPage({required ActivityBook book, required FieldSession session, required Cattle animal})` replaces the private page. It returns to the list and gives nothing back.
- `String weightText(int grams)` returns `348.5 kg`. Save, the saved result and the history all use it, so the button cannot show a different weight from the record.
- `ActivityBook.record`, `Activity.parse` and `FieldSession.result` keep their present form. The page uses `parse` to decide whether Save is enabled.

**On the page.** Each job has its own draft: typed value, skip reason, correction reason and error. A draft belongs to one animal and one job and is dropped when the page closes. The dose has no draft. It has a closed and an open state.

## Data

No change to saved records, so no migration and nothing to roll back. Sessions already on a phone still open. The phone's journal stays the only copy. No new dependency.

## Efficiency

Alpha has no speed target. Two limits keep the page light:

- Opening an animal reads nothing from the file.
- One save adds one line to the journal.

Testers note the time per animal in the rehearsal.

## Reliability

| Moment | Behaviour | Proof |
| --- | --- | --- |
| Second tap on Save | The saved card keeps its place and height, so the tap lands on the result. All buttons are off while saving. | Widget test at four widths |
| Second tap on Open vaccination | The product, batch and tag appear where the button was. Confirm sits below them. | Widget test |
| Leaving with something typed | Back and Next animal ask first. | Widget test |
| Invalid weight | The reading disappears and Save is off. | Widget test |
| Save fails | The entry stays. The page says the save could not be confirmed and asks for a reopen before trying again. | Widget test |
| App closed halfway | Existing journal recovery applies. | Existing test, new restart test |

**One compromise.** The design says **Not saved** after a failure. The phone cannot always tell whether the last line was written, so Alpha keeps the more careful message it already has.

## Gaps

| Gap | Task | Check |
| --- | --- | --- |
| The next form opens by itself and a second tap records a dose | [Animal page](../../../../tasks/2026-12-22-animal-page.md) | A4 |
| Save does not show the weight | [Exact weight on Save](../../../../tasks/2026-12-21-weight-confirmation.md) | A3 |
| The two rehearsal workbooks are not tested after a restart | [Restart and export test](../../../../tasks/2026-12-21-restart-export-proof.md) | A8 |

The animal page goes first, then the weight. The restart and export test can run beside them.
