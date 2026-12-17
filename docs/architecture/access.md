---
title: Who can work on each farm?
summary: Review the proposed roles against a two-farm business and a shared phone.
status: draft
share: true
updated: 2026-12-17
---

# Who can work on each farm?

**Agreed.** A farming business holds the account and its people sign in individually. **For review.** The permissions below are one way to implement it.

## Try this example

One business runs North and South. Another runs East. All three have a cow tagged 0017. A recorder assigned to North should find exactly one match. An owner of the first business should find two, with each farm clearly identified. Nobody gains access to East by recognising the tag.

| Capability | Owner | Recorder | Reader |
| --- | --- | --- | --- |
| Read animals and observations | All farms in that business | Assigned farms | Assigned farms |
| Record an observation | Yes | Assigned farms | No |
| Correct a record with a reason | Proposed | Request a correction | No |
| Manage access and subscription | Proposed | No | No |
| Erase history | No | No | No |

Membership by itself gives a non-owner no access to cattle. A person can have different permissions per farm. A revoked member loses access across that business, even if old farm assignments remain. A farm assignment alone cannot restore a suspended membership.

## Decisions for the founders

- Does a worker ever need to move animals between farms? Who confirms receipt?
- Which corrections can the recorder make without an owner? What should the original author see?
- Do people share a phone? How long can a device be out of signal before it must verify access again?

## Operational safeguards proposed

The first owner should be created atomically with the business. An invitation should identify a recipient and expiry, then bind a verified user on acceptance. Prevent removing the last active owner. For an ownership handover, grant and verify the successor before revoking access. Record the actor, scope and time for every grant or revocation.

The device should display the active farm and pending count. Signing out hides unsent work from the next operator. A rejected upload stays recoverable for its original account and requires review. An offline phone cannot learn of a remote revocation until it reconnects or its cached authorisation expires.
