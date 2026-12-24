---
title: Build files that the stores accept, and try the iPhone app
status: todo
phase: Build
who: Claude, reviewed by Gerrit
estimate: 8
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to start setting up the way to testing and the app stores
---

**A plan, not approved for building.** Start after Ignus's version of 4 January is fixed and its signing is in, so that nothing under test changes. Only the last part needs the store accounts. The evidence is in the [store research](../docs/research/store-readiness.md#the-app-against-the-store-rules).

## Android

1. **Move the app to a newer Flutter,** the same version as the project's other checks (3.50.3 on 24 December 2026) unless a newer one is out. It aims at Android 16 and needs at least Android 7 on the phone, where the app now takes Android 6. Move the Android build tools and the packages that were held back with it: `pdf`, `share_plus`, `file_picker`.
2. **Add a store version of the app** with the permanent ID and the live service, apart from Demo and Development. Wait with the ID until Gerrit has settled it.
3. **Build the store file** (an app bundle) and read from the file itself: Android 16 as the target, internet as the only permission, the ID, the key, and memory pages of 16 KB.
4. **Install an update over the older version** with an open session on a phone. Android 16 draws the app under the phone's own bars, so look at every page again, small phone and large letters included.
5. **A real icon,** once there is a logo.

## iPhone

GitHub lends Macs free of charge to public projects, so none has to be bought.

1. **Build without any account** on GitHub's Mac, first for the simulator. This shows early whether the app works on an iPhone at all.
2. **Repair the project:** iOS 13 or later, the new way of starting that Apple asks for, the permanent ID, the name as **StockMan**, an icon, phones only unless Gerrit wants iPads, and the setting for ordinary encryption.
3. **Keep the farm's folder out of the iPhone's backup.** A copy on a second phone would have the same number in the farm's records. Android was already told not to copy it.
4. **Look at saving, sharing and printing a file** on an iPhone, because these use the phone's own windows.
5. **Later, with the Apple account:** signing on GitHub's Mac and sending a version to TestFlight. The keys go into GitHub's closed settings and are the founders' step.

## Done when

A store file for Android passes every check above, an update over the older version keeps an open session, and the iPhone app starts in the simulator, opens the sample farm and finishes one session. Nothing is uploaded to a store in this task.
