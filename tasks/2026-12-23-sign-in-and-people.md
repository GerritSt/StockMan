---
title: Create an account and choose how to start
status: todo
phase: Build
who: Unclaimed
estimate: 5
order: 7
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-sign-in-and-people
story: P6
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: A person registers with email and password, signs in once, and starts with a sample farm or their own cattle.
contract: Provide Account, start.dart, the account pages, the first minutes and the profile. Only `account/` talks to the online service.
acceptance: A new person registers, tries the sample farm and later starts their own. The two farms stay apart. After closing, the app opens without signal, also when the sign-in has expired. After signing out, another account does not see the farm. Their name stands on what they record.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/account/account.dart stockman/lib/src/app/start.dart stockman/lib/src/app/account_pages.dart stockman/lib/src/app/first_minutes.dart stockman/lib/src/app/profile_page.dart stockman/test/account_test.dart stockman/test/start_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Opens [Profiles and joining](2026-12-24-profiles-and-joining.md). Can run beside [Farm service](2026-12-24-farm-service.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Take over a session](2026-12-24-take-over.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Create an account and sign in", "The first minutes", "Your profile". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- Register with name, email and a password of at least 8 characters. The farm's name is asked when a farm is started. The button says what is still missing.
- Sign in, stay signed in, and sign out with the farm left on the phone.
- The first minutes: try the sample farm, start a farm, or **Join a farm**, which only opens its page for now.
- The profile: name, farm name, sample or own farm, and sign out. **After that, if time allows:** the photo, breeds, medicine and send feedback.
- Clear messages for no signal, a wrong password, an email already used and a paused service. What was typed stays.
- Tests with a stand-in for the online service. Never put its address, key or a real email in the code, tests or log.

**Failure to prevent.** Someone shut out of their own farm at the kraal because there is no signal.

**Outside this task.** Inviting and joining, which are [a task of their own](2026-12-24-profiles-and-joining.md), and a forgotten password.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
