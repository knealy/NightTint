#!/bin/bash
set -e
APP_DIR="$HOME/Applications"
CONTENTS="$APP_DIR/NightTint.app/Contents"
PLIST="$HOME/Library/LaunchAgents/com.local.nighttint.plist"
REPO="knealy/NightTint"
launchctl unload "$PLIST" 2>/dev/null || true
mkdir -p "$APP_DIR" "$HOME/Library/LaunchAgents"
TMP_DIR=$(mktemp -d)
ZIP_URL=$(curl -sL "https://github.com" | grep -o ""browser_download_url": *"[^"]*NightTint-macOS-Universal.zip"" | head -n 1 | cut -d""" -f4)
if [ -n "$ZIP_URL" ] && curl -fsSL "$ZIP_URL" -o "$TMP_DIR/NightTint.zip"; then
    rm -rf "$APP_DIR/NightTint.app" && unzip -q "$TMP_DIR/NightTint.zip" -d "$APP_DIR"
elif command -v gh >/dev/null 2>&1 && gh release download --repo "$REPO" -p "NightTint-macOS-Universal.zip" -D "$TMP_DIR" 2>/dev/null; then
    rm -rf "$APP_DIR/NightTint.app" && unzip -q "$TMP_DIR/NightTint-macOS-Universal.zip" -d "$APP_DIR"
else
    mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources"
    cp AppIcon.icns "$CONTENTS/Resources/AppIcon.icns"
    defaults write "$CONTENTS/Info" CFBundleExecutable -string "NightTint"
    defaults write "$CONTENTS/Info" CFBundleIconFile -string "AppIcon"
    defaults write "$CONTENTS/Info" CFBundleIdentifier -string "com.local.nighttint"
    defaults write "$CONTENTS/Info" CFBundleName -string "NightTint"
    defaults write "$CONTENTS/Info" LSUIElement -bool true
    swiftc -O -parse-as-library App.swift -o "$CONTENTS/MacOS/NightTint"
fi
rm -rf "$TMP_DIR"
xattr -cr "$APP_DIR/NightTint.app"
codesign --force --deep --sign - "$APP_DIR/NightTint.app"
defaults write "${PLIST%.plist}" Label -string "com.local.nighttint"
defaults write "${PLIST%.plist}" ProgramArguments -array "$CONTENTS/MacOS/NightTint"
defaults write "${PLIST%.plist}" RunAtLoad -bool true
launchctl load "$PLIST"
echo "NightTint installed and running!"
