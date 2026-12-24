---
title: Invite someone and give each profile its own pages
status: blocked
phase: Build
who: Unclaimed
estimate: 5
order: 12
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-profiles-and-joining
story: P6
design: docs/design/mockups/2026-12-24-profiles-and-joining/README.md
outcome: The farmer invites someone with a code. Farmer, foreman and worker each see the pages for their work.
contract: Provide the people page and joining with a code. Take what each profile may do from farm/profile.dart only.
acceptance: A farmer invites a worker, who types the code on another phone and sees the herd. The worker can start and work through a session and sees no way to add cattle, move a group or invite. A changed profile shows after the next contact. The last farmer cannot be removed.
depends: 2026-12-23-sign-in-and-people 2026-12-23-groups-and-camps 2026-12-23-group-session 2026-12-23-add-by-tag 2026-12-24-share-between-phones
owns: stockman/lib/src/app/people_page.dart stockman/lib/src/app/join_farm.dart stockman/lib/src/app/farm_app.dart stockman/lib/src/app/farm_page.dart stockman/lib/src/app/herd_page.dart stockman/lib/src/app/work_page.dart stockman/lib/src/app/profile_page.dart stockman/lib/src/app/start.dart stockman/test/profiles_test.dart
---

**Waits for its screens.** It opens after Gerrit has reviewed them.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** The [screens](../docs/design/mockups/2026-12-24-profiles-and-joining/README.md) by their `index.html` in a browser: "Invite someone to the farm" and "What each person sees". The rules in that page and in [how two phones share one farm](../docs/architecture/sharing.md) hold. **Gerrit has not reviewed these screens yet.**

**Build.**

- Inviting: pick a profile, show the code, and see who is on the farm.
- Joining with a code, right after creating an account or later from the profile.
- The pages for each profile as drawn.
- A clear page for someone who was removed, also after days without contact, and a message after ten wrong codes. Neither is drawn. Use plain words in the same style.
- A widget test for every profile on every page.

**Failure to prevent.** A button that a person sees but may not use, or someone on the wrong farm.

**Outside this task.** Permissions for each person apart, and other profiles.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
