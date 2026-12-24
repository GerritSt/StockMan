---
title: Give the app its new look and three pages
status: done
done: 2026-12-24
actual: 0.7
phase: Build
who: Unclaimed
estimate: 5
order: 5
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-look-and-pages
story: P1
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The app opens with the simple header and the Farm, Work and Herd pages.
contract: Fill the shared parts in screens/look: theme, ear tag, header, popup, number pad and choices. Later screens are made from these parts.
acceptance: Header, bottom pages, list, popup and sheet match the design side by side at 360 pixels, and stay usable at 320 pixels with text enlarged 1.3 times. The number pad keeps every tap, also right after Add or Save.
depends: 2026-12-24-first-slice
owns: stockman/lib/screens/app.dart stockman/lib/screens/look/look.dart stockman/lib/screens/look/ear_tag.dart stockman/lib/screens/look/header.dart stockman/lib/screens/look/popup.dart stockman/lib/screens/look/number_pad.dart stockman/lib/screens/look/choices.dart stockman/lib/screens/farm/farm_page.dart stockman/lib/screens/work/work_page.dart stockman/lib/screens/herd/herd_page.dart stockman/test/screens/app_test.dart stockman/test/screens/look/number_pad_test.dart stockman/test/screens/look/parts_test.dart docs/build-log/look-and-pages.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [First working slice](2026-12-24-first-slice.md). Opens [A session](2026-12-23-group-session.md), [Account and start](2026-12-23-sign-in-and-people.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Farm record](2026-12-23-farm-record.md), [Share between phones](2026-12-24-share-between-phones.md), [Checks and report](2026-12-24-farm-answers.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "The farm page", "Record in a session", "Find an animal". That page wins over older design rounds. What it marks as later stays out.

**What you get.** Every screen with its way in, and plain versions of these parts.

**Build.**

- The theme on a white background, the header, the ear tag in every colour of the design, and the shared parts. Copy colours, sizes and words from `src/look.css` and the design page.
- The three pages with a plain first version. Later tasks fill them in.
- The farm record is built at the same time, so use a small invented farm inside the tests.
- Tests at 320 and 360 pixels, also with text at 1.3 times. One types 0451 as fast as a test can and reads 0451.
- Pictures of the three pages and the shared parts beside the design, in the build log.

**Fixed.** What the farmer sees: colours, sizes, words and the order of things as drawn.

**You decide.** How the parts are cut and named, within `screens/look/`. Keep the ones the slice named. Write down in the build log what you chose and why.

**Failure to prevent.** Screens where it is not evident what is happening. Each page shows its place and next step without hint sentences.

**Outside this task.** A map and the real content of the pages. There is no Groups page.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/look-and-pages.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: (look-pages-09395769) The app gets the look Gerrit approved in round 17, and the shared parts that every later screen is made from: colours and text sizes, ear tag, header, popup and sheet, number pad, and buttons to choose with. Farm, Work and Herd get a first version that only shows what the farm book already knows. A button for something that is not built yet is left out, unless its page already exists. It all stays inside `screens/`, writes nothing new to the farm, and changes no saved record. To prevent: a screen where it is not clear what is happening, a number pad that drops a quick tap, and an app that behaves right but does not look like the design. Proof: tests at 320 and 360 pixels, also with larger text, a fast 0451, and pictures beside the design. Letters are the phone's own, as the design thread confirmed.

Evidence: Flutter 3.32.8, `flutter analyze` clean, 177 tests pass together with farm-record, 25 of them new, also at 320 pixels with letters 1.3 times as large. 0451 typed with four fingers down at once reads 0451. Three faults put in on purpose: two were caught, and the number pad test that missed the third was made stricter until it caught it. The three pages, the popup, a sheet and the tag colours stand beside the design in the build log. No phone was used.

Next: the screen tasks that wait only for this one can start. Weights, breeds and warnings in the herd list come with herd-and-animal, the order of the pages for each profile with profiles-and-joining.
