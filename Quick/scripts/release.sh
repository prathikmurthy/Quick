#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PLIST="$ROOT/Sources/Quick/Info.plist"

echo "Running QuickCore self-tests…"
swift run -c release QuickCoreSelfTest

echo "Building signed Quick.app…"
"$ROOT/scripts/build-app.sh"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$PLIST")"
BUILD="$(/usr/libexec/PlistBuddy -c 'Print CFBundleVersion' "$PLIST")"
ZIP="$ROOT/dist/Quick-${VERSION}-b${BUILD}.zip"

rm -f "$ZIP"
ditto -c -k --sequesterRsrc --keepParent "$ROOT/dist/Quick.app" "$ZIP"

echo ""
echo "Release ready:"
echo "  Version : $VERSION (build $BUILD)"
echo "  App     : $ROOT/dist/Quick.app"
echo "  Archive : $ZIP"
if command -v shasum >/dev/null 2>&1; then
  echo "  SHA-256 : $(shasum -a 256 "$ZIP" | awk '{print $1}')"
fi