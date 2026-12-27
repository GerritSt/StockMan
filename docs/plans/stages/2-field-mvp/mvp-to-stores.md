---
title: From the first farm to the app stores
summary: The route from Ignus's phone to a Beta that anyone can get, what it needs, and who does what in which order.
status: draft
share: true
updated: 2026-12-27
---

# From the first farm to the app stores

**The goal is a Beta on the app stores that farmers can actually get.** On 23 December 2026 Gerrit set this path: Ignus and his father test the MVP on their farm, it is adjusted after a week, other testers join, then the Beta opens. **Proposed.** The details below.

## The path

**Proposed on 24 December 2026,** when Gerrit asked for the most suitable way to get the app to testers and ready for the stores. His own path above stays as he set it. This says how each group gets the app.

> **The Demo app goes out by hand. The real app goes out only through Google Play and TestFlight.**

The Demo app holds invented cattle, so nothing is lost if it is ever removed. The real app holds a farm's work. If its first copy comes from the store, nobody has to move to another copy later, and its name, ID and key stay free to change until then.

| Step | Who has it | Android | iPhone | Go on when |
| --- | --- | --- | --- | --- |
| 1 · Ignus plays, 4 January | Ignus and one more phone, invented cattle | Demo app, by cable from Gerrit's laptop | Not yet | He has tried the small day |
| 2 · Safety | Gerrit, Ignus and a few helpers, invented cattle | Demo app as a signed file, until the Google account is open. Then the **internal test**. | TestFlight, once the Apple account is open | The [safety checks](field-mvp-testing.md#step-1--safety-with-invented-cattle) pass |
| 3 · First farm, one week | Ignus and his father, real cattle | Real app through the internal test | The same app through TestFlight | The [week's checks](field-mvp-testing.md#step-3--one-week-on-the-farm) pass and they want to keep it |
| 4 · Adjust | The first farm keeps using it | An update through the same channel | The same | Every serious problem is repaired and nothing was lost in the update |
| 5 · Other testers | Two or three more farms, and others who want to help | **Closed test**, by email invitation | TestFlight, by email invitation | The [other testers' checks](field-mvp-testing.md#step-4--other-testers) pass |
| 6 · Beta | Anyone | **Open test**, found on Google Play | TestFlight public link | See [Beta](../3-beta/beta.md) |

**If the accounts are late, step 3 waits.** Real cattle also wait for backup, account deletion and the rest of the [list for real farm data](../../../architecture/sharing.md#before-real-farm-data), so the accounts are probably not the only thing it waits for.

**iPhone.** Apple keeps betas off the App Store itself. People install Apple's TestFlight app and open our link. A normal App Store listing comes with [production](../4-production/production.md).

### Why this and not another way

| Way | Costs | Limit | Verdict |
| --- | --- | --- | --- |
| **By cable from the laptop** | Free | The phone must be here | **Yes, for 4 January.** Google exempts it from its developer checks. |
| **Sending the file** | Free | Everyone installs each update by hand | **Yes, for the Demo app only,** by WhatsApp until Google Play takes over. Gerrit decided that on 27 December 2026. Once Google's checks reach South Africa, an unknown developer's app needs a one-time setup with a day's wait on each phone. |
| **Firebase App Distribution** | Free | 500 testers, a file stays 150 days | **No,** since 27 December 2026. It sends the whole file each time too, and they are still installed from outside the store. |
| **Google's free account for small groups** | Free, no ID | 50 phones, each added with a code | **No.** It only takes an ID that Android has never seen, and it leads nowhere that the store account doesn't. |
| **Google Play internal test** | 25 US dollars once | 100 people | **Yes, for the first farm.** Updates arrive by themselves, a new version within minutes. |
| **Google Play closed and open test** | Included | Lists of 2,000 people, then anyone | **Yes, for the other testers and the Beta.** |
| **Apple TestFlight** | 99 US dollars a year | 10,000 people, each version works 90 days | **Yes.** It is the only way to a public iPhone Beta. |

## What is hard to change later

| What | Until when it can change | Proposed |
| --- | --- | --- |
| **The app's name** | At any time in the stores, but farmers know it by then | Check that the name is free **before** the company, website and ID are made with it. See [the first founder step](#founder-steps-in-order). |
| **The app ID,** now `com.svd.stockman` | Until the first upload. After that it is a new app. An ID can't be used again at Google. | Settle it once, together with the name. Use the same ID on both stores. The Demo app keeps its own. |
| **The key that signs the Android app** | Until the first open test or production release. A new key probably means that testers must install again. | Let **Google make and keep** the key of the real app. Use our own key for the Demo app and for uploads. A lost upload key can be replaced, a lost app key can't. |
| **The kind of account** | An Apple app can only move to another account after a release on the App Store | A business account from the first day, as decided below |
| **Free to install** | Google never lets a free app become a paid one | Free to install. A subscription inside the app stays possible. |
| **Where the farm records are kept** | By making a new project and moving everything | Choose the region before the first real farm. None is in Africa. |

If the real app is ever given out as a file as well, download that file from Google Play, so that it carries the same key. Another key would make a farm remove the app and lose what was not sent.

## What the app still fails

Checked on 24 December 2026 in the code on `feature/ignus-version`. The full list with sources is in the [store research](../../../research/store-readiness.md#the-app-against-the-store-rules).

| Fails | Needed for | Who |
| --- | --- | --- |
| Aims at Android 15. Google asks for Android 16. | First Google upload | An agent. A newer Flutter does it. |
| Release builds are signed with a laptop's test key | Every shared file | Being prepared separately |
| No way to delete an account, in the app or on a web page | Closed test, TestFlight for outside testers | Gerrit chooses the design, then an agent. [Task](../../../../tasks/2026-12-24-account-for-the-stores.md). |
| No privacy policy, and no link to it in the app | Closed test, TestFlight for outside testers | An agent drafted it. Gerrit and Ignus check and publish it. |
| The app can't be used at all without an account | Probably Apple's review | Gerrit chooses. See [what to decide](#to-decide). |
| No password reset by email, and no support address | Other testers | An agent, after the business has a domain |
| The iPhone project has a sample ID, no icon, and supports iOS 12 while Apple asks for 13 or later | First iPhone upload | An agent. [Task](../../../../tasks/2026-12-24-store-build.md). |
| The farm photo needs a credit that people can see | Every shared version | An agent |

**Passes today:** the only Android permission is internet, there are no ads, no tracking and no analytics, everything sent is encrypted, Android makes no copy of the farm, and an email and password need no extra sign-in button from Apple.

## How long the outside waits take

Only what the parties publish themselves. The rest is unknown until we try.

| Wait | Published time | Starts when |
| --- | --- | --- |
| Registering a company | One to three working days, says a firm that sells this. Longer if the name is refused. | The name is chosen |
| D-U-N-S number | Apple says up to 5 working days, then 2 more to reach Apple. Google says up to 30 days. | The company exists |
| Google checks the business | Not published | The number is there |
| Apple checks the business | Not published | Number, website and work email are there |
| Google's review of a version | A few hours to 7 days, longer in exceptional cases. Plan a week. | Each upload that needs one, mostly the first ones |
| Apple's review for outside testers | Not published. The first version of the app is always reviewed. | First version for other testers |

**What that means.** If the name is settled in the first week of January, the number arrives between about the third week of January and the middle of February. The internal test can start after Google's own check, so not before late January. An existing company with a D-U-N-S number would save most of this.

**An iPhone app needs no Mac of our own.** GitHub lends Macs [free of charge to public projects](https://docs.github.com/en/actions/reference/runners/github-hosted-runners), and StockMan is public. An agent can already use one to see whether the iPhone app builds, without any Apple account.

## Business account

**Decided by Gerrit on 23 December 2026.** StockMan is published under a business account at both stores. The business holds the app for both founders and is the name shown on the App Store. The cost is that a registered business must exist first. A personal account would start sooner, but [Apple only moves an app to another account](https://developer.apple.com/help/app-store-connect/transfer-an-app/app-transfer-criteria/) after it has been released on the App Store, so a Beta could not move.

## Founder steps, in order

Only the founders can do these. Ignus runs most of the business side, and Gerrit takes this up with him when the time comes, not before about 4 January 2027. Opening accounts, paying, signing and agreeing to terms are always theirs.

1. **Settle the name.** Look for it on Google Play, on the App Store, in the [company names](https://www.bizportal.gov.za/) and among registered trade marks. The App Store can refuse a name that someone else holds. Ask an attorney if another farm app has the same or almost the same name.
2. **Choose the business.** Use one that exists, or register a new company. Agree who owns what before registering.
3. **Register it if it is new.** Government fees are R175 with a name, [paid on BizPortal](https://www.bizportal.gov.za/files/company_reg_guide.pdf). There are also yearly returns and an ownership filing.
4. **Request the D-U-N-S number.** Free, on Dun & Bradstreet's site. Don't pay another site for it. First [look whether the company already has one](https://developer.apple.com/enroll/duns-lookup/).
5. **Get a website and an email address** on the business's own domain. Apple refuses an empty site or a social media page. The privacy policy and the account deletion page go on it too. An agent can build the pages.
6. **Open the Google account** as an organisation. 25 US dollars, once. Google shows the business's name, address, email and phone number to the public.
7. **Open the Apple account** as an organisation. 99 US dollars a year. Whoever does it must be allowed to sign for the business.
8. **Settle the app ID** and make the app in both accounts. Accept Google's own key for the real app.
9. **Check and approve the [privacy policy](../../../store/privacy-policy.md)** and the [answers about data](../../../store/privacy-answers.md). Register the business's information officer, which the [Information Regulator](https://inforegulator.org.za/?p=7081) asks of small businesses too.
10. **Approve the [store texts and pictures](../../../store/store-listing.md),** then the exact version for each channel.
11. **Pay for the online service** before real cattle go in. Supabase asks [25 US dollars a month](https://supabase.com/pricing) for a project that doesn't pause and keeps a week of backups.

**Google's 12 testers for 14 days** are asked of personal accounts only. The rule doesn't name organisations. Check it again when the account is open. Invite 12 anyway if they are easy to find, because more farms find more problems.

## Building order

1. **[The foundation](mvp-build-plan.md).** Look, flow, setup and all 17 jobs on one phone, in small pieces. Gerrit put this first on 23 December 2026.
2. **Shared herd.** Sign-in, two people on one farm, sending when there is signal, handing over, and the rule for two phones.
3. **[Statistics](field-mvp.md#statistics-once-recording-is-right).** Only after recording passes its checks, because a wrong record gives a wrong number.
4. **What other testers need.** See the [list](field-mvp.md#ready-before-other-testers).

**On a real phone early.** None of Alpha's eight checks has been run on a phone yet. Try each piece on one. A local install is enough, so the foundation does not wait for the store accounts.

## Work that can start now

None of this needs a store account. The app work needs Gerrit's yes first, and comes after Ignus's version.

1. **Move to a newer Flutter** and build a store file, then try the iPhone app on GitHub's Mac. [Task](../../../../tasks/2026-12-24-store-build.md).
2. **Design how someone deletes their account,** with the privacy link and the password reset. Plan first, then three versions. [Task](../../../../tasks/2026-12-24-account-for-the-stores.md).
3. **Correct the drafts:** the [privacy policy](../../../store/privacy-policy.md), the [answers about data](../../../store/privacy-answers.md) and the [store texts](../../../store/store-listing.md).

## To decide

- **Is the app's name final?** It decides the company name, the domain, the ID and the listing.
- **Must people make an account before they can look around?** Apple wants an app to work without one unless accounts are a real part of it. Here a farm stays on the phone until someone is invited. Suggested: the sample farm opens without an account, and an account is asked for when someone starts their own farm. This changes the opening screens, so it goes through a design round.
- **Phones only, or iPads too?** Suggested: phones only for the Beta. Apple then asks for no iPad pictures.
- **What happens to the work of someone who deletes their account on a shared farm?** Suggested: the farm keeps the work without their name. See the [task](../../../../tasks/2026-12-24-account-for-the-stores.md).

Back to [what the field MVP is](field-mvp.md).
