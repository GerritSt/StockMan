---
title: Get StockMan ready for more testers
status: in_progress
phase: Build
who: Claude, reviewed by Gerrit
estimate: 4
actual: 1
time: measured
created: 2026-12-24
from: Gerrit asked what else makes it easier to give the first version to different testers, and said yes to this on 24 December 2026
---

A tester installs one file and can take every later one over it, whoever made the file. Work is on `feature/tester-files`. It goes into `feature/ignus-version` only on Gerrit's yes.

1. **One signing key** for every file for testers, on the laptop and on GitHub. A release build without it stops. [The signing key](../docs/development/signing-key.md).
2. **GitHub makes the file** after each change that Gerrit accepted, and for a fixed test copy. [App files for testers](../docs/development/tester-files.md).
3. **A page for the tester** in [English](../docs/testers/try-stockman.md) and [Afrikaans](../docs/testers/toets-stockman.md).

**Failure to prevent.** An update that a phone refuses, or a key that others can see.

**Outside this task.** Making or keeping the real key, which only Gerrit does, inviting testers, Firebase, the stores, the permanent app ID and iPhone.

**For Gerrit to check in the Afrikaans,** as a native speaker: "kudde" or "trop" for the herd, "beeste wat jy uitdink" for made-up cattle, "oorplaatjienommers" for the numbers on the ear tags, "sein" for signal, and "tik op" for tapping as well as typing.

**For the task of [the app for Ignus](2026-12-23-app-for-ignus.md).** It says that an update comes from the same laptop. With this it needs the same key, and the file is made with `dart tool/tester_file.dart`. The phone guide and the build plan already say so on this branch. The number after the plus in pubspec.yaml is now only for trying the app by cable.

Evidence: 24 December, all with throwaway keys and made-up settings. On GitHub, the whole workflow ran all 616 tests and made, checked and kept a signed file. Without secrets it skips and stays green. Without a key, with a wrong path or with a wrong password no release file is made, and a debug build still works. On Windows PowerShell, `keytool`, `key.properties` and `dart tool/tester_file.dart` worked as the guide says, only the password was not typed by hand. On an Android 13 phone in the computer, a file opened, a second file with the same key and a higher number kept what was on the phone, and an older file and a file with another key were both refused.

Not tried: the real key and secrets, a real phone, signing in from such a file, Android's own warnings when a file comes over WhatsApp, and the look of the app on that phone in the computer.

25 December: it is in `feature/ignus-version`, with Gerrit's yes. His own key and the four secrets work, and GitHub makes the signed files. The guide now makes the password itself, because the first one that was saved did not fit the key.

Next: Gerrit reads the Afrikaans once.
