---
title: Stage 4 · How production is tested
summary: Test the signed store build, rehearse a bad update and widen access in steps.
status: draft
share: true
updated: 2026-12-22
---

# How production is tested

**Proposed.** Test the exact package that customers will install, then release it in steps and watch each one.

| Step | What happens | Go on when |
| --- | --- | --- |
| 1 · Release candidate | Run every earlier check on the signed store package, on ordinary phones. | All pass on that one build. |
| 2 · Bad day rehearsal | Practise a failed update, a lost phone, a restore from backup and a rollback. | Records match before and after each one. |
| 3 · A stranger tries it | Someone new to StockMan installs it, sets up a farm, finishes a session and asks support one question. | They finish without a founder. |
| 4 · Store review | Submit with sample data for the reviewer. | The store approves the build and Gerrit approves the release. |
| 5 · Small first group | Release to a small share of customers. | Failures and support requests have been reviewed. |
| 6 · Wider release | Open access in further steps. | Gerrit approves each one. |

**Deaths and sales** need their own check in step 1. Record one death and one sale. Both animals must drop off the next session's list and keep their history. Loading the farm's spreadsheet again must not bring them back.

**Pause immediately** for lost data, wrong animals, exposed records or false treatments.

## Store checklist

All items are pending. Check the [platform evidence and links](../../../research/store-readiness.md) again when preparing a submission.

- **Both platforms.** Confirm the publishing business, developer access, permanent IDs, signing and versioning. Keep demo and development data out of the production build. Test the actual signed package on ordinary devices. Provide original artwork, accurate screenshots, description, age and content ratings, support and reviewer access with safe sample data.
- **Privacy and accounts.** Inventory data sent by the app and its SDKs. Minimise permissions and explain their use. Publish the policy, complete the applicable privacy disclosures and test account deletion, including the Play web route. Explain which business records remain and why. Test that removing access keeps other users' records private.
- **Google Play.** Confirm target API and native library compatibility. Sign an Android App Bundle with the upload key and configure Play App Signing. Use internal testing for installation first. Complete Data safety for the closed track. Check which developer account rules apply before scheduling production access.
- **Apple.** Confirm the bundle identifier, signing team and required SDK on macOS. Exercise the release build on iPhone, verify permission descriptions, privacy declarations, login and deletion. Allow time for external TestFlight review and separate App Review.

Back to [what production is](production.md).
