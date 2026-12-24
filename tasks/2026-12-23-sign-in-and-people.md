---
title: Create an account and choose how to start
status: done
done: 2026-12-24
actual: 0.5
phase: Build
who: Unclaimed
estimate: 5
order: 8
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-sign-in-and-people
story: P6
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: A person registers with email and password, signs in once, and starts with a sample farm or their own cattle.
contract: Fill the account with its Supabase version, the start page, the account pages, the first minutes and the profile. Only account/ talks to the sign-in service.
acceptance: A new person registers, tries the sample farm and later starts their own. The two farms stay apart. After closing, the app opens without signal, also when the sign-in has expired. After signing out, another account does not see the farm. Their name stands on what they record.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/account/account.dart stockman/lib/account/supabase_account.dart stockman/lib/screens/start/start_page.dart stockman/lib/screens/start/account_pages.dart stockman/lib/screens/start/first_minutes.dart stockman/lib/screens/people/profile_page.dart stockman/test/account/account_test.dart stockman/test/screens/start/start_page_test.dart stockman/test/screens/start/account_pages_test.dart stockman/test/screens/start/first_minutes_test.dart stockman/test/screens/people/profile_page_test.dart stockman/test/account/stand_in_account.dart stockman/lib/main.dart docs/build-log/sign-in-and-people.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Opens [Profiles and joining](2026-12-24-profiles-and-joining.md). Can run beside [Farm service](2026-12-24-farm-service.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Take over a session](2026-12-24-take-over.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Create an account and sign in", "The first minutes", "Your profile". That page wins over older design rounds. What it marks as later stays out.

**What you get.** The account interface with a stand-in, the list of farms on the phone and the shared parts.

**Build.**

- Register with name, email and a password of at least 8 characters. The farm's name is asked when a farm is started. The button says what is still missing.
- Sign in, stay signed in, and sign out with the farm left on the phone.
- The first minutes: try the sample farm, start a farm, or **Join a farm**, which only opens its page for now.
- The profile: name, farm name, sample or own farm, and sign out. **After that, if time allows:** the photo, breeds, medicine and send feedback.
- Clear messages for no signal, a wrong password, an email already used, a paused service, and an app built without the online address. What was typed stays.
- Tests with the stand-in. Never put the address, key or a real email in the code, tests or log.

**Fixed.** Signal is needed once. After that nothing about signing in stands between a person and their farm.

**You decide.** How the pages are built and how the last sign-in is kept on the phone. `OnePerson` goes away. Write down in the build log what you chose and why.

**Failure to prevent.** Someone shut out of their own farm at the kraal because there is no signal.

**Outside this task.** Inviting and joining, which are [a task of their own](2026-12-24-profiles-and-joining.md), and a forgotten password.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/sign-in-and-people.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Claimed by account-2d2fc4b6.

Understanding: A person makes an account once, with signal, and from then on the app opens straight into their farm, also at the kraal with no signal and also when the online sign-in ran out. So the phone itself remembers who signed in, in a small file that only the Sign out button removes. The online service is asked only while registering and signing in. `account/` holds this and talks to nobody else. The start page then shows one of three things: the account pages, the first minutes, or the last opened farm of this account. The first minutes make the sample farm or the person's own farm with the farm book, so the person's name stands on every record. Each account has its own list of farms on the phone, which exists already. To prevent: someone shut out of their farm, one account seeing the farm of another, and two farms made by two fast taps. Boundaries: no inviting, joining or forgotten password. Proof: tests with a stand-in account for every page, tests of the real one against a small service in the test, and one run against a real local Supabase.

Evidence: Flutter 3.32.8, `flutter analyze` clean, 341 tests pass together with the work of the other tasks, 60 of them for this task, also at 320 pixels with letters 1.3 times as large and with a keyboard. The answers of the service in the tests were copied from a real one: Supabase's own sign-in program (gotrue 2.200.0) ran on the computer. The real `main.dart` registered someone there, made the sample farm, and opened on it again with the service switched off. The welcome, account, first and profile pages stand beside the design in the build log. No phone and no hosted project were used. The release lead allowed the changes in `stand_ins.dart` and `screens/words/`. `SaveButton` in `screens/look/` can now also say something while it is busy.

Next: for profiles-and-joining. (1) The profile already has the rows People and Join a farm, and the first page has Join a farm. They call `openPeople` and `openJoinFarm`, so only those pages have to be filled. After joining, put the farm on the phone with `goToFarm` in `start_farm.dart`. (2) The plan says that a new phone gets a shared farm back after signing in, with `myFarms`. That stands in the task Profiles and joining now. The place is `StartPage`, when this account has no farm on the phone. (3) When the online sign-in was refused, the farm stays open but sharing stops until the person signs out and in again. Nothing tells them yet. (4) `app.dart` opens another farm without closing the book of the last one, so sharing for that farm has to stop there. (5) `main.dart` still uses `NoService`, because the real service is part of that task: use `SupabaseService(online)` there when `online` is not null. For two-phones-one-herd: `SignalSign` stands in every header, also on pages without an open farm, where `FarmScope.of` fails. Left out here: photo, breeds, medicine and send feedback on the profile.
