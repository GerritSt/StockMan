---
title: Show the exact weight and tag on Save
status: done
done: 2026-12-22
phase: Build
who: Unclaimed
estimate: 1
actual: 0.1
order: 2
created: 2026-12-21
from: Alpha session design review, 21 December 2026
branch: feature/team-weight-confirmation
story: P2
design: docs/design/brief.md
outcome: Read the exact kg and full tag on the button before saving once.
contract: Provide weightText from the Alpha code design. Keep ActivityBook.record, Activity.parse and the journal format unchanged.
acceptance: Save 348.5 kg for 0017 appears for 348,5 and 348.5. Blank, zero and invalid input remove it and disable Save. The saved result and history show the same text. Two quick taps record one weight.
depends: 2026-12-22-animal-page
owns: stockman/lib/src/features/activities/animal_page.dart stockman/lib/src/features/activities/activity_book.dart stockman/test/weight_confirmation_test.dart stockman/test/widget_test.dart
---

Follow the [code design](../docs/plans/stages/1-alpha/alpha-code-design.md) and the [agreed screens](../docs/design/brief.md#recording-screens-agreed).

While a valid weight is typed, the button reads **Save 348.5 kg for 0017**. Reuse the existing parser to check the input, and one shared function to write the weight as text. Anything invalid removes the reading at once, so an old value can never be saved.

Check 0017 beside 17, a decimal comma and point, up to three decimals, a corrected weight and a narrow phone with enlarged text. Update the button text in the existing [phone test](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/widget_test.dart).

**Outside this task.** Warnings for unusual weights and any change to saved records.

Understanding: alpha-builder-4d1b1e8c. The recorder must read the exact kg and tag that will be stored before saving. `weightText` in the book writes every weight, so the button and the record cannot differ. Parsing and saved records stay as they are.

Evidence: The full Flutter suite passes, 60 tests. The new tests cover comma, point, leading and trailing zeros, three decimals, 0017 and 17, six invalid entries after a valid one, two quick taps, a correction and its history, on a 320 pixel phone with 1.3 times text. A whole weight now reads 312 kg instead of 312.0 kg everywhere in the app. Analysis of the changed files is clean. Not covered: a real phone and its keypad.

Next: All three Alpha tasks are built. A chat that built none of them starts the test phase.
