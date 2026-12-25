# How the code is laid out

This page is for Gerrit and for every agent that builds. It says where things are and why, in plain words. The exact limits are in the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md). What was built and tested is in the [build log](../docs/build-log/README.md).

**The app is being built.** Until Gerrit says yes, the new code is on [feature/ignus-version](https://github.com/GerritSt/StockMan/tree/feature/ignus-version/stockman). On development this folder still holds the older app.

## The idea in one picture

The app keeps a diary of the farm. Each line says what happened and what it changed. Nothing in the diary is ever wiped. Everything you see on the screen is worked out from it.

```mermaid
flowchart LR
  you["You tap Save"] --> screens["screens/ what you see"]
  screens --> farm["farm/ the rules and the diary"]
  farm --> storage["storage/ on the phone"]
  storage --> sharing["sharing/ to the other phone"]
  input["input/ a farmer's Excel file"] --> farm
  farm --> output["output/ Excel, Word, print"]
```

## The folders

| Folder | Think of it as | You go here to change |
| --- | --- | --- |
| `lib/screens/` | What the farmer sees | A page, a button, a colour or a sentence |
| `lib/words/` | The dictionary | [A farm word](lib/words/farm_words.dart) or an Afrikaans sentence |
| `lib/farm/` | What the farm knows, and its rules | What is allowed, a check, or how something is worked out |
| `lib/farm/jobs/` | One file for each job at the crush | How weighing works, or a new job |
| `lib/storage/` | The diary on the phone | Almost never |
| `lib/sharing/` | The post between two phones | When phones send and fetch |
| `lib/account/` | The front door | Registering and signing in |
| `lib/input/` | The post tray | Which files of a farmer the app can open |
| `lib/farm/list/` | How a farmer's own list is read | A heading that the app doesn't know yet, or what it asks about a row |
| `lib/output/` | The paperwork | How Excel, Word or the printed page looks |
| `test/` | The proof. It has the same folders. | Together with what it tests |

**Inside `screens/`,** the folders are places in the app: `farm/`, `herd/`, `work/`, `people/`, `start/` and `together/` for what two phones share. `photos/` has everything around a photo of an animal, the farm or a person. `look/` has the parts that every page uses, such as the ear tag and the number pad. `words/` puts sentences together, and `lib/words/` has their Afrikaans.

**The seventeen common jobs** each have one place. What you do at the crush is in `screens/work/`. What you do for one animal is in `screens/herd/animal_jobs/`, and cattle that come or go are in `screens/herd/in_and_out/`. Dipping, counting and moving whole groups are in `screens/farm/`. Their rules are in `farm/`: `treatment.dart`, `attention.dart`, `in_and_out.dart`, `whole_group.dart` and `groups.dart`.

## Follow one tap

You weigh 0017 at 348.5 kg.

1. **`screens/work/record_popup.dart`** shows the number pad and the button **Save 348.5 kg for 0017**.
2. **`farm/checks.dart`** says whether that weight looks unusual.
3. **`farm/farm_book.dart`** checks that you may do this, and writes one line in the diary: 0017, weighed, 348,500 grams, by you, today.
4. **`storage/phone_file.dart`** puts that line on the phone. Only then does the screen say it is saved.
5. **`farm/farm.dart`** takes in the line, so every page shows the new weight.
6. **`sharing/`** sends it to the other phone when there is signal.

## Six rules that keep it easy

1. **Each folder has one job** and may only use the ones below it. A test fails when someone breaks this.
2. **Small files with plain names.** If you know what you are looking for, the name should tell you where it is.
3. **A new job is one new file** in `farm/jobs/`, unless it needs a page of its own.
4. **Saved lines are for good.** The app may change. The diary of a farm stays readable.
5. **Every text goes through `tr`,** with the English in the code and the Afrikaans in `lib/words/afrikaans/`. A test names the ones without Afrikaans.
6. **Every rule has a test** with cattle such as 0017 and 17.

## Words in the code

| Word | Means |
| --- | --- |
| Record | One line in the diary |
| Change | One thing that is different after that line, such as the group of 0017 |
| Farm | Everything worked out from the diary |
| Farm book | The only part that may write in the diary |
| Job | Something you do with cattle in a session, such as weigh |
| Check | A warning. It never stops you. |

## Run it

You need Flutter 3.32.8. The [phone guide](../docs/development/phone.md) covers Android.

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
```
