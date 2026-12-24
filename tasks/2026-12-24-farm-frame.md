---
title: Lay down the frame that every other task fills
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 1
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-frame
story: P3
design: docs/architecture/farm-record.md
outcome: Every file, type and way in to a screen from the code design exists and compiles, so many agents can work at once.
contract: Declare the interfaces of the code design under farm, store, account, sharing and app, with their exact names. Nothing works yet.
acceptance: The project compiles and flutter analyze is clean. A test opens every screen through its way in and finds a plain page with its name. No later task needs a new file, name or package from the code design.
depends: none
owns: stockman/lib/src/farm/farm_events.dart stockman/lib/src/farm/farm_store.dart stockman/lib/src/farm/farm_book.dart stockman/lib/src/farm/farm_state.dart stockman/lib/src/farm/checks.dart stockman/lib/src/farm/questions.dart stockman/lib/src/farm/breed.dart stockman/lib/src/farm/profile.dart stockman/lib/src/farm/session_report.dart stockman/lib/src/farm/sample_farm.dart stockman/lib/src/store/phone_store.dart stockman/lib/src/store/shared_store.dart stockman/lib/src/account/account.dart stockman/lib/src/sharing/farm_service.dart stockman/lib/src/sharing/farm_sharing.dart stockman/lib/src/app/farm_scope.dart stockman/lib/src/app/farm_app.dart stockman/lib/src/app/farm_look.dart stockman/lib/src/app/farm_parts.dart stockman/lib/src/app/farm_page.dart stockman/lib/src/app/work_page.dart stockman/lib/src/app/herd_page.dart stockman/lib/src/app/start.dart stockman/lib/src/app/account_pages.dart stockman/lib/src/app/first_minutes.dart stockman/lib/src/app/profile_page.dart stockman/lib/src/app/animal_card.dart stockman/lib/src/app/group_page.dart stockman/lib/src/app/add_cattle.dart stockman/lib/src/app/breed_sheet.dart stockman/lib/src/app/sort_cattle.dart stockman/lib/src/app/session_setup.dart stockman/lib/src/app/products.dart stockman/lib/src/app/session_page.dart stockman/lib/src/app/record_popup.dart stockman/lib/src/app/session_finish.dart stockman/lib/src/app/session_files.dart stockman/lib/src/app/people_page.dart stockman/lib/src/app/join_farm.dart stockman/lib/src/app/signal_sign.dart stockman/lib/src/app/what_changed.dart stockman/lib/src/app/question_card.dart stockman/lib/src/app/take_over.dart stockman/test/farm_frame_test.dart stockman/pubspec.yaml stockman/pubspec.lock
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for nothing. Opens [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Can run beside [Farm service](2026-12-24-farm-service.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Nothing to draw here. The [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) has every name, and [one way in to each screen](../docs/plans/stages/2-field-mvp/mvp-code-design.md#one-way-in-to-each-screen) lists the screens.

**Build.**

- The types and method signatures. A method that later tasks fill throws `UnimplementedError`. Rules, checks and questions return nothing yet.
- `FarmScope`, and for each screen its file, its way in and a plain page that shows its name.
- The packages `pdf` and `printing` at the versions the code design names. After this is on development, look at the run **Android review builds**. It must be green before anyone builds on these packages.
- One short comment above each interface that says what it promises. No more than that.

**Failure to prevent.** Two agents who guess the same name differently and find out at the end.

**Outside this task.** Rules, looks, real screens and saving. If the code design leaves a name open, choose the plainest one and write it under Evidence.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
