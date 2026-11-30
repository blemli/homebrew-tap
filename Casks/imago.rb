cask "imago" do
  version "1.0.1"
  sha256 "7c6ec8c3ed00152e7b762779450d8373b6bdf0a2318e58e35e47821b2d96201a"

  # Sindre Sorhus ships direct downloads as per-release Dropbox links, so the URL
  # cannot be derived from the version; livecheck still flags new releases.
  url "https://www.dropbox.com/scl/fi/3vgrzu42y0b8ex4ucer9w/Imago-#{version}-1774386003.zip?rlkey=6m80smt12qv8dccxlb4uk8sfw&raw=1"
  name "Imago"
  desc "Generate images from text using Flux 2"
  homepage "https://sindresorhus.com/imago"

  livecheck do
    url :homepage
    strategy :page_match
    regex(/Imago-(\d+(?:\.\d+)+)-\d+\.zip/i)
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Imago.app"

  zap trash: [
    "~/Library/Application Support/com.sindresorhus.Imago",
    "~/Library/Preferences/com.sindresorhus.Imago.plist",
  ]
end
