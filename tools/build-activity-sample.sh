#!/usr/bin/env bash
# Build a separate Android package from the same screens with synthetic inputs.
set -euo pipefail
root="$(pwd)/stockman"
trial="$(mktemp -d)"
flutter create --org za.co.stockman.trial --platforms=android --project-name stockman --no-pub "$trial"
cd "$trial"
mkdir -p lib/src/{herd,models,features,Pages/Activities}
cp "$root/lib/activity_sample.dart" lib/main.dart
cp "$root/lib/src/Pages/Activities/activities_page.dart" lib/src/Pages/Activities/
cp "$root/lib/src/herd/tag_lookup.dart" lib/src/herd/
cp "$root/lib/src/models/cattle_profile.dart" lib/src/models/
cp -r "$root/lib/src/features/activities" lib/src/features/
sed -i 's/android:label="stockman"/android:label="StockMan Sample"/' android/app/src/main/AndroidManifest.xml
# Match the version requested by file_picker and path_provider in this SDK.
sed -i 's/ndkVersion = flutter.ndkVersion/ndkVersion = "27.0.12077973"/' android/app/build.gradle.kts
cat > pubspec.yaml <<'EOF'
name: stockman
publish_to: none
version: 0.1.0+1
environment:
  sdk: ^3.8.0
dependencies:
  flutter:
    sdk: flutter
  archive: 4.0.7
  uuid: 4.5.2
  path_provider: 2.1.5
  file_picker: 8.3.7
flutter:
  uses-material-design: true
EOF
flutter pub get
flutter build apk --debug
cp build/app/outputs/flutter-apk/app-debug.apk "$GITHUB_WORKSPACE/stockman-sample.apk"
