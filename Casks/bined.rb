cask "bined" do
  version "0.2.5"
  sha256 "580a20383d4e7aa9a2504a89bbf3d81a89eedce19a3d7f1ef44a76e0bf04ad69"
  url "https://bined.exbin.org/download/?f=bined-#{version}.dmg"
  name "bined"
  desc "Free and open source binary/hex viewer/editor"
  homepage "https://bined.exbin.org/"
  livecheck do
    url "https://bined.exbin.org/download/"
    strategy :page_match
    regex(/href=.*?bined-(\d+\.\d+\.\d+)\.dmg/i)
  end
  app "BinEd.app"
  # Documentation: https://docs.brew.sh/Cask-Cookbook#stanza-zap
  # zap trash: "" #todo: add zap trash
  postflight do #avoid quarantine: disqualifies for core tap
    system_command "/usr/bin/xattr",
      args: ["-rd", "com.apple.quarantine", "#{appdir}/BinEd.app"],
      sudo: false
  end
end
