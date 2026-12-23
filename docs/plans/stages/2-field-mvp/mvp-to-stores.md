---
title: From the first farm to the app stores
summary: The steps from one farm's week to a Beta that anyone can get, and which store work has to start early.
status: draft
share: true
updated: 2026-12-23
---

# From the first farm to the app stores

**The goal is a Beta on the app stores that farmers can actually get.** On 23 December 2026 Gerrit set this path: Ignus and his father test the MVP on their farm, it is adjusted after a week, other testers join, then the Beta opens. **Proposed.** The details below.

## The path

| Step | Who has it | How they get it | Go on when |
| --- | --- | --- | --- |
| 1 · Founders | Gerrit and Ignus, invented cattle | Google internal test and TestFlight | The [safety checks](field-mvp-testing.md#step-1--safety-with-invented-cattle) pass |
| 2 · First farm, one week | Ignus and his father, real cattle | The same | The [week's checks](field-mvp-testing.md#step-3--one-week-on-the-farm) pass and they want to keep it |
| 3 · Adjust | The first farm keeps using it | An update through the same channel | Every serious problem is repaired and nothing was lost in the update |
| 4 · Other testers | Two or three more farms, and others who want to help | Google closed test and TestFlight by invitation | The [other testers' checks](field-mvp-testing.md#step-4--other-testers) pass |
| 5 · Beta | Anyone | Google open test, found on Google Play. TestFlight public link for iPhone. | See [Beta](../3-beta/beta.md) |

**Use the store channels from the first step.** The farm then installs and updates the app the same way as everyone after it, and each update is a rehearsal for the Beta. Sending app files by hand would have to be replaced later. Google also plans to extend its [developer checks](https://android-developers.googleblog.com/2026/06/android-developer-verification.html) for apps installed outside stores to all countries in 2027.

**iPhone.** Apple keeps betas off the App Store itself. People install Apple's TestFlight app and open our link. A normal App Store listing comes with [production](../4-production/production.md).

## Working back from the Beta

| Needed for | What | Why it has to start early |
| --- | --- | --- |
| Any test channel | Developer accounts at Google and Apple | A business account needs a D-U-N-S number, a free business ID. Google says it can take up to 30 days. Apple also asks for a website and an email address on the business's own domain. |
| Any test channel | The permanent app ID, signing keys and a separate live database | The ID cannot change after the first upload. The iPhone project still has a sample ID. |
| First Android upload | Android 16 as the target version | Google requires it for new apps. The last build tools checked still aimed at Android 15. |
| First iPhone upload | A Mac, or a build service that has one, with Xcode 26 | An iPhone app cannot be built on Windows. |
| Other testers | Privacy policy, Google's Data safety form, account deletion, a way to ask for help | Google asks for the form from the closed test on. Apple checks the first build that goes to outside testers. |
| Beta | Public store page, pictures, support, restore and rollback practised | Strangers arrive without warning. |

Sources and check dates are in the [store research](../../../research/store-readiness.md#starting-the-store-work-early).

## Business account

**Decided by Gerrit on 23 December 2026.** StockMan is published under a business account at both stores. The business holds the app for both founders and is the name shown on the App Store. The cost is that a registered business must exist first. A personal account would start sooner, but [Apple only moves an app to another account](https://developer.apple.com/help/app-store-connect/transfer-an-app/app-transfer-criteria/) after it has been released on the App Store, so a Beta could not move.

Only the founders can do these, in this order. They can run while the MVP is being built. Ignus runs most of the business side, and Gerrit will take this up with him when the time comes, not before about 4 January 2027.

1. **Choose the business.** Use one that exists, or register a new company. Agree who owns what before registering.
2. **Register it if it is new.** Government fees are R175 with a name, [paid on BizPortal](https://www.bizportal.gov.za/files/company_reg_guide.pdf). One registration firm says it often takes [one to three working days](https://www.govchain.co.za/blog/how-to-register-a-company-directly-with-cipc), longer if the name is refused. It also lists yearly returns and an ownership filing.
3. **Get a website and an email address** on the business's own domain. Apple asks for both.
4. **Request the D-U-N-S number.** It is free. Apple says about a week, Google says up to 30 days.
5. **Open both accounts.** Apple costs 99 US dollars a year. Google charges once.
6. **Settle the permanent app ID** before the first upload.

Google's rule of 12 testers for 14 days names personal accounts only. Check it again when the account is open. Invite 12 anyway if they are easy to find, because more farms find more problems.

## Building order

**Proposed.** Build the risky part first, and let Gerrit and Ignus try each part.

1. **Shared herd.** Sign-in, two people on one farm, [groups and the camps they are in](field-mvp.md#groups-and-camps), [bringing in the farm's cattle](field-mvp.md#quick-and-easy-start), sorting them into groups, the herd list and animal card in the [new design](../../../design/mockups/stockman-design/README.md), records that survive without signal and reach the other phone.
2. **Sessions.** The herd book list and popup, several jobs, finish, export and handing over.
3. **Cattle that come and go.** Birth, death, buy, sell, move a group, change an animal's group, new tag, missing, and the rule for two phones.
4. **The other jobs.** Treat, dip, count, and the jobs that fit a session.
5. **[Statistics](field-mvp.md#statistics-once-recording-is-right).** Only after recording passes its checks, because a wrong record gives a wrong number.

**On a real phone early.** None of Alpha's eight checks has been run on a phone yet. Put part 1 on one as soon as it runs, and run the [one-phone checks](field-mvp-testing.md#one-person-one-phone) at the end of part 2. A local install is enough, so this does not wait for the store accounts.

Sharing comes first because everything else is saved through it. If it fails, it is cheaper to know before 17 jobs rest on it.

Back to [what the field MVP is](field-mvp.md).
