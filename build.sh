#!/bin/zsh
# Builds LargeType.app into ./build. "./build.sh install" also puts it in /Applications and opens it.
set -euo pipefail
cd "${0:A:h}"

APP="build/LargeType.app"
rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -target arm64-apple-macos14 Sources/*.swift -o "$APP/Contents/MacOS/LargeType"
swift make-icon.swift build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>LargeType</string>
  <key>CFBundleIdentifier</key><string>wtf.cosentino.largetype</string>
  <key>CFBundleExecutable</key><string>LargeType</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.2</string>
  <key>CFBundleVersion</key><string>3</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST

# A real identity (not ad-hoc) keeps the Accessibility permission across rebuilds.
codesign --force --options runtime -s "Developer ID Application" "$APP"
echo "Built $APP"

if [[ "${1:-}" == install ]]; then
  pkill -x LargeType || true
  rm -rf /Applications/LargeType.app
  ditto "$APP" /Applications/LargeType.app
  open /Applications/LargeType.app
  echo "Installed and opened"
fi
