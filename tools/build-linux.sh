#!/usr/bin/env bash
# Local Linux build + package. Runs only on a Linux host; never uploads.
set -euo pipefail

API_BASE_URL="${API_BASE_URL:-}"
APP_ENV="prod"
MODE="release"
SKIP_TESTS=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --api-base-url) API_BASE_URL="$2"; shift 2 ;;
    --app-env) APP_ENV="$2"; shift 2 ;;
    --debug) MODE="debug"; shift ;;
    --skip-tests) SKIP_TESTS=1; shift ;;
    *) echo "unknown arg: $1" >&2; exit 1 ;;
  esac
done

case "$(uname -s)" in
  Linux) ;;
  *) echo "This script must run on Linux." >&2; exit 1 ;;
esac
command -v flutter >/dev/null || { echo "flutter not on PATH (need 3.47.9)" >&2; exit 1; }
for pkg in gtk+-3.0 libsecret-1; do
  pkg-config --exists "$pkg" || { echo "missing pkg-config dep: $pkg (see docs/LINUX_BUILD.md)" >&2; exit 1; }
done
# SQLCipher plugin wants static OpenSSL. Prefer an existing static prefix
# (e.g. a locally built $HOME/.local/openssl-3.5.0-static), else system.
if [[ -z "${OPENSSL_ROOT_DIR:-}" && -d "$HOME/.local/openssl-3.5.0-static" ]]; then
  OPENSSL_ROOT_DIR="$HOME/.local/openssl-3.5.0-static"
fi
if [[ -n "${OPENSSL_ROOT_DIR:-}" ]]; then
  export OPENSSL_ROOT_DIR
  test -f "$OPENSSL_ROOT_DIR/include/openssl/ssl.h" \
    || { echo "OpenSSL headers missing under $OPENSSL_ROOT_DIR" >&2; exit 1; }
  if [[ -f "$OPENSSL_ROOT_DIR/lib64/libcrypto.a" ]]; then
    export PKG_CONFIG_PATH="$OPENSSL_ROOT_DIR/lib64/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
    export OPENSSL_CRYPTO_LIBRARY="$OPENSSL_ROOT_DIR/lib64/libcrypto.a"
    export OPENSSL_SSL_LIBRARY="$OPENSSL_ROOT_DIR/lib64/libssl.a"
    export OPENSSL_INCLUDE_DIR="$OPENSSL_ROOT_DIR/include"
  fi
else
  test -f /usr/include/openssl/ssl.h || test -f /usr/local/include/openssl/ssl.h \
    || { echo "OpenSSL headers missing (libssl-dev / openssl-devel)" >&2; exit 1; }
fi
if [[ "$MODE" == "release" && "$API_BASE_URL" != https://* ]]; then
  echo "Release build requires --api-base-url https://... (or \$API_BASE_URL)" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ "$MODE" == "release" ]]; then
  echo "== release approvals =="
  python3 "$ROOT/tools/security/check_release_approvals.py"
fi
cd "$ROOT/apps/mobile"

echo "== pub get =="; flutter pub get
echo "== analyze =="; flutter analyze
if [[ "$SKIP_TESTS" -eq 0 ]]; then echo "== test =="; flutter test; fi

DEFINES=(--dart-define="APP_ENV=$APP_ENV" --dart-define=DEMO_MODE=false)
[[ -n "$API_BASE_URL" ]] && DEFINES+=("--dart-define=API_BASE_URL=$API_BASE_URL")
echo "== build linux ($MODE) =="
flutter build linux "--$MODE" "${DEFINES[@]}"

BUNDLE="build/linux/x64/$MODE/bundle"
test -x "$BUNDLE/solace" || { echo "Linux bundle executable missing: $BUNDLE/solace" >&2; exit 1; }
PKG_DIR="build/linux-local"
mkdir -p "$PKG_DIR"
BASE="Solace-linux-$MODE"
# Include and validate desktop integration metadata when present.
DESKTOP="linux/packaging/com.solace.solace.desktop"
if [[ -f "$DESKTOP" ]]; then
  grep -q '^Exec=' "$DESKTOP" || { echo "desktop entry missing Exec" >&2; exit 1; }
  grep -q 'x-scheme-handler/solace' "$DESKTOP" || { echo "desktop entry missing solace:// handler" >&2; exit 1; }
  if command -v desktop-file-validate >/dev/null; then
    desktop-file-validate "$DESKTOP"
  fi
  cp "$DESKTOP" "$BUNDLE/"
fi
tar -czf "$PKG_DIR/$BASE.tar.gz" -C "$BUNDLE" .
(cd "$PKG_DIR" && sha256sum "$BASE.tar.gz" > "$BASE.tar.gz.sha256")
echo "Built: apps/mobile/$PKG_DIR/$BASE.tar.gz"
cat "$PKG_DIR/$BASE.tar.gz.sha256"
echo "Runtime deps (ldd $BUNDLE/solace):"
ldd "$BUNDLE/solace" | grep -E 'gtk|secret|ssl|crypto' || true
