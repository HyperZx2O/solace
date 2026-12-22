#!/usr/bin/env bash
# Local signed Android App Bundle build. Never uploads.
# Requires: Java 21 (JAVA_HOME), local Android signing files,
# API_BASE_URL + APP_ENV dart-defines (fail-fast: no silent hostless AABs).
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
echo "== build release AAB =="
flutter build appbundle --release \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=APP_ENV="$APP_ENV" \
  --dart-define=DEMO_MODE=false

AAB="build/app/outputs/bundle/release/app-release.aab"
test -s "$AAB" || { echo "ERROR: release AAB missing: $AAB" >&2; exit 1; }
if ! jarsigner -verify "$AAB" 2>&1 | grep -q 'jar verified'; then
  echo "ERROR: release AAB is not signed." >&2
  exit 1
fi
mkdir -p target
cp "$AAB" target/app-release.aab

echo "== secret scan =="
python3 "$ROOT/tools/security/scan_secrets.py" target/app-release.aab

echo "== checksums =="
(cd target && sha256sum app-release.aab > ../release-checksums.txt)
sha256sum -c release-checksums.txt
echo "Built: apps/mobile/target/app-release.aab"
