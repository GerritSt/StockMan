# StockMan mobile client

See [development setup](../CONTRIBUTING.md) for Flutter, local settings, tests and native dependencies. Start at [main.dart](lib/main.dart). Check [architecture](../docs/architecture/overview.md) before changing persistence. The collaboration hub is a separate app.

## Local Activities MVP

Use the [walkthrough](../docs/features/activity-mvp.md). The sample entry point runs the same Flutter screens with invented data. It needs no backend configuration. Make the normal .env asset available locally as described in CONTRIBUTING.md. Use the isolated CI app for a different Android application ID. A direct target run in this package uses the normal development app ID.

```sh
flutter pub get --enforce-lockfile
flutter test test/activity_book_test.dart test/widget_test.dart
flutter run -t lib/activity_sample.dart
```

[Android sample builds](https://github.com/GerritSt/StockMan/actions/workflows/activity-sample.yml) use a generated Android shell and upload a debug APK for 14 days. Each build can have a different debug signing key. Use only synthetic records. Do not uninstall an existing app holding important data.
