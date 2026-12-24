---
title: Show used medicine and send feedback from the profile
status: done
done: 2026-12-24
phase: Build
who: Claude, for review by Gerrit
estimate: 1.5
actual: 0.4
created: 2026-12-24
from: The sign-in task left this part of the profile for when there was time
---

Add two rows to the profile, as in the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md): the medicine used before, with a sheet to add, change or take off a product, and send feedback through the phone's own window. No new kind of saved record. The breeds and the photo stay out.

24 December. Built on `feature/ignus-version`. The [build log](../docs/build-log/profile-extras.md) has the pictures, the tests and the choices. `Phone.sendText` in `screens/farm_scope.dart` hands a text to the phone, and `main.dart` connects it to share_plus 11. A test keeps `appVersion` in `feedback.dart` the same as the version in `pubspec.yaml`. Not tried on a phone.
