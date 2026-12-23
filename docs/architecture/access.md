---
title: Who can work on each farm?
summary: Review the proposed roles against a two-farm business and a shared phone.
status: draft
share: true
updated: 2026-12-21
---

# Who can work on each farm?

**Agreed.** A farming business holds the account and its people sign in individually. **For review.** The permissions below are one way to implement it.

StockMan must support managers and cattle kept for other owners. In this proposal the account administrator handles business access and billing. A farm manager handles livestock work within assigned farms. A cattle owner can be recorded without signing in. Never infer access from a matching name, tag or owner record.

**Profiles come later.** On 23 December 2026 Gerrit chose a starting point that is looser than the table below. Farmer and foreman have the same permissions. A worker can start sessions and work with the cattle. See [profiles in the Beta](../plans/stages/3-beta/beta.md#profiles-for-farmer-foreman-and-worker).

## Try this example

One business runs North and South. Another runs East. All three have a cow tagged 0017. A recorder assigned to North should find exactly one match. An administrator of the first business should find two, with each farm clearly identified. Nobody gains access to East by recognising the tag.

| Capability | Account administrator | Farm manager | Recorder | Reader |
| --- | --- | --- | --- | --- |
| View cattle | All business farms | Assigned farms | Assigned farms | Assigned farms |
| Record work | Yes | Assigned farms | Assigned farms | No |
| Amend a locked job with a reason | Yes | Assigned farms | Request review | No |
| Manage access or billing | Yes | No | No | No |
| Erase history | No | No | No | No |

Each farm assignment must belong to an active business membership. A manager can work for more than one business through separate memberships. Changing the selected business must also switch the cached lists, drafts and pending uploads. A manager leaving one business keeps only their other authorised access.

For the MVP, external owners receive a report from the manager without a StockMan login. A farm-wide reader role would expose other people's cattle. Test that each owner's file contains only their own animals, including when tags repeat. Until that filter exists, keep mixed-herd exports internal.

## Who sets verification?

The farm owner can change the [verification level](../features/verification.md) for each activity. It applies to everyone recording that activity on that farm, including the owner. Recording permission or owning some of the cattle does not confer this authority. How the signed-in farm owner is identified in the role model remains open.

## Recording an activity session

[One member at a time](../adr/0008-single-recorder.md) records across all jobs in the session. A prepared phone can resume offline within its authorised period. Other members can review permitted results or record in separate sessions. Recheck the active recorder and current permissions on upload and closure. Keep unsent work under its original identity. Correction and recovery rights still need review.

## Groups and relatives

A group stays within its farm. Check permission on both groups when moving an animal and verify the destination camp before moving a whole group. A change of group or camp leaves ownership and access unchanged.

When showing family trees, apply farm permissions to every relative. A link to a bull on another farm does not grant access to that farm. Test that a restricted user cannot find hidden relatives by searching, counting offspring or exporting the tree.

## Decisions for the founders

- Does a worker ever need to move animals between farms? Who confirms receipt?
- Which corrections can the recorder make without a manager? What should the original author see?
- Do people share a phone? How long can a device be out of signal before it must verify access again?

## Operational safeguards proposed

The first account administrator should be created atomically with the business. An invitation should identify a recipient and expiry, then bind a verified user on acceptance. Prevent removing the last active administrator. For an account handover, grant and verify the successor before revoking access. Record the actor, scope and time for every grant or revocation.

The device should display the active farm and pending count. Signing out hides unsent work from the next operator. A rejected upload stays recoverable for its original account and requires review. An offline phone cannot learn of a remote revocation until it reconnects or its cached authorisation expires.
