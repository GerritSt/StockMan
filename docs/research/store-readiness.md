---
title: What stands between the demo and the app stores
summary: Current packaging gaps, test channels and release requirements for Android and iPhone.
status: draft
share: false
updated: 2026-12-23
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

## Public beta rules

**Question, 22 December 2026.** Gerrit wants Beta to be where people start using the app through the stores. What do the stores allow? Official help pages checked on 21 December 2026.

| | Google Play | Apple |
| --- | --- | --- |
| Public beta | Yes. Anyone can join an [open test](https://support.google.com/googleplay/android-developer/answer/9845334?hl=en) and find it on Google Play. | Not on the App Store. [Guideline 2.2](https://developer.apple.com/app-store/review/guidelines/) sends betas to TestFlight, which can use a public link. |
| Number of people | Unlimited, or a limit of at least 1,000 | [Up to 10,000 external testers](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/) |
| Before opening | Newer personal accounts must finish the [closed test](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) and gain production access before open testing is available. | App Review checks the first external build. |
| Limits | Private feedback only, no public reviews. Testers pay for a paid app. | A build works for up to 90 days. Testers may not be given access in exchange for payment of any kind. |

**Consequence.** Privacy, account deletion, signing and support are due before the public Beta. A small invited test comes first, and Google may require it. Business accounts were not mentioned on the Google page, so check the rule for the account StockMan will use. Country choice was not checked.

## Starting the store work early

**Question, 23 December 2026.** Gerrit's goal is a Beta on the stores after one farm's week and other testers. What takes long or comes first? Official pages, copies dated 4 to 23 December 2026.

- **Google internal test.** [Up to 100 invited people](https://support.google.com/googleplay/android-developer/answer/9845334?hl=en) in any country, before the app is fully set up, and exempt from the Data safety form.
- **Google business account.** Needs a [D-U-N-S number](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en-IN), free, up to 30 days, plus a website and phone number.
- **Google personal account.** After 12 testers for 14 days in a row, [apply for production access](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en). The answer usually takes 7 days or less. The form asks how testers used the app and what changed. The open test only becomes available after that. If a tester leaves, their 14 days start again.
- **Apple account.** [99 US dollars a year](https://developer.apple.com/help/account/membership/program-enrollment/). A person's legal name is shown as the seller. A business needs a legal entity, a D-U-N-S number, a working website and a work email on its own domain. Apple says the number [takes up to 5 business days](https://developer.apple.com/help/account/membership/D-U-N-S/), and 2 more to reach Apple.
- **TestFlight.** [Up to 100 people on our own Apple team](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/) can test. Outside testers can join once Apple approves the first build.
- **Android version.** New apps must target [Android 16, API 36](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en). The page does not say whether test channels are exempt.
- **Outside the stores.** Google's [developer checks](https://android-developers.googleblog.com/2026/06/android-developer-verification.html) began in four countries on 30 September 2026 and expand worldwide during 2027. No date for South Africa was found.

- **Registering a company in South Africa.** [R125, plus R50 to reserve a name](https://www.bizportal.gov.za/files/company_reg_guide.pdf), on BizPortal with South African IDs. A firm that sells this service says [one to three working days is common](https://www.govchain.co.za/blog/how-to-register-a-company-directly-with-cipc). Checked on 23 December 2026.
- **Moving an app at Apple.** It needs [at least one version released on the App Store](https://developer.apple.com/help/app-store-connect/transfer-an-app/app-transfer-criteria/).

**Not checked.** How long a D-U-N-S number takes for a new South African company, tax, and the agreement between the founders. Ask an accountant.

## Open evidence

Publishing entity, account status, final IDs, platform approvals, device compatibility and release credentials have not been verified. No upload, enrolment or spending is part of this review. Next check the effective target, ID and signing certificate on a locally built candidate before inviting testers.
