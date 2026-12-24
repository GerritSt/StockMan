---
title: Give Activities the agreed look and clearer corrections
status: done
done: 2026-12-22
phase: Build
who: Unclaimed
estimate: 2
actual: 0.2
review: 0.2
order: 1
created: 2026-12-22
from: Gerrit asked for the agreed look before the phone test on 22 December 2026
branch: feature/team-agreed-look
story: P2
design: docs/design/brief.md
outcome: Open an animal and see the design that was agreed, with its ear tag, a large weight and the old value beside a correction.
contract: Provide look.dart from the Alpha code design and restyle AnimalPage. Keep record, the journal reader and the workbook unchanged.
acceptance: The animal page matches the study at 360 pixels. Repeated taps still record one weight and no dose at four widths, also with enlarged text and inside the full app. Older sessions open unchanged.
depends: none
owns: stockman/lib/src/features/activities/look.dart stockman/lib/src/features/activities/animal_page.dart stockman/lib/src/features/activities/activity_book.dart stockman/lib/src/Pages/Activities/activities_page.dart stockman/lib/src/Pages/main_page.dart stockman/test/animal_page_test.dart stockman/test/weight_confirmation_test.dart stockman/test/widget_test.dart stockman/test/activity_book_test.dart stockman/test/demo_test.dart
---

Follow the [code design](../docs/plans/stages/1-alpha/alpha-code-design.md) and the [study](../docs/design/mockups/alpha-session.html).

- Colours, StockMan header, ear tag, cards and pill buttons as in the study.
- The weight box is white, with the number large and centred.
- **Correct** shows the saved value, takes the new one and asks why. The saved card then shows both. **Not done at all** turns a result into a skip.
- **Do now** records a skipped job.
- Skip offers Needs review, Animal absent and a reason of your own.

Understanding: The farmer must recognise the design that was agreed, and still never record a dose by tapping twice. New colours and words must not move a button under a finger. The proof is the same repeated taps, now inside the header and tabs of the full app, and a side-by-side look at the study.

Evidence: The animal page, header and activities page match the study at 360 pixels with real letter widths. Repeated taps record one weight and one deliberate dose at 320, 360, 390 and 412 pixels, normal and 1.3 times text. The earlier protection against a closing keypad did not work inside the full app, because the app around the page takes the keypad height away first. The page now measures its own room, and the test runs inside an outer screen. Removing the kept card height, the kept room or the resting dose makes tests fail. A list saved without sex and breed opens and takes a result. Not covered: a real phone, its keypad and gloves.

The dose, correction and skip open inside their card. The study shows them as separate screens.

Next: Mark every job in the cattle list and lead with Finish.
