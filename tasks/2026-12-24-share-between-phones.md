---
title: Send and fetch the records of a shared farm
status: todo
phase: Build
who: Unclaimed
estimate: 6
order: 6
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-share-between-phones
story: P3
design: docs/architecture/sharing.md
outcome: Two phones on one farm end with the same records, also after hours without signal.
contract: Provide FarmSharing and FarmService from the code design. Only `sharing/` talks to the online records.
acceptance: Two phones work without signal, reconnect in either order and also lose replies. Both then show the same farm, with every record once. Closing the app at any moment loses nothing. A farm nobody was invited to never goes online.
depends: 2026-12-23-farm-record 2026-12-24-farm-service
owns: stockman/lib/src/sharing/farm_sharing.dart stockman/lib/src/sharing/farm_service.dart stockman/lib/src/store/shared_store.dart stockman/test/farm_sharing_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Farm service](2026-12-24-farm-service.md). Opens [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md). Can run beside [Look and pages](2026-12-23-look-and-pages.md), [A session](2026-12-23-group-session.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Nothing to draw here. Read [how two phones share one farm](../docs/architecture/sharing.md) in full.

**Build.**

- Sending and fetching as in [sharing](../docs/architecture/sharing.md#sending-and-receiving), with a stand-in service that can lose replies, refuse and be slow.
- The second file on the phone for what came from the service. A half line at its end is dropped and fetched again.
- What the screens need: number waiting, last contact, and whether this person was removed.
- A test with 1,000 records received at once that keeps the screen responsive.

**Failure to prevent.** A record that is lost, doubled or sent to the wrong farm.

**Outside this task.** Screens, live messages, sending while the app is closed, photos and phones that link directly.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
