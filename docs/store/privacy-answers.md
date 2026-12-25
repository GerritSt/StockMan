---
title: Answers about data for both stores (draft)
summary: What the app sends and keeps, taken from the code, and what to fill in at Google and Apple.
status: draft
share: true
updated: 2026-12-24
---

# Answers about data for both stores

> **Draft.** Taken from the code on `feature/ignus-version`, commit [4669096](https://github.com/GerritSt/StockMan/tree/4669096fa98d8303866d81830a573764173b3a5c/stockman), on 24 December 2026. The founders give these answers in their own name, so read them again against the exact version that is uploaded.

## What the app really does

| What | On the phone | Sent online | Where in the code |
| --- | --- | --- | --- |
| Name and email | In a small file, until sign-out | When someone makes an account or signs in | `account/supabase_account.dart` |
| Password | Not kept by the app | When someone makes an account or signs in. Supabase keeps a scrambled form. | The same |
| Sign-in token | Kept by the Supabase package | With each contact | `main.dart` |
| Farm, people, cattle, groups, camps, sessions, results, typed reasons | In the farm's own files. They stay after signing out. | **Only after the first person is invited.** Then everything of that farm. | `storage/farm_files.dart`, `sharing/farm_sharing.dart` |
| A made-up number for the person and for the phone, new for each farm | In every record | With the records | `farm/record.dart` |
| Feedback | Not kept | Not to us. The phone asks which app to send it with. It holds the text and the app's version. | `screens/people/feedback.dart` |
| Excel, Word and printed files | Where the person saves them | Never by the app | `output/`, `main.dart` |
| Photos that someone takes or chooses: of cattle, the farm, themselves, and a vet's report | In the farm's own files. Removing one only hides it. The place where it was taken is left out, but not yet from a vet's report. | **Only after the first person is invited.** Then to everyone on that farm. | `farm/photos.dart`, `farm/vet_visit.dart` |
| Location, contacts, microphone | Not used | Never | One Android permission: internet. The phone's own camera takes a photo. |
| Adverts, analytics, crash reports | None in the packages it uses | Never | `pubspec.yaml` |

**What the service keeps when an account is deleted:** the farm's records, with the person's made-up number and their name inside them. No function to delete an account exists yet. See the [task](../../tasks/2026-12-24-account-for-the-stores.md).

## Google · Data safety

Google counts data as collected when it leaves the phone. Data that a service handles for us, such as Supabase, does not count as shared. Neither does what a person sends on purpose.

| Question | Answer |
| --- | --- |
| Does the app collect or share data of the listed kinds? | Yes, it collects |
| Is all of it encrypted on its way? | Yes |
| Can people ask to have it deleted? | Yes, **once deletion works.** Until then the answer is no, and the closed test can't open. |
| How do people make an account? | Email and password |

| Kind of data | Collected | Shared | Must they give it? | Why |
| --- | --- | --- | --- | --- |
| Name | Yes | No | Yes | App functionality, account management |
| Email address | Yes | No | Yes | App functionality, account management |
| User IDs | Yes | No | Yes | App functionality, account management |
| Other user-generated content: the farm's records | Yes | No | No, only when a farm is shared | App functionality |
| Device or other IDs: the made-up number for each phone | Yes, to be safe | No | No, only when a farm is shared | App functionality |
| Everything else, such as location, contacts, health, money, app activity, crash logs | No | No | | |

## Google · the other forms

| Form | Answer |
| --- | --- |
| Adverts | None |
| Sign-in details | Needed. See [the reviewer's account](#an-account-for-the-reviewers). |
| Who it is for | 18 and older |
| Health apps | No health features. The medicine in the app is for cattle. |
| Financial features | None |
| Content rating | Fill in truthfully as a business tool: no violence, no public chat, no gambling. People on one farm see each other's names and typed reasons, so say yes if it asks whether users share content with each other. |
| Government app, news | No |

## Apple · App Privacy

| Kind of data | Linked to the person | Used to track | Why |
| --- | --- | --- | --- |
| Name | Yes | No | App functionality |
| Email address | Yes | No | App functionality |
| User ID | Yes | No | App functionality |
| Other user content: the farm's records | Yes | No | App functionality |

- **Tracking:** no. The app doesn't need Apple's tracking question.
- **The made-up number for each phone** is about a farm's files, not about the device itself. We count it under User ID. Check this reading with Apple's words when filling in the form.
- **Customer support:** add this kind if people can write to us from inside the app later.
- **Encryption:** only the ordinary kind for internet connections.
- **Age rating:** the same facts as for Google.

## An account for the reviewers

Both stores open the app themselves and need to get past the sign-in.

1. Make one account on the live service with an address on our own domain. Give its password only in the stores' own forms, never in this public project.
2. Sign in once and open the **sample farm,** share it, and leave one session half done. A shared farm comes back on the reviewer's phone after signing in. One that was never shared doesn't.
3. Write in the notes, in English: "This is a record book for cattle farmers. All cattle in this account are invented. Open Work to continue the session. Weigh 0017 and confirm its vaccination. The app works without internet after signing in."
4. Offer a second account with the profile **Worker,** because a worker sees fewer pages.
5. The service must be on during the review. A free project pauses after a week without use.

## When to read this again

Before every upload that adds a package, a permission, photos, email, crash reports, loading a list with AI, or payments.
