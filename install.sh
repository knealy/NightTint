#!/bin/bash
set -e

APP_DIR="$HOME/Applications/NightTint.app/Contents/MacOS"
PLIST="$HOME/Library/LaunchAgents/com.local.nighttint.plist"

launchctl unload "$PLIST" 2>/dev/null || true
mkdir -p "$APP_DIR" "$HOME/Library/LaunchAgents"

cat << 'PLIST_EOF' > "$HOME/Applications/NightTint.app/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0"><dict>
    <key>CFBundleExecutable</key><string>NightTint</string>
    <key>CFBundleIdentifier</key><string>com.local.nighttint</string>
    <key>CFBundleName</key><string>NightTint</string>
    <key>LSUIElement</key><true/>
</dict></plist>
PLIST_EOF

swiftc -O -parse-as-library -target arm64-apple-macos14.0 App.swift -o "$APP_DIR/NightTint"

cat << AGENT_EOF > "$PLIST"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0"><dict>
    <key>Label</key><string>com.local.nighttint</string>
    <key>ProgramArguments</key><array><string>$APP_DIR/NightTint</string></array>
    <key>RunAtLoad</key><true/>
</dict></plist>
AGENT_EOF

launchctl load "$PLIST"
echo "NightTint installed and running in the menu bar!"
