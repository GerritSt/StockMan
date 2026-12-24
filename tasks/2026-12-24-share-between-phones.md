---
title: Send and fetch the records of a shared farm
status: todo
phase: Build
who: Unclaimed
estimate: 6
order: 7
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-share-between-phones
story: P3
design: docs/architecture/sharing.md
outcome: Two phones on one farm end with the same records, also after hours without signal.
contract: Fill FarmSharing and the Supabase version of FarmService. Only sharing/ talks to the online records.
acceptance: Two phones work without signal, reconnect in either order and also lose replies. Both then show the same farm, with every record once. Closing the app at any moment loses nothing. A farm nobody was invited to never goes online.
depends: 2026-12-23-farm-record 2026-12-24-farm-service
owns: stockman/lib/sharing/farm_sharing.dart stockman/lib/sharing/farm_service.dart stockman/lib/sharing/supabase_service.dart stockman/lib/storage/shared_file.dart stockman/test/sharing/farm_sharing_test.dart stockman/test/storage/shared_file_test.dart stockman/test/sharing/stand_in_service.dart docs/build-log/share-between-phones.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Farm service](2026-12-24-farm-service.md). Opens [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md). Can run beside [Look and pages](2026-12-23-look-and-pages.md), [A session](2026-12-23-group-session.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md).

**Look at.** Nothing to draw here. Read [how two phones share one farm](../docs/architecture/sharing.md) in full.

**What you get.** The farm book with `receive`, the interface of the service and a stand-in for tests.

**Build.**

- Sending and fetching as in [sharing](../docs/architecture/sharing.md#sending-and-receiving), with a stand-in service that can lose replies, refuse and be slow.
- The second file on the phone for what came from the service. A half line at its end is dropped and fetched again.
- What the screens need: number waiting, last contact, and whether this person was removed.
- A test with 1,000 records received at once that keeps the screen responsive.

**Fixed.** The two files for each farm, the order of the service, and that nothing goes online before someone is invited. `FarmSharing(book, service)` is made in `app.dart`, which another task may be changing, so keep that way to make it.

**You decide.** When exactly to try again, within the times in the design, and how the work is split over the files. Write down in the build log what you chose and why.

**Failure to prevent.** A record that is lost, doubled or sent to the wrong farm.

**Outside this task.** Screens, live messages, sending while the app is closed, photos and phones that link directly.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/share-between-phones.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: Claimed by worker-c3424e19. Every phone keeps its own records and stays in charge. This task carries them to the online service and brings back what others recorded, with the numbers that decide the order. It fills `sharing/` and the file for what came from the service, and leaves the farm, the screens and the service as they are. The failure to prevent is a record that is lost, doubled or sent to the wrong farm. The proof is two farm books with a stand-in service that loses replies, refuses and is slow, with the app closed at any moment, and the same code against a local Supabase. A farm goes online only when someone taps invite.
