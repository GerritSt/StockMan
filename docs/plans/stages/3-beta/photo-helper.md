---
title: Stage 3 · The photo helper
summary: One camera at the top of every page that reads a photo and keeps the rest, what the farmer checks, and what still waits for the trial.
status: draft
share: false
updated: 2026-12-25
---

# The photo helper

**Nothing is built.** On 25 December 2026 Gerrit wrote: "lets get designing on a in app foto helper". The same day he picked how the farmer checks a photo: [Beside](../../../design/mockups/2026-12-25-photo-helper/README.md#result), with the photo above the form. He also picked the name [Show StockMan](../../../design/mockups/2026-12-25-show-stockman/README.md#result), a place [at the top of every page](../../../design/mockups/2026-12-25-camera-opens/README.md#result), a camera on the full screen, and that photos it can't read are kept too. Its sign is [the ear tag](../../../design/mockups/2026-12-25-what-a-photo-says/README.md#result), the same size as the search sign.

**Not settled:** how the AI turns a photo into records. He wants that less "in a box", in stages, with the backend talked through. **Decided on 26 December:** the AI only proposes, and the farmer saves. The rest of the proposal is in [the stages and backend](photo-backend.md). The [kinds of photos](photo-kinds.md) are examples of what can turn up.

**One camera for anything the farmer can see.** He takes a photo of a medicine label or a page with weights. StockMan fills in the record, and the farmer checks it before anything is saved.

## What Gerrit said

- "a general place where fotos can be taken [...] and then it is parsed, analyzed and stored in the correct place and the correct contextual actions are taken"
- AI works "in the backend", and not "as a main marketing point"
- The camera "should somehow show to the farmer that he can use this photo function for anything visual, any help he needs that he can see", and activities should remind him of it: "for example be used for vaccine products or weighing or importing old notes"
- A chat helper in the same place, and a photo straight to a vet, come in the future

The [research](../../../research/photo-help.md#gerrits-direction) has his full words. **Everything below is Claude's suggestion.** He picked Beside, the name, the place at the top, the full screen and keeping other photos. Nothing more is decided.

## What the farmer does

1. **Tap the camera** at the top of any page. The first time it says what it is good for, and after that it opens at once. A photo that is already on the phone, such as one from WhatsApp, works too.
2. **See what it found.** One photo can hold several things. Each has its own line that says where it goes, and can be left out.
3. **Check it.** The photo stands on top, and below it the same form as when the farmer types. The photo moves to the line that he taps.
4. **Save.** The button says what it saves, such as Save 38 weights. The whole photo can be taken back.

**Reminders inside activities** stand where the typing starts: a new bottle, Add a product under Medicine, weighing, and old weights under Add cattle.

**Anything else can be kept,** with an animal, a camp or the farm and in his own words, and sent on to his vet. He said yes to this on 25 December. It needs no AI. The camera never says what is wrong with an animal.

## The choices

| Choice | Suggested | Why |
| --- | --- | --- |
| **Name and place** | **Picked:** Show StockMan, a camera at the top of every page | He wants it "from all over the app", without "to much extra visual space". |
| **First photos** | **His choice:** medicine, and a list with cattle tags and "potential weights" | Every new bottle asks for its batch and expiry again. With weights the app knows the tags and the earlier weights, so it can catch mistakes. |
| **Who may use it** | Farmer and foreman | The farmer says yes to sending photos, once for the farm. |
| **Days no slaughter** | The farmer always types them | A wrong number can send meat with medicine in it to slaughter. When the photo says something else, the app asks to look again. |

## When something is not right

| What happens | What the farmer sees |
| --- | --- |
| **A value can't be read** | Its place stays empty. The app never guesses. |
| **The app doesn't know what the photo is** | "What is this?" with Medicine label, Page with weights and Something else. Something else is not read, and he can keep it. |
| **A tag that isn't in the herd or stands twice, or an odd weight** | The same questions as with a list from Excel. The rest can be saved, and the questions wait under Needs attention. |
| **A wrong number that looks right** | The real danger, because nothing marks it. The farmer reads down the page beside the photo. The photo stays with the record, and all of it can be taken back later. |
| **No signal** | The photo waits under Needs attention. It is read when there is signal, and then waits there to be checked. Typing always works. |
| **A photo of a sick animal** | No name of a disease and no treatment, for the [reasons in the research](../../../research/photo-help.md#a-sick-animal). Sending a photo to the farmer's own vet is a separate feature that needs no AI. |

## What the farmer is told

Once, before the farm's first photo is sent:

> StockMan sends your photos to an AI service of [company], outside South Africa, to read them. It may keep them for up to 30 days. Leave out people, ID numbers and phone numbers. You can always type it yourself.

- **It says AI here in plain words** and nowhere as a selling point.
- **It comes before the first photo and not for each kind,** as the research suggested first. The app only knows the kind after the photo was sent.
- **The farmer can switch it off** on the profile.
- Someone who knows the law checks these words before real farms use it.

## What waits for the trial

The [trial](../../../research/photo-help.md#try-it-before-building) with 35 invented photos has not run. The button, the check and the waiting stay the same whatever comes out, so the design can go ahead.

| If the trial shows | Then |
| --- | --- |
| Pages are read badly | Only the label goes in |
| Labels are read badly too | It is not built |
| The app sorts photos badly | The farmer first taps what it is |
| Which company reads best | Its name, how long it keeps a photo and the price are filled in |

A pass on invented photos is not enough. Real handwriting and real bottles come after it.

## The three ways to check

He picked the first, for farmers and as his own favourite:

1. **Beside the photo.** The photo on top and the filled form below it, like the forms that are there.
2. **On the photo.** What was read stands on the farmer's own page. A tap on a value changes it.
3. **One at a time.** One animal or field in large letters, with that piece of the photo above it.

## When

| Step | When |
| --- | --- |
| How to check | [Beside](../../../design/mockups/2026-12-25-photo-helper/README.md#result), picked on 25 December |
| Name, place and opening | [Show StockMan, at the top, full screen](../../../design/mockups/2026-12-25-camera-opens/README.md#result), picked on 25 December |
| The sign, the help page, and several things on one photo | [The ear tag](../../../design/mockups/2026-12-25-what-a-photo-says/README.md#result), picked on 25 December. The other two are nearly right, and he didn't say what is missing |
| The stages and the backend | [Proposed on 25 December](photo-backend.md). It only proposes, decided on 26 December |
| The trial | Before 4 January, if Gerrit wants to run it |
| Look at three bottles and one written page with Ignus | 4 January |
| Build and test, estimated at [10 hours for the first prototype](photo-backend.md#the-stages) | After 4 January, on Gerrit's "Build it" |

**It stays out of Ignus's version.** It needs a server part and a message about privacy, and nobody knows yet how well it reads. If the trial passes, a label could be ready to try on Gerrit's own phone in the week of 11 January. That is an estimate and not a promise. A paid account for the app is a separate yes.

## Later

Herd lists on paper, reports of the vet, sale slips, rain pages, photos of animals, and the chat helper.

## For the builder

- **Keeping a photo is not reading it.** A farm that says no to sending photos can still keep them. A photo that the farmer chooses to keep before it is read is not sent.
- **A page with weights is saved like [old weights](../2-field-mvp/old-weights.md):** one record for each weighing day, with the same questions. Build it after that is in.
- **A label becomes a product and its bottle.** The batch and expiry belong to the bottle and not to the product, so they are offered at the next session with it.
- **The app calls one function on the server,** as in [the backend](photo-backend.md#the-backend). The key of the AI company stands there and never in the app or this repository. The function checks who asks and how many photos the farm used, and keeps no copy.
- **Photos are made smaller to 1600 dots today,** at a quality chosen for the vet's report. The trial should say if small handwriting needs more.
- **OpenRouter can be asked per photo to use only services that [don't keep it](https://openrouter.ai/docs/guides/features/zdr)** (read on 25 December from a copy of 5 November). It is then a second company that handles the photo, so the message has to name it. Decide after the trial.

Back to [what Beta is](beta.md).
