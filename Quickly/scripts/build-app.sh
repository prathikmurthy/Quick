#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

swift build -c release

BIN="$ROOT/.build/release/Quickly"
APP="$ROOT/dist/Quickly.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
IDENTIFIER="dev.prathikm.Quickly"
ENTITLEMENTS="$ROOT/scripts/Quickly.entitlements"

rm -rf "$APP"
mkdir -p "$MACOS"

cp "$ROOT/Sources/Quickly/Info.plist" "$CONTENTS/Info.plist"
cp "$BIN" "$MACOS/Quickly"
chmod +x "$MACOS/Quickly"

xattr -cr "$APP" 2>/dev/null || true

codesign --force --sign - \
  --identifier "$IDENTIFIER" \
  --entitlements "$ENTITLEMENTS" \
  "$MACOS/Quickly"

codesign --force --deep --sign - \
  --identifier "$IDENTIFIER" \
  "$APP"

echo "Built and signed $APP"
codesign -dv --verbose=4 "$APP" 2>&1 | head -20