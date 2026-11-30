class Nighttint < Formula
  desc "Lightweight macOS menu bar gamma LUT dimmer and red-tint tool"
  homepage "https://github.com"
  url ""
  sha256 "55217ad751377ed911207d5abbbd1779eeb9ff24aabe47c605ee70e37bcbdbe4"
  license "MIT"

  depends_on :macos
  depends_on arch: :arm64

  def install
    system "swiftc", "-O", "-parse-as-library", "-target", "arm64-apple-macos14.0", "App.swift", "-o", "NightTint"
    (prefix/"NightTint.app/Contents/MacOS").install "NightTint"
    (prefix/"NightTint.app/Contents/Info.plist").write <<~PLIST
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
      <plist version="1.0"><dict>
          <key>CFBundleExecutable</key><string>NightTint</string>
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

  def caveats
    <<~EOS
      To start NightTint now and at login via Homebrew:
        brew services start nighttint
    EOS
  end
end
