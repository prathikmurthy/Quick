#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

swift build -c release

BIN="$ROOT/.build/release/Quick"
APP="$ROOT/dist/Quick.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
IDENTIFIER="dev.prathikm.Quick"
ENTITLEMENTS="$ROOT/scripts/Quick.entitlements"
INSTALL_TO="${QUICK_INSTALL:-${QUICKLY_INSTALL:-}}"

pick_sign_identity() {
  # Apple Development / Developer ID keeps the same TCC grant across rebuilds (same bundle ID + team).
  # Ad-hoc (`-`) changes CDHash every build → Accessibility must be re-enabled each time.
  local id
  id="$(security find-identity -v -p codesigning 2>/dev/null \
    | awk -F'"' '/Apple Development:|Developer ID Application:/{print $2; exit}')"
  if [ -n "$id" ]; then
    echo "$id"
    return
  fi
  echo "-"
}

SIGN_IDENTITY="$(pick_sign_identity)"

rm -rf "$APP"
mkdir -p "$MACOS" "$RESOURCES"

cp "$ROOT/Sources/Quick/Info.plist" "$CONTENTS/Info.plist"
cp "$ROOT/Resources/AppIcon.icns" "$RESOURCES/AppIcon.icns"
cp "$BIN" "$MACOS/Quick"
chmod +x "$MACOS/Quick"

xattr -cr "$APP" 2>/dev/null || true

if [ "$SIGN_IDENTITY" = "-" ]; then
  echo "⚠️  No Apple signing identity found — using ad-hoc sign."
  echo "   Accessibility will reset on every rebuild. Use Xcode signing for stable permissions."
else
  echo "Signing with: $SIGN_IDENTITY"
fi

codesign --force --sign "$SIGN_IDENTITY" \
  --identifier "$IDENTIFIER" \
  --entitlements "$ENTITLEMENTS" \
  --timestamp=none \
  "$MACOS/Quick"

codesign --force --sign "$SIGN_IDENTITY" \
  --identifier "$IDENTIFIER" \
  --timestamp=none \
  "$APP"

echo "Built and signed $APP"
codesign -dv --verbose=2 "$APP" 2>&1 | head -12

if [ -n "$INSTALL_TO" ]; then
  dest="$INSTALL_TO/Quick.app"
  echo "Installing to $dest"
  rm -rf "$dest"
  ditto "$APP" "$dest"
  xattr -cr "$dest" 2>/dev/null || true
  echo "Installed $dest — grant Accessibility once for this copy."
fi