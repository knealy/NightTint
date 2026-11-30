# NightTint

Lightweight native macOS menu bar app for Apple Silicon that controls display brightness, deep red tinting, white point reduction, and contrast curves directly via CoreGraphics gamma LUTs (`CGSetDisplayTransferByTable`)—ideal for external TVs and monitors where macOS hardware backlight controls don't work.

## Install

```bash
./install.sh
```

## Global Shortcuts
- **⌃⌥⌘N** — Smoothly toggle NightTint on/off
- **⌃⌥⌘↑ / ⌃⌥⌘↓** — Increase / decrease brightness by 10%
- **⌃⌥⌘P** — Cycle presets (`Mild`, `Deep`, `Cave`)
- **⌥ Option + Click** a preset button — Save current slider values to that slot

## Uninstall

```bash
./uninstall.sh
```

## Install via Homebrew

```bash
brew install --formula https://githubusercontent.com
brew services start nighttint
```
