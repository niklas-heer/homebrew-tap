class Quirl < Formula
  desc "Everything you need, mixed in"
  homepage "https://github.com/niklas-heer/quirl"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.0/quirl-v0.9.0-aarch64-apple-darwin.tar"
      sha256 "ad42b307e8c625e6a62f812d5154dc0b4a9181c71ff30ea49c06179cdf51096f"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.0/quirl-v0.9.0-x86_64-apple-darwin.tar"
      sha256 "3ff3b502fcc08181c8b32613e384eabbc6363a3340018cc5246b82ea22c5f759"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.0/quirl-v0.9.0-aarch64-unknown-linux-gnu.tar"
      sha256 "80dcf7e9b6b76505287c8305ee9010d895633e9a204d299412538d3e25cfe3aa"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.0/quirl-v0.9.0-x86_64-unknown-linux-gnu.tar"
      sha256 "09b140df7e5523996a2c2cc250927240ca89b358dcba02802c220481a35e29b1"
    end
  end

  def install
    bin.install "bin/quirl"
    (pkgshare/"licenses").install "LICENSE", "THIRD_PARTY_NOTICES.md", "THIRD_PARTY_LICENSES.txt"
  end

  test do
    assert_match "quirl 0.9.0", shell_output("#{bin}/quirl --version")
    %w[LICENSE THIRD_PARTY_NOTICES.md THIRD_PARTY_LICENSES.txt].each do |notice|
      assert_path_exists pkgshare/"licenses"/notice
    end
  end
end
