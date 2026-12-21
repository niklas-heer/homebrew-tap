class Sceno < Formula
  desc "Declarative architecture diagrams and slide decks from KDL"
  homepage "https://github.com/niklas-heer/sceno"
  license "MIT"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.2/sceno_darwin_arm64.tar.gz"
      sha256 "c8d1cca435bb06385c6a3504e082d041131e117c34ed6b3d92433e6deb02a437"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.2/sceno_darwin_amd64.tar.gz"
      sha256 "8605b34654a54e4b17b784c50411d41c98d9068f215fee403dde0950e7abebec"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.2/sceno_linux_arm64.tar.gz"
      sha256 "59faf56e5fe87261d1cd8cf44b554e055e1c6ee90dba6686491911e684005042"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.2/sceno_linux_amd64.tar.gz"
      sha256 "82615e815876d7ab15ed9cd02bfd1509009daf0273862e29c1ba5b48813a9a83"
    end
  end

  def install
    bin.install "sceno"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sceno version")
    assert_match "agent handbook", shell_output("#{bin}/sceno docs --json")
  end
end
