#!/usr/bin/env bash
set -euo pipefail
[[ "${RUNNER_ENVIRONMENT:-}" == github-hosted && "${RUNNER_OS:-}" == Linux ]]
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
df -h .
test -c /dev/kvm
if [[ ! -w /dev/kvm ]]; then
  if command -v setfacl >/dev/null; then
    sudo setfacl -m "u:$(id -un):rw" /dev/kvm
  else
    sudo chown "$(id -un)" /dev/kvm
  fi
fi
image='system-images;android-33;google_apis;x86_64'
sdkmanager "$image" 'emulator' 'platform-tools' >"$RUNNER_TEMP/sdk.log" 2>&1 || {
  tail -c 1200 "$RUNNER_TEMP/sdk.log"; exit 1;
}
"$ANDROID_HOME/platform-tools/adb" version
# Use the same directory across both steps, including runners where the
# SDK manager and emulator have different defaults for Android preferences.
export ANDROID_AVD_HOME="$RUNNER_TEMP/avd"
mkdir -p "$ANDROID_AVD_HOME"
echo "ANDROID_AVD_HOME=$ANDROID_AVD_HOME" >> "$GITHUB_ENV"
for name in westA westB; do
  path="$ANDROID_AVD_HOME/$name.avd"
  echo no | avdmanager create avd -n "$name" -k "$image" -d pixel_2 -p "$path"
  test -f "$path/config.ini"
  if [[ ! -f "$ANDROID_AVD_HOME/$name.ini" ]]; then
    printf 'avd.ini.encoding=UTF-8\npath=%s\ntarget=android-33\n' "$path" > "$ANDROID_AVD_HOME/$name.ini"
  fi
done
"$ANDROID_HOME/emulator/emulator" -list-avds | tee "$RUNNER_TEMP/avds"
grep -Fxq westA "$RUNNER_TEMP/avds"
grep -Fxq westB "$RUNNER_TEMP/avds"
app="$RUNNER_TEMP/weighlab"
if [[ -f "$app/build/app/outputs/flutter-apk/app-debug.apk" ]]; then
  echo "Using the matching credential-free test APK"
  exit 0
fi
flutter create --org dev.stockman --platforms android --no-pub "$app"
cp ../sync/lib/lab.dart "$app/lib/"
cp main.dart "$app/lib/"
cp ../sync/pubspec.yaml "$app/"
cd "$app"
sed -i '/^  powersync:/a\  path_provider: ^2.1.5' pubspec.yaml
sed -i 's/<application$/<application android:usesCleartextTraffic="true" android:allowBackup="false"/' android/app/src/main/AndroidManifest.xml
grep -q usesCleartextTraffic android/app/src/main/AndroidManifest.xml
flutter pub get
# The scaffold's lint packages belong to its discarded sample.
printf 'analyzer:\n  errors:\n    unused_import: error\n' >analysis_options.yaml
flutter analyze --no-pub --no-fatal-infos lib
flutter build apk --debug --no-pub --target-platform android-x64 --dart-define=LAB_DRIVER=true
df -h .
