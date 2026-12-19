# StockMan mobile client

See [development setup](../CONTRIBUTING.md) for Flutter, local settings, tests and native dependencies. Start at [main.dart](lib/main.dart). Check [architecture](../docs/architecture/overview.md) before changing persistence. The collaboration hub is a separate app.

## Local Activities MVP

Use the [walkthrough](../docs/features/activity-mvp.md). The sample entry point runs the same Flutter screens with invented data. It needs no backend configuration. Make the normal .env asset available locally as described in CONTRIBUTING.md. The [phone guide](../docs/development/phone.md) describes the separate Demo, Offline and Development Android installations.

```sh
flutter pub get --enforce-lockfile
flutter test test/activity_book_test.dart test/widget_test.dart
flutter run --flavor demo -t lib/activity_sample.dart
```

[Android sample builds](https://github.com/GerritSt/StockMan/actions/workflows/activity-sample.yml) use a generated Android shell and upload a debug APK for 14 days. Each build can have a different debug signing key. Use only synthetic records. Do not uninstall an existing app holding important data.
