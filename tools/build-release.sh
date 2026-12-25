#!/usr/bin/env bash
# Local signed Android APK build for GitHub Releases. Never uploads.
# Requires: Java 21 (JAVA_HOME), local Android signing files (key.properties
# + solace-release.jks, kept outside the repo), API_BASE_URL (https) +
# APP_ENV dart-defines. Optional UPDATE_BASE_URL emits update-manifest.json.
set -euo pipefail

API_BASE_URL="${API_BASE_URL:-}"
APP_ENV="${APP_ENV:-prod}"
if [[ -z "$API_BASE_URL" ]]; then
  echo "ERROR: API_BASE_URL is required (e.g. API_BASE_URL=https://api.example.org)" >&2
  exit 1
fi
case "$API_BASE_URL" in
  https://*) ;;
  *) echo "ERROR: release API_BASE_URL must be https:// (cleartext is denied in release)" >&2; exit 1 ;;
esac

JAVA_MAJOR="$(java -version 2>&1 | sed -n 's/.*version "\([0-9]*\).*/\1/p' | head -1)"
if [[ "$JAVA_MAJOR" != "21" ]]; then
  echo "ERROR: Java 21 required, found: $(java -version 2>&1 | head -1)" >&2
  echo "       e.g. mise install java@temurin-21 && export JAVA_HOME=\$HOME/.local/share/mise/installs/java/temurin-21.0.13.1+2.0.LTS" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ANDROID_DIR="$ROOT/apps/mobile/android"
if [[ ! -s "$ANDROID_DIR/key.properties" || ! -s "$ANDROID_DIR/app/solace-release.jks" ]]; then
  echo "ERROR: local Android signing properties/keystore are missing." >&2
  exit 1
fi
echo "== release approvals =="
python3 "$ROOT/tools/security/check_release_approvals.py"
cd "$ROOT/apps/mobile"

echo "== pub get =="
flutter pub get
echo "== analyze =="
flutter analyze
echo "== build signed release APKs (split per ABI) =="
flutter build apk --release --split-per-abi \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=APP_ENV="$APP_ENV" \
  --dart-define=DEMO_MODE=false

mkdir -p target
for apk in build/app/outputs/flutter-apk/app-*-release.apk; do
  test -s "$apk" || { echo "ERROR: release APK missing: $apk" >&2; exit 1; }
  if ! jarsigner -verify "$apk" 2>&1 | grep -q 'jar verified'; then
    echo "ERROR: release APK is not signed: $apk" >&2
    exit 1
  fi
  echo "== secret scan: $apk =="
  python3 "$ROOT/tools/security/scan_secrets.py" "$apk"
  python3 "$ROOT/tools/security/check_16kb.py" "$apk"
  cp "$apk" target/
done

if [[ -n "${UPDATE_BASE_URL:-}" ]]; then
  echo "== update manifest =="
  python3 "$ROOT/tools/release/generate_update_manifest.py" \
    target/app-arm64-v8a-release.apk "$UPDATE_BASE_URL"
fi

echo "== checksums =="
(cd target && sha256sum app-*-release.apk > ../release-checksums.txt)
sha256sum -c release-checksums.txt
echo "Built: apps/mobile/target/app-*-release.apk"
