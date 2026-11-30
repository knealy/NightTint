#!/bin/bash
set -e

PLIST="$HOME/Library/LaunchAgents/com.local.nighttint.plist"

launchctl unload "$PLIST" 2>/dev/null || true
pkill -x NightTint 2>/dev/null || true
rm -f "$PLIST"
rm -rf "$HOME/Applications/NightTint.app"
defaults delete com.local.nighttint 2>/dev/null || true

swift -e 'import CoreGraphics; CGDisplayRestoreColorSyncSettings()'
echo "NightTint uninstalled and display colors restored."
