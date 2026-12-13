#!/bin/bash
# Installs Kullanım to ~/Applications and opens its claude.ai sign-in window.
# It downloads the ready-made app from the GitHub release and checks its SHA-256 before installing.
# Nothing else to install: no Xcode, no Homebrew, no account.
set -euo pipefail

VERSION="1.0.0"
SHA256="b65a43c0caf30e12f71fdfce75bf58ec2e9f0a217289d76c3e2068099821b9dd"
REPO="https://github.com/sahintekten/kullanim"
APP="$HOME/Applications/Kullanim.app"
EXT="$HOME/Applications/Kullanim Chrome"
EXT_ID="acjapefffdijkmdaccfimfcponjncmlc"
HOSTS="$HOME/Library/Application Support/Google/Chrome/NativeMessagingHosts"

main() {
if [ "$(uname -s)" != "Darwin" ]; then echo "Kullanım runs on macOS only."; exit 1; fi
MAJOR=$(sw_vers -productVersion | cut -d. -f1)
if [ "$MAJOR" -lt 13 ]; then echo "Kullanım needs macOS 13 or later."; exit 1; fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" && pwd)"
if [ -f "$SRC/Sources/main.swift" ] && [ "${1:-}" = "--from-source" ]; then
  # Run from a cloned copy with --from-source: build here (needs Apple's Command Line Tools).
  if ! xcrun --find swiftc >/dev/null 2>&1; then
    echo "Building from source needs Apple's Command Line Tools: run  xcode-select --install"
    exit 1
  fi
  echo "Building from source..."
  PKG="$WORK/pkg"
  mkdir -p "$PKG/Kullanim.app/Contents/MacOS" "$PKG/chrome"
  swiftc -O -swift-version 5 "$SRC/Sources/main.swift" -o "$PKG/Kullanim.app/Contents/MacOS/Kullanim"
  cp "$SRC/Info.plist" "$PKG/Kullanim.app/Contents/Info.plist"
  codesign --force --sign - "$PKG/Kullanim.app" 2>/dev/null
  cp "$SRC/chrome/manifest.json" "$SRC/chrome/background.js" "$PKG/chrome/"
else
  echo "Downloading Kullanım $VERSION..."
  ZIP="$WORK/Kullanim.zip"
  curl --proto =https --tlsv1.2 -fsSL "$REPO/releases/download/v$VERSION/Kullanim-$VERSION.zip" -o "$ZIP"
  GOT=$(shasum -a 256 "$ZIP" | cut -d' ' -f1)
  if [ "$GOT" != "$SHA256" ]; then
    echo "The download does not match the published checksum, so nothing was installed."
    echo "expected $SHA256"
    echo "got      $GOT"
    exit 1
  fi
  ditto -x -k "$ZIP" "$WORK"
  PKG="$WORK/Kullanim-$VERSION"
fi

pkill -x Kullanim 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf "$APP"
mv "$PKG/Kullanim.app" "$APP"

# Chrome extension folder (loaded once by hand: Chrome does not let scripts install extensions).
rm -rf "$EXT"
mkdir -p "$EXT"
cp "$PKG/chrome/manifest.json" "$PKG/chrome/background.js" "$EXT/"

# Lets only that extension hand the percentages to the menu bar app (Chrome "native messaging").
mkdir -p "$HOSTS"
cat > "$HOSTS/local.kullanim.json" <<JSON
{
  "name": "local.kullanim",
  "description": "Kullanım: writes the claude.ai plan usage to the menu bar",
  "path": "$APP/Contents/MacOS/Kullanim",
  "type": "stdio",
  "allowed_origins": ["chrome-extension://$EXT_ID/"]
}
JSON

"$APP/Contents/MacOS/Kullanim" --login-on >/dev/null 2>&1 || true
open "$APP" --args --connect

echo
echo "Done. The ring with a percentage is now in your menu bar."
echo
echo "A window has opened: sign in to claude.ai there once. The reading then refreshes"
echo "every 3 minutes, whichever browser you use. (You can also open it later:"
echo "click the ring > Connect to claude.ai.)"
echo
echo "Chrome users can use the extension instead of signing in: see the README."
}

main "$@"
