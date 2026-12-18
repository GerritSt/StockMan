#!/usr/bin/env bash
# Creates a NEW, disposable Flutter project outside the checkout.
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)"
parent="$(mktemp -d)"
app="$parent/weighfield"
flutter create --platforms=android --org dev.stockman --no-pub "$app"
cp "$src"/../sync/lib/lab.dart "$app/lib/"
cp "$src"/../phones/main.dart "$app/lib/scale.dart"
cp "$src"/field.dart "$app/lib/main.dart"
cp "$src"/screen_test.dart "$app/test/widget_test.dart"
cd "$app"
cat > pubspec.yaml <<'YAML'
name: weighfield
publish_to: none
environment:
  sdk: '>=3.10.0 <4.0.0'
dependencies:
  flutter:
    sdk: flutter
  powersync: 2.6.5
  path_provider: ^2.1.5
  flutter_secure_storage: ^10.0.0
  supabase_flutter: 2.18.5
dev_dependencies:
  flutter_test:
    sdk: flutter
flutter:
  uses-material-design: true
YAML
printf 'analyzer:\n  errors:\n    unused_import: error\n' > analysis_options.yaml
python3 - <<'PY'
from pathlib import Path
p = Path('android/app/src/main/AndroidManifest.xml')
s = p.read_text().replace('<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application android:allowBackup="false"', 1)
p.write_text(s)
PY
flutter pub get
flutter analyze --no-pub --no-fatal-infos lib test
flutter test --no-pub -r expanded test/widget_test.dart
echo "Prepared Android field test in $app"
if [[ "${RUNNER_ENVIRONMENT:-}" == github-hosted ]]; then
  flutter build apk --debug --no-pub --target-platform android-arm64
fi
