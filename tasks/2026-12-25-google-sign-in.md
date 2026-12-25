---
title: Sign in with Google
status: in_progress
phase: Build
who: Claude, for review by Gerrit
estimate: 3
created: 2026-12-25
from: Gerrit, 25 December 2026, "I would also like to enable Google sign-in so that we can really quickly, easily sign in"
---

Add **Continue with Google** to the first page, beside email and password. The same address by email and by Google is one person. Without Google in the online service the button does not show. After signing in, the app opens without signal, as before.

25 December. Built on `feature/google-sign-in` from `feature/ignus-version`. The [build log](../docs/build-log/google-sign-in.md) says what it does, how it was tested and what I decided. It goes into the next test copy when the release lead brings it in. Not tried with Google's real page or on a real phone: that needs the settings in `supabase/README.md`.
