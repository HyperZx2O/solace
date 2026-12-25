#!/usr/bin/env bash
# Build Solace-x86_64.AppImage from an existing Flutter Linux release bundle.
# Downloads linuxdeploy (pinned by URL below) on first run if not on PATH.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUNDLE="${1:-$ROOT/apps/mobile/build/linux/x64/release/bundle}"
test -x "$BUNDLE/solace" || { echo "release bundle not found: $BUNDLE (build linux release first)"; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APPDIR="$WORK/AppDir"
mkdir -p "$APPDIR/usr/share/applications" "$APPDIR/usr/share/icons/hicolor"
cp "$BUNDLE/solace" "$APPDIR/solace"
cp -r "$BUNDLE/lib" "$APPDIR/lib" 2>/dev/null || true
cp -r "$BUNDLE/data" "$APPDIR/data" 2>/dev/null || true
cp "$ROOT/apps/mobile/linux/packaging/com.solace.solace.desktop" "$APPDIR/com.solace.solace.desktop"
cp -r "$ROOT/apps/mobile/linux/packaging/icons/hicolor/"* "$APPDIR/usr/share/icons/hicolor/" 2>/dev/null || true
cp "$ROOT/apps/mobile/linux/packaging/icons/hicolor/512x512/apps/com.solace.solace.png" "$APPDIR/com.solace.solace.png"

LINUXDEPLOY="$(command -v linuxdeploy || true)"
if [[ -z "$LINUXDEPLOY" ]]; then
  LINUXDEPLOY="$WORK/linuxdeploy-x86_64.AppImage"
  curl -fsSL -o "$LINUXDEPLOY" https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage
  chmod +x "$LINUXDEPLOY"
fi

OUT_DIR="$ROOT/apps/mobile/build/linux-local"
mkdir -p "$OUT_DIR"
(
  cd "$WORK"
  ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$LINUXDEPLOY" --appdir "$APPDIR" \
    --executable "$APPDIR/solace" --desktop-file "$APPDIR/com.solace.solace.desktop" \
    --icon-file "$APPDIR/com.solace.solace.png" --output appimage
  cp Solace*.AppImage "$OUT_DIR/" 2>/dev/null || cp *.AppImage "$OUT_DIR/"
)
ls -l "$OUT_DIR"/*.AppImage
(cd "$OUT_DIR" && sha256sum ./*.AppImage > checksums-appimage.txt)
