---
title: Keep a shared farm online for its own people only
status: done
done: 2026-12-24
actual: 0.2
phase: Build
who: Unclaimed
estimate: 5
order: 2
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-service
story: P6
design: docs/architecture/sharing.md
outcome: The records of a shared farm are online, in order, for everyone on that farm and nobody else.
contract: Provide the nine functions of docs/architecture/sharing.md as one migration for an empty Supabase project, starting from design-lab/shared-herd/service.sql.
acceptance: Every case in design-lab/shared-herd/verify.sql passes. A stranger, a removed person and someone without an account get nothing. Two phones sending at once lose and double nothing.
depends: none
owns: supabase/migrations/20261228000000_shared_farm.sql supabase/tests/shared_farm.sql supabase/tests/run.sh supabase/README.md docs/build-log/farm-service.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for nothing. Opens [Share between phones](2026-12-24-share-between-phones.md). Can run beside [Clear out the old app](2026-12-24-clear-old-app.md), [First working slice](2026-12-24-first-slice.md), [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md), [A session](2026-12-23-group-session.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md).

**Look at.** Nothing to draw here. Read [how two phones share one farm](../docs/architecture/sharing.md) in full.

**What you get.** A [tried start](../design-lab/shared-herd/service.sql) of the functions and its [checks](../design-lab/shared-herd/verify.sql).

**Build.**

- The migration, reviewed line by line against the design. The lab file is a start and not proof for Supabase.
- The checks as `supabase/tests/run.sh`, which starts a throwaway PostgreSQL in the same way as the [model](../design-lab/shared-herd/run.sh). GitHub runs it by itself once the file is there. If the machine has Docker, also run them once on a local Supabase with its real sign-in, and say so under Evidence.
- A short guide for Gerrit to put it in the project for accounts: which page, what to paste, how to see that it worked and how to undo it. Never run it against a real project yourself.

**Fixed.** The nine functions with their names and answers, that tables are closed to the app, and that the service gives the numbers.

**You decide.** How the SQL is written and tested. Write down in the build log what you chose and why.

**Failure to prevent.** One farm seeing another farm's cattle.

**Outside this task.** The app, photos, live messages, backup and real farm data.

**Before you finish.** Change only the files under `owns`. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/farm-service.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: Claimed by worker-4a39d993. A farm goes online only when someone is invited. This task gives those records one shared place and one order, closed to everyone who is not on that farm. It is the bottom of the sharing layer and knows nothing about cattle. The failure to prevent is one farm seeing another farm's cattle, so every function first asks who is calling. The proof is a throwaway database and a local Supabase, never a real project.

Evidence: `bash supabase/tests/run.sh` passes on PostgreSQL 16, also in the postgres:16 container that GitHub uses. `bash supabase/tests/run.sh local` passes on a local Supabase with PostgreSQL 17 and its real roles. Three accounts registered there with email and password and called all nine functions over HTTP, with the answers and error codes that the guide lists. All cases of design-lab/shared-herd/verify.sql are in the new checks, except that a second code typed by someone already on the farm is no longer used up. Of 28 safety rules broken one at a time, the checks noticed 27. The one left is the sorting in fetch_records, which the database did by itself. Not tried: a hosted project, a phone, poor signal.

Next: For the first slice and the farm record: `device` must be a new ID for each farm file, not for the phone, because two accounts on one phone would otherwise use the same numbers. A sample farm needs a new farm ID each time, and its records must carry the person who started it, or it can't be shared. For Share between phones: the names, answers and error codes are in supabase/README.md. For Gerrit: a new, empty Supabase project and the steps in that guide.
