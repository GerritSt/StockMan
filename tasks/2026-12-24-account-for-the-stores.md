---
title: Let people delete their account, read the privacy policy and reset a password
status: todo
phase: Design
who: Claude, reviewed by Gerrit
estimate: 9
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to start setting up the way to testing and the app stores
---

**A plan to discuss, not approved for building.** Both stores refuse an app for outside testers without these. New screens follow the [design rules](../docs/design/rules.md): Gerrit sees the plan first, then three working versions. It comes after Ignus's version of 4 January. Why it is needed stands in the [path to the stores](../docs/plans/stages/2-field-mvp/mvp-to-stores.md#what-the-app-still-fails).

## What has to be there

1. **Delete my account,** easy to find in the profile. It says what goes, what stays and how long it takes, and offers to export first. It is done inside the app, not by email or phone.
2. **A web page** where someone without the app can ask for the same. Google wants a link to it.
3. **Privacy policy,** one tap from the page where an account is made and from the profile.
4. **Forgotten password** and a **support address.** They need the business's domain and an email service.
5. **A visible credit for the farm photo,** or a photo that needs none.

## Deleting an account · proposed behaviour

| Situation | What happens | Why |
| --- | --- | --- |
| The farm is only on this phone | After a clear warning and an offer to export, the account and the farm's files on this phone are deleted | Nobody else needs them |
| Others are on the farm | The account goes. The work stays without the person's name, for example as **Someone who left**. | The weights and treatments are the farm's records of its cattle |
| The person is the only farmer on a shared farm | First choose another farmer, or delete the farm for everyone after a second warning | A farm always needs a farmer |
| Several farms | The same questions for each farm, on one page | One account can be on more than one farm |
| No signal | Refused with the reason. Nothing is half done. | The account is online |
| Work that was not sent yet | Say so. Send it first, or delete it knowingly. | It would be lost |

**Apple's own words go further.** It [says](https://developer.apple.com/support/offering-account-deletion-in-your-app/) people expect that what they shared with others is deleted too. Keeping a farm's treatment records without the name is our reading, and the reviewer may ask. Explain it in the app, in the policy and in the review notes.

## What is hard about it

- **The name stands inside the records,** and a record is never rewritten, on the phones or in the service. So the service needs one narrow function that takes a person's name out of the farm's records, and the other phones need to learn it at their next contact.
- **The farm record gets a new kind of line,** "this person's name was taken away". Older apps don't know it. That is a change to the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).
- **The service already keeps the records** when an account goes, because the link to the account becomes empty. Try on a throwaway Supabase project whether a function may delete the account itself.
- **Backups** still hold it until they run out. The policy must give that number of days.
- **Files on other phones** and exports that were sent earlier can't be called back. Say so.

## Questions for Gerrit

1. On a shared farm, does the work stay without the name? Suggested: yes.
2. Can people look around the sample farm before making an account? Suggested: yes. Apple's rule 5.1.1(v) makes this more than a nicety. It changes the opening pages, so draw it in the same round.

## Done when

With invented people on a throwaway service: Ben deletes his account on a farm he shares with Anna. His sign-in stops working, his name and email are nowhere in the service, Anna's phone no longer shows his name, and every weight is still there. Carl deletes an account with a farm only on his phone, and its files are gone. Anna, the only farmer, is asked first. Without signal nothing changes. The same works from the web page.
