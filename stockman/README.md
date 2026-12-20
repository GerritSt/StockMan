# StockMan mobile client

See [development setup](../CONTRIBUTING.md) for Flutter, local settings, tests and native dependencies. Start at [main.dart](lib/main.dart). Check [architecture](../docs/architecture/overview.md) before changing persistence. The collaboration hub is a separate app.

## Local Activities MVP

Use the [walkthrough](../docs/features/activity-mvp.md). For a phone demo, choose Johan, Pieter or Thabo. See the [phone guide](../docs/development/phone.md) for separate Development and Demo installations, local recovery and reset. The isolated Activities sample still has its own entry point.

```sh
flutter pub get --enforce-lockfile
flutter test test/activity_book_test.dart test/widget_test.dart
flutter run --flavor demo
```

[Android sample builds](https://github.com/GerritSt/StockMan/actions/workflows/activity-sample.yml) use a generated Android shell and upload a debug APK for 14 days. Each build can have a different debug signing key. Use only synthetic records. Do not uninstall an existing app holding important data.
