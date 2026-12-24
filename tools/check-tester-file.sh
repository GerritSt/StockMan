#!/usr/bin/env bash
# Checks an app file for testers before anyone gets it: bash tools/check-tester-file.sh FILE.apk
# GitHub runs it. STOCKMAN_KEY_FILE and STOCKMAN_KEY_PASSWORD say with which key it must be signed.
set -euo pipefail

file=$1
number=$(basename "$file" .apk | sed 's/.*-//')
tools=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -1)
wrong() { echo "This file is not right: $1"; exit 1; }

about=$("$tools/aapt2" dump badging "$file")
grep -q "^package: name='com.svd.stockman.demo' versionCode='$number' " <<< "$about" || wrong 'another app or number'
if grep -q '^application-debuggable' <<< "$about"; then wrong 'it is a debug build'; fi

inside=$(unzip -Z1 "$file")
if grep -Eq '(^|/)(\.env|key\.properties|[^/]*\.(jks|keystore))$' <<< "$inside"; then wrong 'settings or a key are in it'; fi

# The sign of a key is public. It shows which key was used, not the key itself.
key_sign=$(keytool -exportcert -alias stockman -keystore "$STOCKMAN_KEY_FILE" -storepass:env STOCKMAN_KEY_PASSWORD | sha256sum | cut -d ' ' -f 1)
file_sign=$("$tools/apksigner" verify --print-certs "$file" | sed -n 's/^.*certificate SHA-256 digest: //p')
[ "$file_sign" = "$key_sign" ] || wrong 'it is signed with another key'

shown=$(sed 's/../&:/g; s/:$//' <<< "${key_sign^^}")
{
  echo "**$(basename "$file")** is ready, $(du -h "$file" | cut -f 1)."
  echo
  echo "Signed with the key $shown"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
