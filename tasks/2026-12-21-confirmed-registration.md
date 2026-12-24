---
title: Wait for an authenticated session before creating the farmer profile
status: done
done: 2026-12-21
phase: Build
who: Codex, reviewed by Gerrit
estimate: 2
actual: 1
review: 0.3
created: 2026-12-21
from: Development sign-up review
---

Support confirmation by email and immediate sessions. Start each account with its own profile, preserve existing profile data and offer retry after an interrupted first sign-in. Keep live settings out of Git. During development, focus on getting the build running. Schedule broader manual, automated and AI-assisted checks for the testing phase.

21 December. Registration no longer queries other farmers or writes a profile before authentication. The signed-in home reads the user's profile and inserts a missing one without replacing an existing row. The app can retry on failure. Google sign-in is hidden without a configured web client ID. The [phone guide](../docs/development/phone.md#development-sign-in) explains registration.

Targeted Dart analysis passed. The Development Flutter build was packaged with the existing Android debug shell and installed over the prior app. Supabase initialised on the phone. No live account was created during setup. The testing phase still needs registration, interrupted sign-in, email confirmation and a second sign-in with existing data.
