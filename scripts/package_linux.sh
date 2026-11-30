#!/bin/sh
# Run on Linux (Flutter can't build Linux apps elsewhere). Builds the app and
# packs it as a tar.gz with a .desktop file and icon.
# Needs: clang cmake ninja-build pkg-config libgtk-3-dev libsecret-1-dev
#        libjsoncpp-dev (flutter_secure_storage uses libsecret).
# Output: dist/MQTT-Client-<version>-linux-x64.tar.gz
set -eu
cd "$(dirname "$0")/.."

version=$(sed -n 's/^version: \([0-9.]*\).*/\1/p' pubspec.yaml)
flutter build linux --release

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
dir="$stage/mqtt-client"
cp -R build/linux/x64/release/bundle "$dir"
cp linux/packaging/mqtt-client.desktop "$dir/"
cp assets/icon/icon.png "$dir/mqtt-client.png" 2>/dev/null || true

mkdir -p dist
out="dist/MQTT-Client-$version-linux-x64.tar.gz"
tar -C "$stage" -czf "$out" mqtt-client
echo "$out"
