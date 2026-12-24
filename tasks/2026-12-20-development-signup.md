---
title: Prevent registration against placeholder settings
status: done
done: 2026-12-20
phase: Build
who: Codex, reviewed by Gerrit
estimate: 1
actual: 0.5
review: 0.5
created: 2026-12-20
from: Phone review of the Development sign-up screen
---

Stop before authentication when the Development build still contains example settings. Show setup steps without printing configuration values. Keep Demo independent. Test startup with missing, empty and example settings and check a configured origin and client key. Hosted registration requires a verified development project.

20 December. The [startup tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/development_setup_test.dart) cover missing, empty and placeholder assets as well as URL and key validation. The local Flutter suite passed 42 tests. Targeted analysis was clean. See the [phone guide](../docs/development/phone.md#development-sign-in) for a full rebuild. These checks do not exercise a real registration.
