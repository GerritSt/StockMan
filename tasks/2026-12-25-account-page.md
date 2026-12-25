---
title: A page for your account
status: done
phase: Build
who: Claude, designed with Gerrit
estimate: 3
actual: 0.2
time: measured
created: 2026-12-25
done: 2026-12-25
from: Gerrit asked on 25 December 2026 for an "account page"
---

**Built on 25 December 2026.** See the [build log](../docs/build-log/account-page.md).

**Settled** in [design round 24](../docs/design/mockups/2026-12-25-account-and-records/README.md): the account folds open below the name on the profile. The plan stands in [the simple features](../docs/plans/stages/2-field-mvp/simple-features.md#the-account-page).

**Build.** Behind the name on the profile: name, email, how the person signs in, change the password, sign out, the version of the app and the credit for the farm photo. Changing the password asks the old one first and needs signal. Someone who came with Google sees that instead.

**Not in it yet.** Deleting an account, the privacy policy and a forgotten password. They have [their own task](2026-12-24-account-for-the-stores.md). They are drawn in this round, so that the page has a place for them.

**Failure to prevent.** Someone is shut out of their farm because a new password was half saved.

**Waits for** nothing else. It is tried with a stand-in for the online service. The live service is not changed.

**Touches.** In `stockman/lib/`: `account/account.dart`, `account/supabase_account.dart`, `screens/people/profile_page.dart`, a new page in `screens/people/`, `screens/words/problem_words.dart`, and their tests.

**Done when.** A new password works and the old one doesn't, a wrong old password and no signal each give a plain sentence, and the farm stays open throughout.
