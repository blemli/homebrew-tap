cask "capture-one" do
  version "16.8.6.25"
  sha256 "9d971a175ad7bd4083b71824b08e61442d2ae33ea5a68412e2851e49a0ac5b92"

  # The download path carries a per-release hash, so bumps are manual: grab the new link from
  # https://www.captureone.com/en/account/download/confirmation?os=mac (needs a login).
  url "https://downloads.captureone.pro/d/mac/2e2c4e1682497c08c14464fd52536041b7ef5dd0/CaptureOne.Mac.#{version}.dmg"
  name "Capture One"
  desc "RAW photo editor"
  homepage "https://www.captureone.com/"

  livecheck do
    skip "Download page is behind a login and a Cloudflare challenge"
  end

  depends_on macos: :sonoma

  app "Capture One.app"

  zap trash: [
    "~/Library/Application Support/Capture One",
    "~/Library/Caches/com.captureone.captureone16",
    "~/Library/HTTPStorages/com.captureone.captureone16",
    "~/Library/Logs/Capture One",
    "~/Library/Preferences/com.captureone.captureone16.plist",
    "~/Library/Saved Application State/com.captureone.captureone16.savedState",
  ]
end
