---
title: The signing key
summary: Make StockMan's one key on your laptop, keep it safe, and give it to GitHub. You do this once.
status: living
share: false
updated: 2026-12-25
---

# The signing key

**For Gerrit, once.** The key is a small file with a password. It signs every app file for testers. A phone only takes an update that was signed with the same key as the app it has.

**Only you make and hold it.** Never put the file or its password in Git, a chat or an email. No agent needs to see them.

| If this happens | Then |
| --- | --- |
| **You lose the key or its password** | Nobody can make it again. You need a new key, and the app must be removed once from every tester's phone. **That deletes the records on it.** |
| Someone else gets both | They can make a false update that phones accept. Make a new key, with the same loss. |

## 1. Make the key

Open PowerShell. It doesn't matter in which folder. **First find `keytool.exe`,** the program that makes keys. It comes with Java and Android Studio, and doesn't stand in the same place on every laptop:

```powershell
$keytool = Get-ChildItem "C:\Program Files", "$env:LOCALAPPDATA\Programs", "$HOME\.jdks", "$HOME\.gradle", "C:\" -Filter keytool.exe -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if ($keytool) { "Found: $keytool" } else { "Not found" }
```

This can take a few minutes. PowerShell remembers the place until you close the window, so do steps 1 to 4 in one window, or run these lines again. If it says **Not found**, `flutter doctor -v` shows where Java is, in the line "Java binary at". `keytool.exe` is in the same folder.

**Then make the key.** Paste this whole block and press Enter. It makes the password too and fills it in, so nothing can go wrong while you type it:

```powershell
$jks = "$HOME\stockman-key\stockman.jks"
if (Test-Path $jks) {
  "There is a key already, so nothing was made: $jks"
} else {
  New-Item -ItemType Directory -Force "$HOME\stockman-key" | Out-Null
  $chars = [char[]]"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
  $bytes = New-Object byte[] 24
  [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  $env:STOCKMAN_PW = -join ($bytes | ForEach-Object { $chars[$_ % 62] })
  & $keytool -genkeypair -keystore $jks -storetype PKCS12 -alias stockman -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=StockMan" "-storepass:env" STOCKMAN_PW
  & $keytool -list -alias stockman -keystore $jks "-storepass:env" STOCKMAN_PW
  Set-Clipboard $env:STOCKMAN_PW
  Remove-Item Env:STOCKMAN_PW
}
```

It ends with a line that says "fingerprint". **The password is now on the clipboard and nowhere else.** Paste it at once in the place where you keep your passwords, as "StockMan signing key", and save.

The key is `stockman.jks` in the folder `stockman-key` of your own user folder. That is outside the project, and it stays there.

**If there is a key already,** first be sure that no tester's phone needs it. Then give the old file another name, and paste the block again.

## 2. Look at its sign

```powershell
& $keytool -list -v -alias stockman -keystore "$HOME\stockman-key\stockman.jks" | Select-String "SHA256:"
```

It asks for the password. **Copy it from the place where you saved it,** because that shows that your saved one is right. Nothing shows while you paste. If no line with "SHA256:" comes, the saved password is not the one of this key. Settle that before you go on.

The long row of letters and numbers is the sign of your key. It isn't secret. You compare it with GitHub's in step 5.

## 3. Back it up in two places

1. **In your password manager,** as an attachment to the password, if it can keep files.
2. **On a USB stick** that stays somewhere other than your laptop. Only the file, not the password.

Open both copies once with the command of step 2, with the place of the copy after `-keystore`. The sign must be the same. If your password manager can't keep files, use a second USB stick in another house.

## 4. Give it to GitHub

This puts the key on the clipboard as text:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\stockman-key\stockman.jks")) | Set-Clipboard
```

On GitHub, open the project's **Settings**, then **Secrets and variables** and **Actions**. Choose **New repository secret** for each of these four, with exactly these names. To change one later, use the pencil beside it.

| Name | What to paste |
| --- | --- |
| `STOCKMAN_KEY` | What is on the clipboard now |
| `STOCKMAN_KEY_PASSWORD` | The password, copied from the place where you saved it, with no space or empty line around it |
| `SUPABASE_URL` | The address of the new Supabase project |
| `SUPABASE_ANON_KEY` | Its **publishable** key, never the secret one |

The last two come from [Put it online](../../supabase/README.md#put-it-online). **Empty the clipboard afterwards** by copying something else. If you use Windows' clipboard history, open it with the Windows key and V, and clear it.

GitHub never shows a secret again, not even to you. **Whoever may push to this project could still use the key,** by changing the steps that GitHub runs. So give that right only to people and agents you trust with it.

Until all four are there, GitHub makes no file and sends no email about it.

## 5. Make the first file

Do this once the new signing is in the version you want to send. If GitHub's run stops with "keystore password was incorrect", the key and the password don't belong together. Do step 2 again, paste both secrets again, and choose **Re-run all jobs** on the same run.

- **On GitHub:** follow [App files for testers](tester-files.md). The page of the run shows the sign of the key. It must be the same as in step 2.
- **On your laptop:** in the folder `stockman`, copy `android/key.properties.example`, name the copy `android/key.properties` and fill in its two lines. Git ignores the copy. Use `/` in the path.

```powershell
Copy-Item android/key.properties.example android/key.properties
notepad android/key.properties
```

Then make the file as the [phone guide](phone.md#make-the-file-for-testers) says. Without the key it stops and says what is missing. It never uses another key by itself.

## A phone that has an older StockMan Demo

An older Demo was signed with the key of your laptop. **That app has to be removed once, and its records go with it.** Your own phone has one. Export or write down anything you want to keep first, then remove **StockMan Demo** and install the new file. After that, updates keep the records.

So don't give testers a file with the old signing any more. Then nobody else has to do this.
