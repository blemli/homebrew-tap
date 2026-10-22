class Kamal < Formula
  desc "Deploy web apps in containers to servers running Docker with zero downtime"
  homepage "https://kamal-deploy.org"
  url "https://rubygems.org/gems/kamal-2.12.0.gem"
  sha256 "c51d1ab085e515470f98d0c0f043637122b5ebf76e8b610cb1fbbed0b7f9b8fa"
  license "MIT"

  livecheck do
    url "https://rubygems.org/api/v1/versions/kamal/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  depends_on "ruby"

  def install
    ENV["GEM_HOME"] = libexec
    # kamal's gem dependencies (sshkit, net-ssh, thor, ...) are resolved from rubygems.org at
    # install time instead of being vendored as checksummed resources. Trade-off: same trust
    # model as the upstream-recommended `gem install kamal` (HTTPS + rubygems index checksums),
    # but dependency versions are not pinned. In exchange, the autobump workflow can bump kamal
    # on its own; Homebrew has no tooling to regenerate Ruby resources (unlike Python).
    system "gem", "install", cached_download, "--no-document", "--install-dir", libexec, "--bindir", libexec/"bin"
    bin.install libexec/"bin/kamal"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kamal version")
  end
end
