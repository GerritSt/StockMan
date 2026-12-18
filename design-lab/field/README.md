# Two-device weighing trial

Use synthetic cattle only. These clients live outside the product and do not change the mockups. The [shared connector](../sync/lib/lab.dart) handles append-only weights. The [screen](../phones/main.dart) shows whether sync is enabled, current connection state, pending writes, review count and the ten latest measurements. A save confirms a local transaction. It does not confirm server receipt.

[Latest Android pass](https://github.com/GerritSt/StockMan/actions/runs/50315706822) · [Linux and screen results](../../docs/architecture/sync.md)

## Automated Android exercise

[Android pair](../../.github/workflows/phone-pair.yml) builds a debug APK from a new Flutter scaffold on a disposable Linux runner. [The driver](../phones/pair.py) targets only its two named Android emulators. Each receives one synthetic session and the local public client key via its private app directory. No cloud project is configured. The emulator-only build permits cleartext to the runner and uses a private file protocol for the test. Never distribute that build. The driver uses the same save and connection methods as the screen. It does not type into the Android keyboard.

1. Download the West animal with tag 0017 on A and B. Use two independent accounts and SQLite databases.
2. Disconnect sync, enable airplane mode and disable Wi-Fi and data. Save 20 measurements on each, force-stop both apps separately and reopen them offline. Compare every field and pending ID.
3. Add 30 on each. Verify 100 distinct IDs across the devices, zero records in PostgreSQL, then reconnect A. Verify the server has A’s 50 and B still has only B’s 50.
4. Reconnect B. Require both devices and PostgreSQL to match the original 100 payloads with empty queues. Save one more identical reading per device offline and reconnect B first, then A. Require 102 exact events. Compare by ID, never by timestamp or weight.

The [Linux test](../sync/test/pair_test.dart) also tries simultaneous reconnects. The [separate replay test](../sync/test/sync_test.dart) withholds acknowledgements after server commit and checks the retried events. Neither exercise simulates live peer-to-peer transport between disconnected workers.

## Private Android build for the hosted trial

Use Flutter 3.50.3, an Android SDK, Python 3 and Bash. The [preparation script](prepare.sh) creates a separate temporary Flutter project, runs analysis and checks the screen. [Field CI](../../.github/workflows/field-client.yml) builds without hosted settings. Never point the disposable service launcher at a hosted project.

1. In the isolated development project, prepare two distinct synthetic Supabase Auth users. Give each a writable grant for the same farm with exactly one test animal. Use a third user on a different farm as the negative control. Keep development tokens disabled and use Supabase sign-in. Confirm a clean starting count or record the starting IDs.
2. Outside the checkout, create a private JSON file with three string keys. `LAB_SUPABASE` is the HTTPS project origin, `LAB_PUBLISHABLE` is its client publishable key and `LAB_POWERSYNC` is the corresponding HTTPS instance origin. Omit trailing slashes. Values are bundled in the APK. Never supply passwords, session tokens, signing secrets or service keys. Use one test user per phone.
3. Run the following commands. Replace the directory with the path printed by the script. Choose the intended device serials from `adb devices`.

```sh
bash design-lab/field/prepare.sh
cd /path/printed/by/the/script/weighfield
flutter build apk --debug --dart-define-from-file=/private/path/lab.json
adb -s FIRST_DEVICE install -t build/app/outputs/flutter-apk/app-debug.apk
adb -s SECOND_DEVICE install -t build/app/outputs/flutter-apk/app-debug.apk
```

4. Sign in online, tap **Connect and sync**, and check the correct tag and farm. Start with one offline observation per device. Use **Work offline**, then airplane mode with Wi-Fi off. Close and reopen the app. Confirm the counts before tapping **Connect and sync** on A alone and then B. The app intentionally starts disconnected. Repeat with radios alone to expose network recovery behaviour. Reverse the order and repeat with poor signal.
5. Verify actor, event ID, animal, integer grams, timestamp and local day against the private lab. Confirm the third user sees no test-farm rows. Capture sync time, carrier, OS, storage, battery, server usage and any review count. Stop and investigate if a pending ID disappears, a duplicate appears, an event changes, or another farm becomes visible.

## Limits

This prototype targets one animal, one account per installation and South African calendar dates. It uses secure storage for the hosted session. Local herd and weight data are ordinary app-private SQLite files. No account switching, offline access deadline, encrypted herd database, background worker, correction flow or review resolution is provided. Do not uninstall or clear app data with pending records. Never test with farmer records. Confirm recovery from expired credentials, real power loss, long offline periods and membership changes on devices before pilot use.
