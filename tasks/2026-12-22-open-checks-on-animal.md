---
title: Cut the taps on the animal page and propose a speed and correctness measure
status: done
done: 2026-12-22
who: Alpha design
phase: Design
estimate: 2
actual: 0.1
review: 0.3
created: 2026-12-22
from: Gerrit asked for checks that are already open and for a measure on 22 December 2026
---

Agreed with Gerrit on 22 December 2026 after trying the [local study](../docs/design/mockups/alpha-session.html). The [two rules](../docs/features/verification.md#balancing-speed-and-correctness) are agreed too. No Flutter work, release check or approval changes.

Checked in Chromium at 320, 360 and 412 pixels wide. A second tap 0.7 seconds after Save lands on the saved result. A typed weight survives saving another job and never appears on the next animal. Leaving with an unsaved entry asks first. Restart, skips, two custom forms at once and the workbook rows still work. An early version let the next Save slide under a repeated tap, which the fixed card height prevents.

Not tested on a phone. The keypad height is an assumption of 280 pixels. A session with several long custom forms makes a long page.
