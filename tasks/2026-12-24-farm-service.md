---
title: Keep a shared farm online for its own people only
status: todo
phase: Build
who: Unclaimed
estimate: 5
order: 4
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-service
story: P6
design: docs/architecture/sharing.md
outcome: The records of a shared farm are online, in order, for everyone on that farm and nobody else.
contract: Provide the nine functions of docs/architecture/sharing.md as one migration for an empty Supabase project, starting from design-lab/shared-herd/service.sql.
acceptance: Every case in design-lab/shared-herd/verify.sql passes. A stranger, a removed person and someone without an account get nothing. Two phones sending at once lose and double nothing.
depends: none
owns: supabase/migrations/20261228000000_shared_farm.sql supabase/tests/shared_farm.sql supabase/tests/run.sh supabase/README.md
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for nothing. Opens [Share between phones](2026-12-24-share-between-phones.md). Can run beside [Frame](2026-12-24-farm-frame.md), [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md), [A session](2026-12-23-group-session.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Correct and finish](2026-12-23-correct-and-finish.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** Nothing to draw here. Read [how two phones share one farm](../docs/architecture/sharing.md) in full.

**Build.**

- The migration, reviewed line by line against the design. The lab file is a start and not proof for Supabase.
- The checks as `supabase/tests/run.sh`, which starts a throwaway PostgreSQL in the same way as the [model](../design-lab/shared-herd/run.sh). GitHub runs it by itself once the file is there. If the machine has Docker, also run them once on a local Supabase with its real sign-in, and say so under Evidence.
- A short guide for Gerrit to put it in the project for accounts: which page, what to paste, how to see that it worked and how to undo it. Never run it against a real project yourself.

**Failure to prevent.** One farm seeing another farm's cattle.

**Outside this task.** The app, photos, live messages, backup and real farm data.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
