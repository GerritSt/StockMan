---
title: Stage 3 · How Beta is tested
summary: Repeat the safety checks on the store build, let a stranger try it, then open it to anyone.
status: draft
share: true
updated: 2026-12-23
---

# How Beta is tested

**Proposed.** The first farm and the other testers have used the app in the [field MVP](../2-field-mvp/field-mvp-testing.md). Beta adds people we do not know. A mistake with three farms can be put right by phone. A mistake with strangers may never be reported.

| Step | What happens | Go on when |
| --- | --- | --- |
| 1 · Safety | Repeat the field MVP safety checks on the store build. Practise a failed update, a lost phone, a restore and a rollback. | Everything passes on that one build. |
| 2 · A stranger tries it | Someone new installs it, sets up a farm, finishes a session and asks support one question. | They finish without a founder. |
| 3 · Open | Open the Google test and the TestFlight link. Review failures and support requests every week. | The end conditions agreed before opening are met. |

## Checks

| Check | Proposed pass condition |
| --- | --- |
| Updates | An update with work waiting to upload loses nothing. |
| Recovery | A farm gets its records back on a replacement phone using only the app and the normal support route. |
| Privacy | A new sign-up sees no other farm. A report for one owner contains only that owner's cattle, also when tags repeat. |
| Leaving | A farm exports its records and has its account deleted. |
| Deaths and sales | Record one death and one sale. Both animals drop off the next session's list and keep their history. Loading the farm's spreadsheet again does not bring them back. |
| Support | Requests for help were resolved through the ordinary route. |
| Return, after opening | New farms come back for a second session. Set the target before opening. |

## Store checklist

All items are pending. Some are due earlier, for the [test channels of the field MVP](../2-field-mvp/mvp-to-stores.md#working-back-from-the-beta). Check the [platform evidence and links](../../../research/store-readiness.md) again when preparing a submission.

- **Both platforms.** Confirm the publishing business, developer access, permanent IDs, signing and versioning. Keep demo and development data out of the public builds. Test the actual signed package on ordinary devices. Provide original artwork, accurate screenshots, description, age and content ratings, support and reviewer access with safe sample data.
- **Privacy and accounts.** Inventory data sent by the app and its SDKs. Minimise permissions and explain their use. Publish the policy, complete the applicable privacy disclosures and test account deletion, including the Play web route. Explain which business records remain and why. Test that removing access keeps other users' records private.
- **Google Play.** Confirm target API and native library compatibility. Sign an Android App Bundle with the upload key and configure Play App Signing. Use internal testing for installation first. Complete Data safety for the closed track. Check which developer account rules apply before scheduling production access.
- **Apple.** Confirm the bundle identifier, signing team and required SDK on macOS. Exercise the release build on iPhone, verify permission descriptions, privacy declarations, login and deletion. Allow time for external TestFlight review and separate App Review.

## Store limits to plan around

- **Google's 12 testers.** Personal developer accounts created after 13 November 2023 must run a closed test with at least 12 testers for 14 days in a row before the public test is available. StockMan will use a [business account](../2-field-mvp/mvp-to-stores.md#business-account), which the rule does not name. Check again when it is open.
- **Apple's 90 days.** Each TestFlight build stops working after 90 days. Send a new one well before that, so no farmer is left with unsent work in an expired app.
- **Private feedback only.** Google testers cannot leave public reviews on a test version. Collect feedback on purpose.

Sources and dates are in the [store research](../../../research/store-readiness.md#public-beta-rules).

## Stop and repair if

A record is lost, lands on the wrong animal or is visible to another farm, or a dose appears that nobody confirmed. Stop new sign-ups and warn every farm on that build, not only the one that found it.

Keep farm records, names and feedback in private notes. Back to [what Beta is](beta.md).
