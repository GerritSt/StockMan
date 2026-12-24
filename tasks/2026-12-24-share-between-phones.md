---
title: Send and fetch the records of a shared farm
status: done
done: 2026-12-24
actual: 0.4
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

Evidence: `flutter analyze` is clean, `dart format` changes nothing and all tests pass with Flutter 3.32.8. test/sharing covers both orders of reconnecting, lost replies, 100 random stories with the app closed or the phone full at any moment, the times between contacts, removal, refusal, a gap in the numbers, a record of another farm, parcels, and 1,200 records without a pause of 250 ms. SupabaseService was tried against recorded answers in the test itself, and against a local Supabase with two registered accounts, an invitation and 1,103 records (`LOCAL_SUPABASE_KEY=<publishable key> flutter test test/sharing`, skipped on GitHub). 22 faults put in one at a time were all noticed, one only after a test was added. Not tried: phones, the hosted project, weak signal.

Next: For Account and start, in main.dart: `SupabaseService(Supabase.instance.client)` in place of `NoService()` when the app was built with an address. For Profiles and joining: in app.dart call `sharing.pause()` when the app leaves the screen and `sharing.resume()` when it returns. Invite with `FarmSharing.invite(profile)`, never with the service directly, because the first invitation puts the farm online. To join: `service.joinFarm(code, person: newId())`, open a book with the farm and person it gives back and a new device, `FarmSharing(book, service).fetchFarm()`, `book.joinFarm(...)`, close that book, and only then `files.remember` and open the farm. If the app stops halfway, the same code works again for the same account. For the owner of farm/people.dart: someone who was removed and joins again stays missing from `farm.people`, because the change `left` still stands. `joinFarm` should also set `left` back to null. `ServiceProblem.notSignedIn` is new and has no sentence of its own in problem_words.dart yet. Records from a newer app lose parts that this version doesn't know when they are kept in shared.jsonl. Before a part is added to `Record`, decide whether such a file is fetched again after an update.
