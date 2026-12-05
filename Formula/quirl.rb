class Quirl < Formula
  desc "Everything you need, mixed in"
  homepage "https://github.com/niklas-heer/quirl"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.8.0/quirl-v0.8.0-aarch64-apple-darwin.tar"
      sha256 "f2936af88b0558d3ba7c8fec7b677034a47a7b8515fdb48bff6615863ae8eda8"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.8.0/quirl-v0.8.0-x86_64-apple-darwin.tar"
      sha256 "27f8a0539833e6266f0e52573230666e2213215a720edf0210bf6b75ff78d16a"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.8.0/quirl-v0.8.0-aarch64-unknown-linux-gnu.tar"
      sha256 "7af1de9c9db16df5fb511688f4ef47e49ea8d6c92941add2e493e7c0a4145ab9"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.8.0/quirl-v0.8.0-x86_64-unknown-linux-gnu.tar"
      sha256 "bb7bb0a29e81c1d86cb17f5213a512ee5d6c23402d99f2d995c5bf65474b1557"
    end
  end

  def install
    bin.install "bin/quirl"
    (pkgshare/"licenses").install "LICENSE", "THIRD_PARTY_NOTICES.md", "THIRD_PARTY_LICENSES.txt"
  end

  test do
    assert_match "quirl 0.8.0", shell_output("#{bin}/quirl --version")
    %w[LICENSE THIRD_PARTY_NOTICES.md THIRD_PARTY_LICENSES.txt].each do |notice|
      assert_path_exists pkgshare/"licenses"/notice
    end
  end
end
