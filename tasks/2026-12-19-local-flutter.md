---
title: Run StockMan from VS Code on an Android phone
status: in_progress
phase: Build
who: Codex, reviewed by Gerrit
estimate: 4
actual: 1
review: 1
created: 2026-12-19
from: Gerrit approved local development and quick phone reviews
---

Make the active checkout easy to open. Separate demo, offline practice and development installs. Preserve local work, the stable baseline, backend configuration and the independent sample build. Check the launcher with a disposable checkout, verify the Android builds and project checks, then confirm USB debugging, a hot reload and recovery with invented cattle on a phone.

[Windows rehearsal](https://github.com/GerritSt/StockMan/actions/runs/50502423596) passed for a disposable parent and submodule, including safe stops, a fast-forward and keeping the reviewed pin. See the [phone guide](../docs/development/phone.md). Android, Flutter and Windows checks run on changes. A physical phone and USB trust prompt remain necessary for the final hot reload and offline recovery review.

20 December. The original Activities demo built, installed and hot reloaded on a physical Android phone. [Full app testing](2026-12-20-full-demo.md) replaces the three launches with Development and Demo. See the current [phone guide](../docs/development/phone.md).
