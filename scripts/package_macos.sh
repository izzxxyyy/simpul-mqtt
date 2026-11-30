#!/bin/sh
# Builds the macOS app and wraps it in a DMG with an Applications shortcut.
# Unsigned: on first launch users right-click the app and choose Open.
# Output: dist/MQTT-Client-<version>-macos.dmg
set -eu
cd "$(dirname "$0")/.."

version=$(sed -n 's/^version: \([0-9.]*\).*/\1/p' pubspec.yaml)
flutter build macos --release

app="build/macos/Build/Products/Release/MQTT Client.app"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -R "$app" "$stage/"
ln -s /Applications "$stage/Applications"

mkdir -p dist
out="dist/MQTT-Client-$version-macos.dmg"
rm -f "$out"
hdiutil create -volname "MQTT Client" -srcfolder "$stage" -ov -format UDZO "$out" >/dev/null
echo "$out"
