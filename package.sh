#!/usr/bin/env bash
set -euo pipefail

readonly APP_NAME="LanguageIndicator"
readonly ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
readonly APP_BUNDLE="$ROOT_DIR/$APP_NAME.app"
readonly DMG_PATH="$ROOT_DIR/$APP_NAME.dmg"
readonly STAGING_DIR="$(mktemp -d "${TMPDIR:-/tmp}/${APP_NAME}.XXXXXX")"

cleanup() {
    rm -rf "$STAGING_DIR"
}
trap cleanup EXIT

"$ROOT_DIR/build.sh"
rm -f "$DMG_PATH"
cp -R "$APP_BUNDLE" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$STAGING_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

echo "Created $DMG_PATH"
