#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PLIST="$ROOT/Sources/Quickly/Info.plist"

echo "Running QuicklyCore self-tests…"
swift run -c release QuicklyCoreSelfTest

echo "Building signed Quickly.app…"
"$ROOT/scripts/build-app.sh"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$PLIST")"
BUILD="$(/usr/libexec/PlistBuddy -c 'Print CFBundleVersion' "$PLIST")"
ZIP="$ROOT/dist/Quickly-${VERSION}-b${BUILD}.zip"

rm -f "$ZIP"
ditto -c -k --sequesterRsrc --keepParent "$ROOT/dist/Quickly.app" "$ZIP"

echo ""
echo "Release ready:"
echo "  Version : $VERSION (build $BUILD)"
echo "  App     : $ROOT/dist/Quickly.app"
echo "  Archive : $ZIP"
if command -v shasum >/dev/null 2>&1; then
  echo "  SHA-256 : $(shasum -a 256 "$ZIP" | awk '{print $1}')"
fi