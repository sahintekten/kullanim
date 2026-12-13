#!/bin/bash
# Builds the universal (Apple silicon + Intel) app and packs it for a GitHub release.
# Usage: ./release.sh   → dist/Kullanim-<version>.zip and its SHA-256
set -euo pipefail
cd "$(dirname "$0")"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" Info.plist)
OUT="dist/Kullanim-$VERSION"
rm -rf dist && mkdir -p "$OUT/Kullanim.app/Contents/MacOS" "$OUT/chrome"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" Sources/main.swift -o "$WORK/Kullanim-$arch"
done
lipo -create "$WORK/Kullanim-arm64" "$WORK/Kullanim-x86_64" -o "$OUT/Kullanim.app/Contents/MacOS/Kullanim"
cp Info.plist "$OUT/Kullanim.app/Contents/Info.plist"
codesign --force --sign - "$OUT/Kullanim.app"
cp chrome/manifest.json chrome/background.js "$OUT/chrome/"
(cd dist && ditto -c -k --norsrc --keepParent "Kullanim-$VERSION" "Kullanim-$VERSION.zip")
shasum -a 256 "dist/Kullanim-$VERSION.zip"
