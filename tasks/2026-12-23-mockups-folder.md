---
title: Keep all mockups and feedback in docs/design/mockups
status: done
done: 2026-12-23
phase: Design
who: Claude
estimate: 1
created: 2026-12-23
from: Gerrit asked on 23 December 2026 to keep design pages and feedback in the repo and see them after a git pull
---

One folder holds every design he has tried, with his feedback beside it. The design rounds and the saved StockMan design moved into `docs/design/mockups/`. New ones start there.

Evidence: all nine pages open from disk in desktop Chromium with no script errors, and every relative link in the documents resolves. The move changes no app code. `development` stays pinned for the Alpha phone test, so this waits on the design branch and `tools/check-project.mjs` reports the changed files until then.
