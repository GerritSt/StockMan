---
title: Give the app's icon a little depth
status: done
done: 2026-12-26
actual: 0.6
time: measured
phase: Build
who: Claude
estimate: 0.7
created: 2026-12-26
from: Gerrit likes the plain bull, but found that it lacks a bit of depth
---

The bull keeps its shape. It now has soft light from the top left, a soft shadow of the horns on the head, and a faint long shadow. The horns and the face have one colour. Gerrit chose this quiet mix after seeing five ways and two strengths.

Evidence: [the page with every step](../docs/design/mockups/2026-12-26-icon-depth/README.md). All 1,243 tests pass, one of them new. On a phone in the computer the icon was whole on Android 13, 8 and 7, and the app opened.

The first build for Android failed: the soft parts can't be made for Android 6 and 7. They now stand apart for Android 8 and newer, and older phones keep the plain bull. The automatic tests alone didn't show that, only a real build did.

The next day Gerrit chose to [raise the whole bull](2026-12-27-test-copy-mvp-13.md) instead. This icon stays on the page, beside the new one.
