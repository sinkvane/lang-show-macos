#!/usr/bin/env bash
set -euo pipefail

readonly APP_NAME="LanguageIndicator"
readonly BUILD_CONFIGURATION="release"
readonly ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
readonly BUNDLE_DIR="$ROOT_DIR/$APP_NAME.app"
readonly EXECUTABLE_DIR="$BUNDLE_DIR/Contents/MacOS"
readonly RESOURCES_DIR="$BUNDLE_DIR/Contents/Resources"
readonly EXECUTABLE_PATH="$ROOT_DIR/.build/$BUILD_CONFIGURATION/$APP_NAME"

cd "$ROOT_DIR"
swift build -c "$BUILD_CONFIGURATION"

rm -rf "$BUNDLE_DIR"
mkdir -p "$EXECUTABLE_DIR" "$RESOURCES_DIR"
cp "$EXECUTABLE_PATH" "$EXECUTABLE_DIR/$APP_NAME"
cp "$ROOT_DIR/Resources/Info.plist" "$BUNDLE_DIR/Contents/Info.plist"
cp "$ROOT_DIR/Resources/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
codesign --force --sign - "$BUNDLE_DIR"

echo "Created $BUNDLE_DIR"
