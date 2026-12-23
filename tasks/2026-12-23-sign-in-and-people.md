---
title: Sign in and give each person a role
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 3
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-sign-in-and-people
story: P6
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: The farmer makes the farm and adds people. Each person signs in with a PIN and sees only what their role allows.
contract: Provide SignInPage and PeoplePage on top of FarmBook. Take what each role may do from roles.dart only.
acceptance: A farmer makes a farm, adds a foreman and a worker, and signs out. The worker signs in without signal and sees no way to add people, move a group or finish a session. Records show the right name.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/src/app/sign_in.dart stockman/lib/src/app/people_page.dart stockman/test/sign_in_test.dart
---

**Draft.** Final after Gerrit has reviewed the design and said "Build it". Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** The [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md) shows the style and flow of the app.

**Not drawn yet:** sign-in and roles. The link to that design is added here after Gerrit's review. Do not start without it.

**Build.**

- First start: farm name, own name and PIN, typed twice.
- Choosing a name and typing the PIN. Three wrong tries wait 30 seconds.
- A people page for the farmer: add, change role, set a new PIN, remove.
- Switching person while a session is open, without losing it.

**Failure to prevent.** A result saved under the name of someone who already handed over the phone.

**Outside this task.** Email, passwords, invitations, online accounts and a second phone.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
