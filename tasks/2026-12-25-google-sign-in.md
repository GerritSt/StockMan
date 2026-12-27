---
title: Sign in with Google
status: in_progress
phase: Build
who: Claude, for review by Gerrit
estimate: 3
actual: 1.6
time: measured
review: 0.4
created: 2026-12-25
from: Gerrit, 25 December 2026, "I would also like to enable Google sign-in so that we can really quickly, easily sign in"
---

Add **Continue with Google** to the first page, beside email and password. The same address by email and by Google is one person. Without Google in the online service the button does not show. After signing in, the app opens without signal, as before.

25 December. Built on `feature/google-sign-in` from `feature/ignus-version`. The [build log](../docs/build-log/google-sign-in.md) says what it does, how it was tested and what I decided. It is in the test copy `mvp.6`. Not tried with Google's real page or on a real phone: that needs the settings in `supabase/README.md`.

25 December, evening. Switched on in Google and Supabase, 0.3 hours. Gerrit made the project and the client at Google, filled in both ways back to the app and saved the secret, about 0.4 hours. The online service now sends a browser on to Google's page to choose an account. Next: step 2 of the [test on 2 January](../docs/plans/stages/2-field-mvp/test-on-2-january.md), the first real sign-in on a phone.

27 December. Gerrit signed in with Google on his own phone, in the signed file of `mvp.13`, and it worked. That was the first real sign-in.
