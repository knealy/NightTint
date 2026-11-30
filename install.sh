#!/bin/bash
set -e

CONTENTS="$HOME/Applications/NightTint.app/Contents"
PLIST="$HOME/Library/LaunchAgents/com.local.nighttint.plist"

launchctl unload "$PLIST" 2>/dev/null || true
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources" "$HOME/Library/LaunchAgents"
cp AppIcon.icns "$CONTENTS/Resources/AppIcon.icns"

cat << 'PLIST_EOF' > "$CONTENTS/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0"><dict>
    <key>CFBundleExecutable</key><string>NightTint</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleIdentifier</key><string>com.local.nighttint</string>
    <key>CFBundleName</key><string>NightTint</string>
    <key>LSUIElement</key><true/>
</dict></plist>
PLIST_EOF

swiftc -O -parse-as-library -target arm64-apple-macos13.0 App.swift -o NightTint-arm64
swiftc -O -parse-as-library -target x86_64-apple-macos13.0 App.swift -o NightTint-x86_64
lipo -create -output "$CONTENTS/MacOS/NightTint" NightTint-arm64 NightTint-x86_64
rm -f NightTint-arm64 NightTint-x86_64

cat << AGENT_EOF > "$PLIST"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0"><dict>
    <key>Label</key><string>com.local.nighttint</string>
    <key>ProgramArguments</key><array><string>$CONTENTS/MacOS/NightTint</string></array>
    <key>RunAtLoad</key><true/>
</dict></plist>
AGENT_EOF

launchctl load "$PLIST"
echo "NightTint Universal (Apple Silicon + Intel) installed!"
