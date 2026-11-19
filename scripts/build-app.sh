#!/bin/bash
# Builds StandUpBuddy.app (menu-bar only, no Dock icon) in the project root.
set -euo pipefail
cd "$(dirname "$0")/.."

# Universal binary: runs on both Apple Silicon and Intel Macs.
ARCHS=(--arch arm64 --arch x86_64)
swift build -c release "${ARCHS[@]}"

APP="StandUpBuddy.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$(swift build -c release "${ARCHS[@]}" --show-bin-path)/StandUpBuddy" "$APP/Contents/MacOS/"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>StandUp Buddy</string>
    <key>CFBundleDisplayName</key><string>StandUp Buddy</string>
    <key>CFBundleIdentifier</key><string>local.standupbuddy</string>
    <key>CFBundleExecutable</key><string>StandUpBuddy</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST

codesign --force --sign - "$APP"
echo "Built $(pwd)/$APP"

# Zip for sharing (Slack, Drive, GitHub Releases).
ZIP="StandUpBuddy-mac.zip"
rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"
echo "Zipped $(pwd)/$ZIP"
shasum -a 256 "$ZIP"
