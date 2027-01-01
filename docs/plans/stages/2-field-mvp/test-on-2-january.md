---
title: Stage 2 · The test on 2 January
summary: The checks of Ignus's version as one walk with two Android phones, and what the computer checks first.
status: living
share: true
updated: 2027-01-01
---

# The test on 2 January

The checks F1 to F15 in the [release record](../../release.json) decide whether Ignus gets this version on 4 January. **Every one has to pass on the same file.**

**On 2 January, take the copy that is made on the evening of 1 January.** This page then names it. **Until then `mvp.13` is there to try:** all steps below fit it. Older copies still have a profile where the steps say the gear. Choose **English** on its first page for this walk, because the steps name the English buttons. It has all seventeen common jobs, sign-in with Google, loading a list from Excel, the visit of the vet, the simple features and old weights. The common jobs get five more checks, F16 to F20, which are steps 25 to 36 below. The newer parts are steps 37 to 53. [All its automatic tests pass](../../../releases/v1.0.0-mvp.9.md). Signing in with Google worked on Gerrit's own phone on 27 December. Step 2 stays, because the walk takes a new copy and a second phone.

**Checked on the morning of 1 January: nothing in the app has changed since `mvp.13`.** A copy made tonight would be the same app with a higher number. So `mvp.13` can be the copy for this walk, unless something still goes into the app today. Gerrit chooses. That evening a computer [walked the steps on it](../../../releases/v1.0.0-mvp.13.md#the-walk-of-2-january-played-on-the-computer) in the order of this page, and nothing failed.

**Eight older files stay ready.** `mvp.12` is the same app with the plain bull as its icon.

| When this fails on the phones | Use |
| --- | --- |
| Only the settings, or a photo of cattle or a person that opens large | `mvp.11`, the same app with the profile of before |
| Only the way the photo of the farm opens, step 54, or a medicine text in Afrikaans | `mvp.10`, the same app without those |
| Only the photos, steps 54 to 56, or the Afrikaans | `mvp.9`, the same app without those |
| Only the old weights, steps 51 to 53 | `mvp.8`, the same app without those |
| Only one of the simple features, steps 41 to 50 | `mvp.7`, the same app without those |
| Only the Excel list or the visit of the vet, steps 37 to 40 | `mvp.6`, the same app without those two |
| One of the other fifteen jobs, steps 25 to 36 | `mvp.2`, which only weighs and vaccinates |

- **An agent that built none of the app** first does everything a computer can do. It follows [how a release is tested](../../release-stages.md#3-test), makes the fixed copy and writes the report.
- **Gerrit** then does the walk below, with two Android phones. Allow about an hour and a half.

First do the [three steps before 2 January](before-4-january.md). Use invented cattle only.

## Have this ready

1. **Phone A is the phone that never had StockMan Demo.** The steps name cattle and weights of an untouched sample farm, and StockMan makes that farm only once for each account on a phone. **Try a sample farm** opens the old one again, with everything you changed in it.
2. **Phone B is the phone that has StockMan already.** Before step 17, tap the gear, then your name, and **Sign out**. Its records stay on it. Then make the other account with another email.
3. **Only phones that had StockMan before?** On phone A, sign out too and choose **Create an account** with an email that was not used on it. That account gets a new sample farm. Do step 2 with Google on phone B. Never remove the app for this.
4. **The file for both phones:** download it from [the run of `mvp.13`](https://github.com/GerritSt/StockMan/actions/runs/52088649002) and keep it.
5. **The newer file for step 16:** after that download, choose **Re-run all jobs** on the same run. It takes about a quarter of an hour, so start it before the walk.
6. **The two Excel lists** for steps 37 and 51, on phone A: the [cattle](https://github.com/GerritSt/StockMan/raw/development/docs/plans/stages/2-field-mvp/cattle-list-for-2-january.xlsx) and the [old weights](https://github.com/GerritSt/StockMan/raw/development/docs/plans/stages/2-field-mvp/old-weights-for-2-january.xlsx).
7. **Signal for the first steps.** The free online service sleeps after about a week without use. It was last used on 27 December, as far as we know. If signing in fails on both phones, open the Supabase dashboard and wake the project that the app uses. The older project that Supabase paused on 28 December is another one, so leave that asleep.

**Stop and take a picture when a record is lost, doubled or on the wrong animal.** Don't remove the app, because the records go with it.

## One phone

Call this phone **A**. Write down its name and its Android version.

| | Do this | This must happen | Check |
| --- | --- | --- | --- |
| 1 | Install the file. If a Demo from before 25 December is on it, remove that first. | **StockMan Demo** stands beside any other StockMan. | F1 |
| 2 | Tap **Continue with Google** and go back without choosing. Tap it again and choose your account, then **Try a sample farm**. Google is [switched on since 25 December](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#let-people-sign-in-with-google). Its page names an address that ends in `supabase.co`, not StockMan. That is right. | The first time StockMan says **You did not choose a Google account**. The second time you come back in StockMan with your own name. 100 invented cattle and 6 groups. | F10 |
| 3 | Search for **17**, then for **0017**. | 17 is an Angus heifer and 0017 a Bonsmara cow. Each has its own card. | F2 |
| 4 | Open Group 1 on the Farm page and move it to another camp. Then give it another name. | It takes its 12 cattle along, with C-11 of step 43. Before step 43 they are 11. The card of 0017 still says where it stood before. | F3 |
| 5 | On Herd, tap the **+** (**Add cattle** in older copies), then **Type the tags** (not in `mvp.2`), and type ten tags of your own. Also try 17 again, and 017. | Ten new cattle. 17 is refused, and 017 warns that 17 and 0017 are there too. | F4 |
| 6 | Put those ten in Group 2. | The ones without a group go down by ten. | F4 |
| 7 | Start a session with the renamed group, **Weigh** and **Vaccinate**, with **Sample Vaccine**. | It says how many cattle before you start. | F5 |
| 8 | Weigh 0017 at **348.5**. Tap Save twice, as fast as you can. | The button said **Save 348.5 kg for 0017**. One weight is saved, and no dose. | F5 |
| 9 | Give 0017 its dose. | It is saved only after **Yes, vaccine given**. | F5 |
| 10 | Weigh 17 at **900**. | The app asks you to type it again. Go back, and save **312**. | F5 |
| 11 | Close the app from the recent apps. Switch on flight mode and open it again. | You are still signed in. The session goes on, with every weight and dose there once. | F6, F10 |
| 12 | Weigh another animal, still in flight mode. Change the weight of 17 to **315** and say why. Skip one animal. | The old weight and both reasons stay visible. | F7 |
| 13 | Tap **Finish session**. | It says how many are left and asks one reason for them. | F7 |
| 14 | Make the Excel and the Word file, and print. | All three open on the phone and say the same: 0017 weighs 348.5, and 17 weighs 315. | F2, F9 |
| 15 | Look at every page, outside in the sun, and type in every field. | You can read it, and the phone's keyboard covers no button. | F8 |

## An update

16. Start a session with Group 2 on phone A. Type **4120** for one of your own ten. The app must ask you to type it again, because no animal is that heavy (**F5**). Go back, save **412**, and leave the session open. Then install a newer file over the app, without removing it. **Re-run all jobs** on GitHub makes one from the same copy, with a higher number. The session must still be there. This is the rest of **F1**.

## Two phones

Phone **B** is the second one. Start with the file and **Create an account**, with another name, an email and a password. So both ways to sign in are tested.

| | Do this | This must happen | Check |
| --- | --- | --- | --- |
| 17 | On A, tap the gear, the photo of the farm, **People on the farm**, **Invite someone**, **Worker**. On B, tap **Join a farm** and type the code. | B shows the same herd. It has only Work and Herd at the bottom. | F13 |
| 18 | On A, make that person a foreman. | B gets the Farm page too. | F13 |
| 19 | Flight mode on both. Start a session with a different group on each phone and weigh a few. Then switch flight mode off on B, and later on A. | Both phones show both sessions, with the right names, and every weight once. | F11 |
| 20 | Do step 19 again, with A first. | The same. | F11 |
| 21 | Flight mode on both. Move Group 3 to two different camps. Put 0017 in two different groups. Add the same new tag on both. Then switch flight mode off. | Both phones ask about all three. The first answer counts, on both phones, and the history shows both records. | F14 |
| 22 | Start a session on A and weigh two animals. Open that session on B. | B can look and can't record. | F15 |
| 23 | On B, tap **Take over**, with the app open on A. | A stops recording in it. B goes on with both weights there. | F15 |
| 24 | On A, take the other person off the farm. While that person still has a session open, the app warns first, and the button says, for example, **Take Ben off anyway**. | B loses the farm once it has signal. What that person recorded stays on A. | F12 |

## The other fifteen jobs

Not for `mvp.2`. **Do steps 25 to 35 on phone A straight after step 3,** before anything else changes the sample farm. Do step 36 after step 23, while both phones still share the farm. After every step, look at the button before you tap it: it must name the right animal or number of cattle.

| | Do this | This must happen | Check |
| --- | --- | --- | --- |
| 25 | Start a session with Group 2 and tick all seven jobs. Choose the two bottles. | **Start with 5 cattle**. The table slides sideways, and the tag stays in view. | F16 |
| 26 | Open 0042. Type **293**, then choose the ear tag, condition, pregnancy and inspection. Tap Save twice, fast. | The button says **Save 293 kg for 0042**, with the choices below it. Everything is saved once, and no dose. | F16 |
| 27 | Give 0042 the dewormer and the vaccine. Open 44, a steer. | Each dose asks on its own. 44 is not asked about pregnancy. | F16 |
| 28 | Finish the session, and make the Excel, the Word file and the print. | All three show the choices. The page lies on its side. | F16 |
| 29 | On Work, tap 0203 under Needs attention and answer the check. | It goes off the list. | F17 |
| 30 | Open 0017 and tap **Treat**. Choose Lame and Sample LA, and type **60** ml. | The app asks to type it again. Clear the 60, tap **Use 6.5 ml**, and save. The card shows the last day that 0017 can't be slaughtered, as **up to and including** that day. | F17 |
| 31 | Give 0014 a new tag, 140. Mark 0104 as missing. Record that 0034 died, and tap **Undo** straight after it. | 140 has the whole history of 0014. 0104 stands under Needs attention. 0034 is back. | F17 |
| 32 | On Work, tap **Birth**, for 0301. Then **Buy cattle**, two heifers. | The calf is in Group 6 and its card says who the mother is. The herd has three more. | F18 |
| 33 | Tap **Sell cattle**. Choose 0017 and an abattoir. Then go back without saving. | It warns about the slaughter date, and 0017 can't be sold without a tick. | F18 |
| 34 | **Dip** Group 3, and leave one out. | The button counts one less. That one has no slaughter date. | F19 |
| 35 | **Count** Group 3 and stop one short. Find who is missing. | It says 1 short only after you save. Nobody is missing before you say yes. | F19 |
| 36 | Flight mode on both phones. On B, treat an animal. On A, sell the same one. Then switch flight mode off. | Both phones say it was sold, and its history shows the treatment too. Searching no longer finds it. Look on Herd, under Filter, **Sold or dead**. | F20 |

## An Excel list and the vet

For `mvp.7` and later. **Do steps 37 to 39 on phone A straight after step 35,** still on the sample farm. Do step 40 after step 36. First download the [list with invented cattle](https://github.com/GerritSt/StockMan/raw/development/docs/plans/stages/2-field-mvp/cattle-list-for-2-january.xlsx) on phone A. It has ten rows, with some mistakes in it on purpose.

| | Do this | This must happen |
| --- | --- | --- |
| 37 | On Herd, tap the **+**, **From an Excel list**, and choose the file. It asks what **Gedip** is. Tap **Give it my own name**, then **Use this name**. Tap **The columns are right** and load. | The button says **Load 6 cattle**. 0017 stays out, because it is in the herd already. The herd has six more. |
| 38 | On Work, tap **2 questions about your file**. 0706 is two different animals. The row without a tag stays out. Then on Herd tap the **+**, **From an Excel list**, and tap **Take it back**. | The herd first has eight more. After taking it back it is as it was before step 37. |
| 39 | On Work, tap **Vet's visit**. Type a name for the vet and choose **Sick animal**. Choose 0042 and 44, **Sample LA** and **Comes later**, and save. | It asks **Medicine given to 2 cattle?** and saves only after your yes. Both cards say **No slaughter up to and including** a day. The report waits under Needs attention. |
| 40 | Both phones have signal. On B, tap that report and take a photo of a page with small writing. On A, open the card of 0042 and tap **Report**. | You can read the page on both phones, and it no longer waits on either. |

## The simple features

For `mvp.8` and later. A computer walks steps 41 to 46 in every test of the app, and has a test for each thing in 48 to 50.

**Do steps 41 to 45 on phone A straight after step 39,** before anything else changes the sample farm. Do steps 48 to 50 on phone A straight after step 45. Do steps 46 and 47 on phone B after step 23.

| | Do this | This must happen |
| --- | --- | --- |
| 41 | Open 0029, tap **Fix details**, then **Change** beside Kind. Choose Cow and save. Then tap **Undo**. | The button says **0029 is a cow**. After it the card says what the kind was. After Undo she is a heifer again. |
| 42 | Start a session with Group 3, **Brand** and **Castrate**, and type **KB3**. Brand and castrate B-07. Then finish the session with one reason. | Each job has a button that names the job and B-07. Afterwards B-07 is a steer. |
| 43 | On Work, tap **Wean** and choose Group 3. Let C-14 stay. Weigh C-11 at **152**, choose Heifer, and send it to Group 1. | The button says **Wean 1 calf**. C-11 is a heifer in Group 1, and C-14 is still a calf. |
| 44 | Tap the gear, **My records**, **Get my records in Excel**, then **Send it to someone**. Send it to yourself and open it in Excel. | Four sheets. 0017 still has its zeros. B-07 is a steer with KB3, and the weight of C-11 is 152. |
| 45 | Tap **Change the columns**. Leave out **Tag colour** and call **Kind** something else. Leave out the sheet **Weights**. Close the app, open the file again and send it. | The file is still the way you left it, on the phone and in Excel. **Put all back** gives the whole file. |
| 46 | On B, tap the gear, then your name, then **Change** beside Password. First type a wrong old password, then the right one. | First it says that the old password is wrong. Then it is changed, and the farm stays open. After signing out, only the new password works. |
| 47 | On B, tap the gear, then **My records**, and look for **Get my records in Excel**. | It is not there, because only a farmer may do that. |
| 48 | On A, open Group 4 and tap **Move**. Choose another camp and let one animal stay behind. Save, then tap **Undo** at the bottom. | It says where the group went. After Undo the group, its camp and that animal are as before. |
| 49 | Tap **Move** again, choose a camp and go back with the arrow of the phone. | It asks **The move is not saved** before it closes. |
| 50 | On the herd list, tap the **+** with your thumb, also with a glove or dirty hands. Then set the letters of the phone to large and open **Sell cattle**, **Dip** and **Move a group**. | The plus is easy to hit. Every title is whole, and **Choose** or **Change** stands beside what was chosen. |

## Old weights

For `mvp.9` and later. [Old weights](../../../build-log/old-weights.md) came into Ignus's version on the evening of 25 December. A computer walks these steps in every test of that version.

**Do steps 51 to 53 on phone A straight after step 50.** First download the [list with invented old weights](https://github.com/GerritSt/StockMan/raw/development/docs/plans/stages/2-field-mvp/old-weights-for-2-january.xlsx) on phone A. It has eight rows, and one weight in it is wrong on purpose.

| | Do this | This must happen |
| --- | --- | --- |
| 51 | On Herd, tap the **+**, **From an Excel list**, and choose the file. For **Gewig Mrt 2026**, tap **Pick the day** and choose the 14th. For 0713, tap **Leave it out**. Move the sheet sideways with your thumb. Then tap **The columns are right** and load. | It asks on your own sheet, with the cell lit. The tag stays in view when the sheet moves. The button says **Load 7 cattle and 23 old weights**. |
| 52 | Open 0017. Compare its weight on top with its history. Then open 0713. | The weight on top of 0017 is still the newest one of StockMan. Three older weights say **From your list**, on 12 Nov 2025, 14 Mar and 20 Jun 2026. 0713 has only two. |
| 53 | On Herd, tap the **+**, **From an Excel list**, **Take it back**, and then **Only the 23 old weights**. Tap **Take it back** once more. | First the weights go and the seven cattle stay. Then the herd is as it was before step 51. |

## Photos

For the copy of 26 December and later. [Photos](../../../build-log/photos.md) came in on that day. A computer tests each of these things, but only you can test a real camera.

**Do step 54 on phone A straight after step 53. Do steps 55 and 56 after step 40,** while both phones share the farm.

| | Do this | This must happen |
| --- | --- | --- |
| 54 | On the Farm page, tap the photo, then **Add your photo**, and take one of anything. Tap the photo again and slide it, then **Remove photo**. | It opens large, and your photo stands on the page the right way up. After removing it, StockMan's own photo is back. |
| 55 | Flight mode on A. Open 0042, tap **Add photo** twice, once with the camera and once with a photo from WhatsApp. Then weigh another animal in a session. Switch flight mode off. | Both photos stand on the card at once, and a tap opens one large. On B the weight comes first, and the photos follow by themselves. |
| 56 | On B, tap the gear, then your name, and add a photo of yourself. | It takes the place of your letter, in the settings on B and in the list of people on A. |

**Two things that are meant to be so.** One person who signs in on two phones counts as one, so both phones can record in the same session. And a phone that is switched off can't give its session up, so the other one waits.

## What the computer covers

These can't be seen well by hand, so the agent has to show them in its report.

- **F12.** Someone who isn't on a farm, someone who was taken off, and someone without an account are each refused by the online service itself.
- **F11 and F15.** Records that arrive in every order, twice, or after a lost answer of the service.
- **F9.** Every number in Excel, Word and on paper beside the known answers.
- **The code.** Whether it was built the way the [code design](mvp-code-design.md) says, and whether it is easy to follow, because Gerrit asked for that.

## After the walk

Tell the agent the number of each step that went wrong, in your own words. **One failed check means a repair on 3 January and a new file,** and then the check is done again on that file.

A wish, or a word that could be better, is not a failure. It goes on the list for after 4 January.
