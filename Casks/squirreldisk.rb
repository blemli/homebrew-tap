cask "squirreldisk" do
  version "2.7.0"
  sha256 "3acf1bbf59ae9902fd1443da59fd7e2d55781891bae7df719f695468f34c4f4e"

  # universal (arm64 + x86_64) since 2.x, so no Rosetta needed any more
  url "https://github.com/adileo/squirreldisk/releases/download/v#{version}/SquirrelDisk-macOS.dmg",
      verified: "github.com/adileo/squirreldisk/"
  name "squirreldisk"
  desc "Beautiful, cross-platform, and super fast disk usage analysis tool"
  homepage "https://www.squirreldisk.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "SquirrelDisk.app"

  postflight do # ad-hoc signed: strip quarantine so Gatekeeper opens it (disqualifies for core tap)
    system_command "/usr/bin/xattr",
                   args: ["-rd", "com.apple.quarantine", "#{appdir}/SquirrelDisk.app"],
                   sudo: false
  end

  # the bundle id was com.squirreldisk.dev in 0.x
  zap trash: [
    "~/Library/Caches/com.squirreldisk.app",
    "~/Library/Caches/com.squirreldisk.dev",
    "~/Library/Saved Application State/com.squirreldisk.app.savedState",
    "~/Library/Saved Application State/com.squirreldisk.dev.savedState",
    "~/Library/WebKit/com.squirreldisk.app",
    "~/Library/WebKit/com.squirreldisk.dev",
  ]
end
