---
title: What stands between the demo and the app stores
summary: Current packaging gaps, test channels and release requirements for Android and iPhone.
status: draft
share: false
updated: 2026-12-21
---

# What stands between the demo and the app stores

**Question, 21 December 2026.** Can the current development builds be given to farm testers through the stores? The [release roadmap](../plans/roadmap.md) proposes Android internal testing first. The existing demo is useful for synthetic rehearsal. Neither platform has a verified release candidate. Sources below were checked on 21 December 2026. Recheck at submission.

## What the project actually builds

- [Gradle](../../stockman/android/app/build.gradle) defines development (com.svd.stockman) and demo (suffix .demo). The release block uses debug signing. It inherits the target from Flutter. The inspected local Flutter Gradle extension sets compile and target API 35. Verify the effective target in the resulting bundle after updating the toolchain. No signed store bundle was inspected.
- The [iOS project](../../stockman/ios/Runner.xcodeproj/project.pbxproj) uses com.example.stockman. Confirm the permanent ID, signing, provisioning and associated service settings on a Mac. Check all enabled sign-in methods, permissions and third-party libraries on a physical iPhone.
- The [phone guide](../development/phone.md) covers review builds. Registration, cloud isolation, recovery, deletion and updates need end-to-end verification. Use separate environments and public client configuration only. Confirm ownership of package names and the update path **before the first upload**. Never overwrite a tester's only local journal.

## Google Play

1. For new phone submissions from 31 August 2026 the [target API requirement](https://developer.android.com/google/play/requirements/target-sdk) is Android 16, API 36 or higher. Upgrade the pinned Flutter and Android toolchain together where needed. Check the bundle and all native libraries for [16 KB page compatibility](https://developer.android.com/guide/practices/page-sizes). Use the [Flutter release guide](https://docs.flutter.dev/deployment/android) for signing, upload key and App Bundle. Verify installation and an upgrade that preserves pending data.
2. Begin with a small internal test. [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) is required on closed, open and production tracks. An exclusively internal app is exempt from that form. For accounts created in the app, provide both an in-app deletion route and a [public deletion request link](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en).
3. Check the actual account type and creation date. [Personal accounts created after 13 November 2023](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) need a closed test with at least 12 testers continuously opted in for 14 days before applying for production access. Internal testers alone do not satisfy that rule. Record feedback, changes and readiness for the application. Access is subject to review.

## Apple

Check the [minimum toolchain](https://developer.apple.com/support/upcoming-requirements/) before archiving. The published minimum checked was Xcode 26 or later and iOS 26 SDK or later for iOS uploads. This is a build requirement, separate from the oldest phone OS supported. Start with [internal TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/). Plan for review of the first external beta build. An App Store submission needs its own review.

Report data practices including [third-party SDKs](https://developer.apple.com/app-store/app-privacy-details/). Check the [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) for reviewer access, privacy policy in the app and listing, sign-in options, in-app account deletion and any proposed purchase flow.

## Open evidence

Publishing entity, account status, final IDs, platform approvals, device compatibility and release credentials have not been verified. No upload, enrolment or spending is part of this review. Next check the effective target, ID and signing certificate on a locally built candidate before inviting testers.
