#!/bin/sh
# Builds the release APK for direct download (not the Play Store).
# Signing: if android/key.properties exists it is used (see docs/RELEASE.md),
# otherwise the APK is signed with the debug key, which is fine for testing
# but means users must uninstall it before installing a properly signed one.
# Output: dist/MQTT-Client-<version>.apk
set -eu
cd "$(dirname "$0")/.."

version=$(sed -n 's/^version: \([0-9.]*\).*/\1/p' pubspec.yaml)
flutter build apk --release
mkdir -p dist
cp build/app/outputs/flutter-apk/app-release.apk "dist/MQTT-Client-$version.apk"
echo "dist/MQTT-Client-$version.apk"
