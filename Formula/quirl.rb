class Quirl < Formula
  desc "Everything you need, mixed in"
  homepage "https://github.com/niklas-heer/quirl"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.1/quirl-v0.9.1-aarch64-apple-darwin.tar"
      sha256 "eab70b99c762e8a7587ed09579a3c6f151e77929dffc38c98e3b19694d26d39d"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.1/quirl-v0.9.1-x86_64-apple-darwin.tar"
      sha256 "61f326ff585280403bcdc06e167b6e669f29c4fa269d0b21738a4c4375fb51e0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.1/quirl-v0.9.1-aarch64-unknown-linux-gnu.tar"
      sha256 "915b38cbaba54b5d540182a3471e3314f82f57df2e9159c29c75f59f61880bd5"
    else
      url "https://github.com/niklas-heer/quirl/releases/download/v0.9.1/quirl-v0.9.1-x86_64-unknown-linux-gnu.tar"
      sha256 "7a568c01c48d6bbc09c970eb57b1b49dd506ba6d7c8aa87093b9338d4728e508"
    end
  end

  def install
    bin.install "bin/quirl"
    (pkgshare/"licenses").install "LICENSE", "THIRD_PARTY_NOTICES.md", "THIRD_PARTY_LICENSES.txt"
  end

  test do
    assert_match "quirl 0.9.1", shell_output("#{bin}/quirl --version")
    %w[LICENSE THIRD_PARTY_NOTICES.md THIRD_PARTY_LICENSES.txt].each do |notice|
      assert_path_exists pkgshare/"licenses"/notice
    end
  end
end
