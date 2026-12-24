---
title: Give the Alpha design the original header and fewer words
status: in_progress
who: Alpha design
phase: Design
estimate: 4
actual: 0.4
review: 0.3
created: 2026-12-22
from: Gerrit asked for his original header and less wording on 22 December 2026
---

Covers every screen in the [Alpha study](../docs/design/mockups/alpha-session.html) and the [style rules](../docs/design/brief.md#simple-look) for later screens. Design only. The app, the pinned Alpha candidate, the release checks and the approvals stay unchanged.

Every earlier flow was run again in Chromium at 360 pixels wide, with some at 320 and 412: recording, corrections, skips, failed saves, Back with unsaved entries, exports, editing, both endings, discarding, expiry dates, reuse, custom activities and older saved sessions. Search, the More menu, overlapping sessions, button sizes and icon labels were added. Not tested on a phone.

Gerrit found the first version unclear. The second gives every screen a title that names its task, a line for place and progress, group headings and a button that names the next step. All flows were run again. Titles were checked at 320 pixels wide.

A simulated restart straight after a save sometimes lost the study's data when the file was opened from disk with twelve pages running at once (27 of 1,048 tries). It did not happen in 625 tries when the same file came from a web server. The study's code is the same in both, so this looks like the browser's handling of local files. The app stores its records in another way.

Next: Gerrit reviews the second version.
