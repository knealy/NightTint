# NightTint

Universal macOS menu bar app (Apple Silicon + Intel) for late-night coding in the dark. Automatically uses zero-overhead GPU gamma LUTs (`CGSetDisplayTransferByTable`) on standard SDR displays and seamless click-through overlays on HDR displays, Sidecar, and AirPlay—plus per-display brightness offsets for multi-monitor setups.

## Direct Download (No Terminal Required)
1. Download **`NightTint-macOS-Universal.zip`** from the [Latest Release](https://github.com).
2. Double-click to unzip and drag **`NightTint.app`** into your **Applications** folder.
3. Right-click **`NightTint.app`** → **Open** (first launch only, since it isn't notarized with a paid Apple Developer ID), then enable **Open at Login** in *System Settings → General → Login Items* if desired.

## Install from Source (Terminal)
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
