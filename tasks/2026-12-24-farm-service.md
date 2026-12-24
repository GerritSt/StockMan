---
title: Keep a shared farm online for its own people only
status: todo
phase: Build
who: Unclaimed
estimate: 5
order: 10
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-service
story: P6
design: docs/architecture/sharing.md
outcome: The records of a shared farm are online, in order, for everyone on that farm and nobody else.
contract: Provide the eight functions of docs/architecture/sharing.md as one migration for an empty Supabase project, starting from design-lab/shared-herd/service.sql.
acceptance: Every case in design-lab/shared-herd/verify.sql passes against a local Supabase. A stranger, a removed person and someone without an account get nothing. Two phones sending at once lose and double nothing.
depends: none
owns: stockman/supabase/migrations/20261228000000_shared_farm.sql stockman/supabase/tests/shared_farm_test.sql stockman/supabase/config.toml stockman/supabase/README.md
---

**Ready, but waiting for Gerrit's "Build it".** Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** Nothing to draw here. Read [how two phones share one farm](../docs/architecture/sharing.md) in full.

**Build.**

- The migration, reviewed line by line against the design. The lab file is a start and not proof for Supabase.
- The checks as a test that runs with the Supabase command line tool and Docker, with its real sign-in instead of the stand-in.
- A short guide for Gerrit to put it in the project for accounts: which page, what to paste, how to see that it worked and how to undo it. Never run it against a real project yourself.

**Failure to prevent.** One farm seeing another farm's cattle.

**Outside this task.** The app, photos, live messages, backup and real farm data.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
