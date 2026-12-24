#!/usr/bin/env zsh
# Builds "QR to Clipboard.app" into the build folder next to this script.
set -euo pipefail
cd "${0:A:h}" || exit 1

APP="build/QR to Clipboard.app"
rm -rf "${APP:?}"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

# Without -target, the app only runs on the macOS that built it, or later
swiftc -O -target "$(uname -m)-apple-macos14.0" -o "$APP/Contents/MacOS/QRToClipboard" Sources/*.swift
cp Info.plist "$APP/Contents/"
cp AppIcon.icns "$APP/Contents/Resources/"
codesign --force --sign - "$APP"

print -r -- "Built $PWD/$APP"
