---
title: Put StockMan on an Android phone
summary: The settings file, trying a change on your own phone, and the one file for testers.
status: living
share: false
updated: 2026-12-24
---

# Put StockMan on an Android phone

There are two ways. **Trying** puts the app on a phone by cable while you work on it. **The file for testers** is one app file that you install or send. Your laptop can make it, and so can [GitHub](tester-files.md).

Android only takes an update that was signed with the same key as the app on the phone. The files for testers all have [one key](signing-key.md). Trying by cable uses another key, so a phone refuses one over the other. On a phone with a file for testers, try your changes with **StockMan - Development**.

## Before the first time

1. **The app needs the address of the online service,** because everyone signs in once. Do [Put it online](../../supabase/README.md#put-it-online) first. It takes about ten minutes.
2. **Put that address in the settings file.** It is `stockman/.env` on your laptop. If it isn't there, copy `stockman/.env.example` and name the copy `.env`. Fill in two lines and leave the others.

   ```
   SUPABASE_URL=the address of your project
   SUPABASE_ANON_KEY=its publishable key
   ```

   Git leaves this file out. Never put the secret key in it, and never paste the file in a chat.
3. **Let the phone accept the cable.** Switch on Developer options and USB debugging on the phone, connect it with a data cable, and accept the question about your computer.

## Two apps that stand side by side

| | Name on the phone | Use it for |
| --- | --- | --- |
| **Demo** | StockMan Demo | Ignus, and every test. Invented cattle only. |
| Development | StockMan | Later, for a real farm |

Each has its own records. Both are the same app.

## Try it on your own phone

Open **StockMan.code-workspace** in VS Code, pick your phone at the bottom, choose **StockMan - Demo** under Run and Debug, and press **F5**. After a change in the code, save the file and the phone follows.

Or in PowerShell, in the folder `stockman`:

```powershell
flutter pub get --enforce-lockfile
flutter run --flavor demo --dart-define-from-file=.env
```

**Careful with records you want to keep.** When the phone refuses an update, F5 and `flutter run` first remove the app, and its records with it. `flutter install` always does that. For a phone with records, use the way below.

## Make the file for testers

This needs the [signing key](signing-key.md) on the laptop, once. In PowerShell, in the folder `stockman`:

```powershell
dart tool/tester_file.dart
```

It says where the file is, such as `stockman/build/testers/StockMan-Demo-261224160.apk`. The number is the date and time, so every next file gets a higher one by itself.

**Install it by cable.** This keeps the records of an older version:

```powershell
adb install -r build/testers/StockMan-Demo-261224160.apk
```

If Windows does not know `adb`, it is in the folder `platform-tools` of the Android SDK. If the phone refuses the update, stop. Don't remove the app, because that deletes its records. Write down what it says.

**Or send the file,** for example on WhatsApp. Android then asks to allow the install and may warn about an unknown developer. The [guide for testers](../testers/try-stockman.md) says what to do then.

## See that it is right

1. Open the app. If it says "Signing in is not set up in this app", the settings file was missing or still has the example address. Fill it in and make the file again.
2. Make an account, open the sample farm and do the three small jobs under **Work**.
3. Switch on flight mode, close the app and open it again. The farm must still be there.

The checks for the whole first version are in [the test plan](../plans/stages/2-field-mvp/field-mvp-testing.md).

## On a new Windows computer

You need Git, Flutter 3.32.8, Android Studio with its SDK, and VS Code with the Flutter extension. `flutter doctor -v` says what is missing, and `flutter doctor --android-licenses` accepts Android's terms. The two files in [tools/windows](../../tools/windows/) go into `projects/stockman` of the knowledge base. **Start-StockMan.cmd** then fetches the newest `development`, prepares the packages and opens VS Code. With changes of your own or another branch open it stops and touches nothing.
