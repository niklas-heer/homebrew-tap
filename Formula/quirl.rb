class Quirl < Formula
  desc "Everything you need, mixed in"
  homepage "https://github.com/niklas-heer/quirl"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.2/quirl-v0.9.2-aarch64-apple-darwin.tar"
      sha256 "15d9b2e44387db10e5f8457941bb330940878fdf6ee4624deed60186caaa0fb4"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.2/quirl-v0.9.2-x86_64-apple-darwin.tar"
      sha256 "b393d0c46882b77bca8dee1879b95a3521cadb61d6f2141ee868c9dc250398ff"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.2/quirl-v0.9.2-aarch64-unknown-linux-gnu.tar"
      sha256 "c8f7cbdcd412cc5befc5ab30a3d29b1498646495fe3dc79351714f83d08766d9"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.2/quirl-v0.9.2-x86_64-unknown-linux-gnu.tar"
      sha256 "d40e8cb0f2dc5faada841687d4dc3ed67b34c36ca5a3342718ffb82c39e0fcc3"
    end
  end

  def install
    bin.install "bin/quirl"
    (pkgshare/"licenses").install "LICENSE", "THIRD_PARTY_NOTICES.md", "THIRD_PARTY_LICENSES.txt"
  end

  test do
    assert_match "quirl 0.9.2", shell_output("#{bin}/quirl --version")
    %w[LICENSE THIRD_PARTY_NOTICES.md THIRD_PARTY_LICENSES.txt].each do |notice|
      assert_path_exists pkgshare/"licenses"/notice
    end
  end
end
