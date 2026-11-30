class Nighttint < Formula
  desc "Universal macOS menu bar gamma LUT and HDR overlay dimmer/red-tint tool"
  homepage "https://github.com"
  url "https://github.com"
  sha256 "1d6170c93df99b0739773c0ff48cb976972309b453b5a13a1a6ba48fc121cedd"
  license "MIT"

  depends_on :macos

  def install
    system "swiftc", "-O", "-parse-as-library", "-target", "arm64-apple-macos13.0", "App.swift", "-o", "NightTint-arm64"
    system "swiftc", "-O", "-parse-as-library", "-target", "x86_64-apple-macos13.0", "App.swift", "-o", "NightTint-x86_64"
    system "lipo", "-create", "-output", "NightTint", "NightTint-arm64", "NightTint-x86_64"
    (prefix/"NightTint.app/Contents/MacOS").install "NightTint"
    (prefix/"NightTint.app/Contents/Resources").install "AppIcon.icns"
    (prefix/"NightTint.app/Contents/Info.plist").write <<~PLIST
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
      <plist version="1.0"><dict>
          <key>CFBundleExecutable</key><string>NightTint</string>
          <key>CFBundleIconFile</key><string>AppIcon</string>
          <key>CFBundleIdentifier</key><string>com.local.nighttint</string>
          <key>CFBundleName</key><string>NightTint</string>
          <key>LSUIElement</key><true/>
      </dict></plist>
    PLIST
    bin.install_symlink prefix/"NightTint.app/Contents/MacOS/NightTint"
  end

  service do
    run [opt_prefix/"NightTint.app/Contents/MacOS/NightTint"]
    keep_alive false
  end
end
