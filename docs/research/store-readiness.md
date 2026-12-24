---
title: What stands between the demo and the app stores
summary: The app checked against the rules of both stores, the ways to reach testers, and the sources.
status: draft
share: false
updated: 2026-12-24
---

# What stands between the demo and the app stores

**Question, 21 December 2026, asked again on 24 December.** What stands between StockMan and the stores, and what is the best way there? The [path to the stores](../plans/stages/2-field-mvp/mvp-to-stores.md) has the answer and the steps. This page holds the evidence. Store pages were read on 24 December 2026, in copies dated 5 to 24 December 2026 unless a line says otherwise. Read them again before submitting.

**Not tried.** Nothing was built, uploaded or run on a phone for this review. The checks below come from reading the code, the packages it uses and Flutter's own source.

## The app against the store rules

The new app on `feature/ignus-version`, commit [4669096](https://github.com/GerritSt/StockMan/tree/4669096fa98d8303866d81830a573764173b3a5c/stockman), on 24 December 2026.

### Android

| Rule | The app | Result |
| --- | --- | --- |
| New apps [target Android 16](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en), API 36, since 31 August 2026 | Takes the target from Flutter. [Flutter 3.32.8](https://github.com/flutter/flutter/blob/3.32.8/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt) sets 35. [Flutter 3.35](https://github.com/flutter/flutter/blob/3.35.0/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt) and later set 36. The project's own checks already use 3.50.3 for other parts. | **Fails** |
| [16 KB memory pages](https://developer.android.com/guide/practices/page-sizes). From 1 February 2027 an update without it can't be released. | The Android build tools are new enough (8.7.3, at least 8.5.1 is asked). The built file was not inspected. | **Check the file** |
| A permanent ID | `com.svd.stockman`. Not uploaded anywhere as far as recorded. | **Open.** Can still change. |
| Signed with a proper key | Release builds use the laptop's test key | **Fails.** Being prepared separately. |
| Only needed [permissions](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en) | Internet only. The photo, file, print and share packages add none. | Passes |
| [Account deletion](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en) in the app and through a web link, with the data that belongs to it | Neither. The database already allows an account to be deleted while the farm's records stay. | **Fails** |
| [Privacy policy](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) in Play Console and in the app, on an open web page, not a PDF, naming the app or the business | None. There is a [draft](../store/privacy-policy.md). | **Fails** |
| [Data safety form](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en), from the closed test on | [Answers drafted](../store/privacy-answers.md) | Drafted |
| [Health](https://support.google.com/googleplay/android-developer/answer/14738291) and [financial features](https://support.google.com/googleplay/android-developer/answer/13849271?hl=en) forms, from the closed test on, also when the app has none | Answers drafted. Cattle medicine is not health care for people. | Drafted |
| [Sign-in details for the reviewer](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en) | Email and password work. A reviewer's account needs the live service, and a free project pauses after a week. | **Prepare** |
| Store icon and pictures | A placeholder icon and no pictures. See the [list](../store/store-listing.md#pictures). | **Missing** |

### iPhone

| Rule | The app | Result |
| --- | --- | --- |
| [iOS 13 or later](https://developer.apple.com/support/upcoming-requirements/) as the oldest version, since 9 September 2026 | iOS 12 | **Fails** |
| Built with Xcode 26 or later | Never built. GitHub has [Macs with it](https://docs.github.com/en/actions/reference/runners/github-hosted-runners), free for public projects. | **Not tried** |
| Apps built with Xcode 27 must [start in Apple's new way](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate), or they don't open | Starts in the old way. Flutter 3.41 and later change it by themselves. | **Fails with Xcode 27** |
| A permanent ID, [fixed after the first upload](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/) | `com.example.stockman`, a sample | **Fails** |
| An app icon | The project has no icon pictures | **Fails** |
| [Account deletion inside the app](https://developer.apple.com/support/offering-account-deletion-in-your-app/). Switching an account off is not enough, and people may not be sent to email or a phone call. | None | **Fails** |
| [Privacy policy](https://developer.apple.com/app-store/review/guidelines/) in the listing and in the app, rule 5.1.1(i) | None | **Fails** |
| Rule 5.1.1(v): without important account features, let people use the app without signing in | Everyone must make an account first, also for a farm that never leaves the phone | **At risk** |
| Rule 4.8: another sign-in beside Google or Facebook | Only our own email and password | Passes |
| Rule 2.1: a working account for the reviewer and a service that is on | As on Android | **Prepare** |
| [Encryption question](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations) | Only ordinary encrypted connections, normally exempt. The setting that says so is missing. | Small change |
| Camera and photo texts | Present, but the app doesn't take photos yet | Tidy up |
| iPad pictures, asked when the app [runs on iPad](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) | The project says it does. It was drawn for phones only. | **Decide** |

**One more thing on iPhone.** Android was told not to copy the farm to a new phone, because two phones would then have the same number in the farm's records. An iPhone backup may still do that. Check it and keep the farm's folder out of it.

### Both

- **The farm photo** on the opening screen has a [licence](https://creativecommons.org/licenses/by/2.0/) that asks for a visible credit. It stands only in the project's files.
- **No password reset and no confirmed email,** as [sharing](../architecture/sharing.md) already says.
- **What leaves the phone** is listed with its place in the code under [answers about data](../store/privacy-answers.md#what-the-app-really-does).

## Ways to give testers the app

| Way | What its own pages say |
| --- | --- |
| By cable | Google's checks [don't apply to installs with adb](https://developer.android.com/developer-verification/guides/faq), the tool that installs over a cable. |
| Sending the file | The checks [go worldwide in 2027](https://developer.android.com/developer-verification), without a date for South Africa. A phone then needs a one-time setup with a one-day wait before it takes an app from an unknown developer. |
| Firebase App Distribution | [No cost](https://firebase.google.com/pricing). [500 testers](https://firebase.google.com/docs/app-distribution/troubleshooting?platform=android) in a project, 200 in a group, files kept 150 days. An iPhone app sent this way still needs Apple's paid account. |
| Google's limited account | [50 phones](https://support.google.com/android-developer-console/answer/17131204), free, no ID document. Only IDs that Android has never seen. It can grow into a full account, not the other way. |
| Google Play internal test | [Up to 100 people](https://support.google.com/googleplay/android-developer/answer/9845334?hl=en) anywhere, new versions within minutes, also before the app is fully set up. A first version of a fully set up app is [reviewed](https://support.google.com/googleplay/android-developer/answer/9859654?hl=en). Someone in the internal test doesn't get the closed or open test until they leave it. |
| Google Play closed and open test | Lists of up to 2,000 people. An open test is open to all or limited to at least 1,000. |
| TestFlight | [100 people on our own team, 10,000 outside it](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/), 90 days for each version. The first version for people outside is reviewed. |

**Signing at Google.** [Google can make and keep the key](https://support.google.com/googleplay/android-developer/answer/9842756?hl=en), or take ours. It can change only before an open test or production. A lost upload key can be replaced. A file signed with Google's key can be downloaded from Play Console to give out elsewhere. That changing the key makes testers install again is our own conclusion from how Android updates work.

**Apps in the Play account are [registered for the developer checks](https://developer.android.com/developer-verification/guides/google-play-console) by themselves.** Apps given out elsewhere, such as the Demo, can be registered in the same place.

**Languages.** Google Play [takes Afrikaans](https://support.google.com/googleplay/android-developer/table/4419860?hl=en) for the listing. The App Store [doesn't](https://developer.apple.com/help/app-store-connect/reference/app-store-localizations/). The app itself speaks only English today.

**Privacy law in South Africa.** Not legal advice. Every business that handles personal information [registers an information officer](https://inforegulator.org.za/?p=7081), small ones included. Sending personal information to another country needs one of the [grounds in section 72](https://source.acts.co.za/protection-of-personal-information-act-2013/72__transfers_of_personal_info.php), such as a binding agreement with enough protection. Supabase has [no region in Africa](https://supabase.com/docs/guides/platform/regions) and offers a [data agreement](https://supabase.com/legal/dpa) with its terms. Whether that is enough is a question for a lawyer.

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
- **Registering a company in South Africa.** [R125, plus R50 to reserve a name](https://www.bizportal.gov.za/files/company_reg_guide.pdf), on BizPortal with South African IDs. A firm that sells this service says [one to three working days is common](https://www.govchain.co.za/blog/how-to-register-a-company-directly-with-cipc). Checked on 23 December 2026.
- **Moving an app at Apple.** It needs [at least one version released on the App Store](https://developer.apple.com/help/app-store-connect/transfer-an-app/app-transfer-criteria/).

**Not checked.** How long a D-U-N-S number takes for a new South African company, tax, and the agreement between the founders. Ask an accountant.

## Open evidence

The publishing business, both accounts, the final ID and how the app runs on an iPhone are all still open. No upload, account or spending was part of this review. Next, build a store file with a newer Flutter and read its target, ID, key and permissions from the file itself.
