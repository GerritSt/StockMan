---
title: Brand, castrate and dehorn in a session
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 4
actual: 0.4
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 for "branding"
---

**Built on 25 December 2026.** What it does and how it was tested stands in [the build log](../docs/build-log/crush-jobs.md).

**Settled** in [design round 22](../docs/design/mockups/2026-12-25-calves/README.md): columns, with all three jobs. The plan stands in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#brand-castrate-and-dehorn).

**Build.** One file for each job in `farm/jobs/`, like Ear tags, with one tap for each animal. Brand asks the mark, up to three letters or symbols, and brand or tattoo, once at the start of the session, and remembers the last one. Castrate is only for bulls and male calves. A bull becomes a steer.

**Code design.** A new kind of thing to pick for a whole session that is no bottle. Settle how it is saved before building. The table and the paper get up to ten columns, so look at both at 360 pixels.

**Failure to prevent.** A job that can't be undone in real life is recorded for the wrong animal. The button names the job and the tag.

**Waits for** also: [Wean calves](2026-12-25-wean-calves.md) for what a castrated calf becomes.

**Touches.** In `stockman/lib/`: three new files in `farm/jobs/`, `farm/jobs/all_jobs.dart`, `farm/sessions.dart`, `screens/work/new_session.dart`, `screens/work/add_jobs.dart`, `screens/words/job_words.dart`, and their tests with an old farm file.

**Done when.** A session with all ten jobs is recorded, corrected, finished and exported. A cow is never asked about castrating, and an animal with a mark says so.
