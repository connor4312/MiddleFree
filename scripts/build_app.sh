#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED_DATA="$ROOT_DIR/build/DerivedData"
DIST_DIR="$ROOT_DIR/dist"

mkdir -p "$DIST_DIR"

cd "$ROOT_DIR"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "xcodegen is required. Install with: brew install xcodegen" >&2
  exit 1
fi

xcodegen generate

xcodebuild \
  -project MiddleFree.xcodeproj \
  -scheme MiddleFree \
  -configuration Release \
  -destination 'platform=macOS' \
  -derivedDataPath "$DERIVED_DATA" \
  build CODE_SIGNING_ALLOWED=NO

APP_SRC="$DERIVED_DATA/Build/Products/Release/MiddleFree.app"
APP_DST="$DIST_DIR/MiddleFree.app"

rm -rf "$APP_DST"
cp -R "$APP_SRC" "$APP_DST"

# Ad-hoc sign to make local running smoother. (Not notarized.)
if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$APP_DST" || true
fi

echo "Built: $APP_DST"
