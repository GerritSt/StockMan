---
title: Invite someone and give each profile its own pages
status: done
done: 2026-12-24
actual: 0.8
phase: Build
who: Unclaimed
estimate: 4
order: 16
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-profiles-and-joining
story: P6
design: docs/design/mockups/2026-12-24-profiles-and-joining/README.md
outcome: The farmer invites someone with a code. Farmer, foreman and worker each see the pages for their work.
contract: Fill the people page and joining with a code. Take what each profile may do from farm/people.dart only.
acceptance: A farmer invites a worker, who types the code on another phone and sees the herd. The worker can start and work through a session and sees no way to add cattle, move a group or invite. A changed profile shows after the next contact. The last farmer cannot be removed.
depends: 2026-12-23-sign-in-and-people 2026-12-24-share-between-phones
owns: stockman/lib/main.dart stockman/lib/screens/start/start_page.dart stockman/lib/screens/people/people_page.dart stockman/lib/screens/people/join_farm.dart stockman/lib/screens/app.dart stockman/test/screens/people/people_page_test.dart stockman/test/screens/people/join_farm_test.dart stockman/test/screens/profiles_test.dart docs/build-log/profiles-and-joining.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Account and start](2026-12-23-sign-in-and-people.md), [Share between phones](2026-12-24-share-between-phones.md). Opens [The app for Ignus](2026-12-23-app-for-ignus.md). Can run beside [A session](2026-12-23-group-session.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Take over a session](2026-12-24-take-over.md).

**Look at.** The [screens](../docs/design/mockups/2026-12-24-profiles-and-joining/README.md) by their `index.html` in a browser: "Invite someone to the farm" and "What each person sees". The rules on that page and in [how two phones share one farm](../docs/architecture/sharing.md) hold.

**What you get.** The account, sharing with a stand-in service, and `may`.

**Build.**

- The Supabase version of the service in `main.dart`, so that the app really shares.
- Inviting: pick a profile, show the code, and see who is on the farm.
- Joining with a code, right after creating an account or later from the profile.
- A new phone gets the farm back. After signing in, ask `myFarms` and fetch each farm that is not on this phone yet, in the same way as after joining.
- Sharing pauses when the app leaves the screen and goes on when it returns.
- Which pages each profile gets and in which order, as drawn. Each page already hides its own buttons.
- A clear page for someone who was removed, also after days without contact, and a message after ten wrong codes. Neither is drawn. Use plain words in the same style.
- A test for every profile on every page that is there by then. The last task tests the rest.

**Fixed.** The profiles table, and that the service has the last word on who is on a farm.

**You decide.** How the two undrawn messages look. Write down in the build log what you chose and why.

**Failure to prevent.** A button that a person sees but may not use, or someone on the wrong farm.

**Outside this task.** Permissions for each person apart, and other profiles.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/profiles-and-joining.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: The farmer opens Profile, then People, picks what someone will do and gives them a code of eight digits. The other person types it on their own phone, sees the herd, and gets only the pages and buttons for their work. A farm that someone is on also comes back on a new phone after signing in. Prevent two things: a button that a person sees but may not use, and someone on the wrong farm, such as a farm that stays open or keeps sharing after another one was opened, or after they were removed. The service decides who is on a farm, so every change to a person goes there first and only then into the farm's record. What each profile may do comes only from `may`. Not included: questions and news from others, taking a session over, and permissions for one person apart. Proof: one test with two phones on one stand-in service, where a farmer invites a worker, the worker joins, works through a session and never sees a way to add cattle, move a group or invite, a changed profile arrives, and the last farmer can't be removed.

Evidence: all @TOTAL@ app tests pass, 35 added, `flutter analyze` is clean and `dart format` changes nothing. `test/screens/profiles_test.dart` opens every page as farmer, foreman and worker. `people_page_test.dart` and `join_farm_test.dart` play a farmer and someone they invite, on two phones with one stand-in service: inviting, joining, a session by a worker, a changed profile after the next contact, the only farmer who stays, taking someone off, being taken off without signal, and joining again. `start_page_test.dart` brings shared farms to a new phone. Tried once with a real local Supabase through `SupabaseService`: inviting, joining, changing, taking off, joining again, a new phone, and ten wrong codes. 27 faults put in on purpose: 26 are noticed, and the last one only fetches a farm twice. Pictures beside the design are in the [build log](../docs/build-log/profiles-and-joining.md). Not tried: real phones and the online project. Also repaired: `people` in `farm/people.dart` gave someone who joined again twice. Additions in files of finished tasks, agreed with the release thread: `profile_page.dart`, `work_page.dart` (header only), `storage/farm_files.dart` (`forget`) and `farm/people.dart`.

Next: for take-over. `screens/people/person_sheet.dart` warns when someone who is busy is taken off. The design first offers to take their session over when their phone can be reached. That button belongs there. Their session stays open under their name, so it can be taken over at once. For two-phones-one-herd. On Work a worker sees the number of questions under Needs attention, but may not answer them, so leave that number out for a worker. A worker has no Farm page, so what changed must be on Work too. `ProfileButton` in `people/profile_page.dart` is the profile sign in the header, and `farm_page.dart` can use it in place of its own copy. For groups-and-camps: `_Page` and `_pagesOf` in `app.dart` can move with the bar into `look/page_bar.dart`. For app-for-ignus: `test/screens/profiles_test.dart` opens every page for every profile, and new pages belong in it. Ideas, not built: open WhatsApp with the code (needs a package such as share_plus), more than one open code, "Up to date" beside each name (the service would have to tell when someone was last seen), and a list of farms for someone who is on more than two.
