class Sceno < Formula
  desc "Declarative architecture diagrams and slide decks from KDL"
  homepage "https://github.com/niklas-heer/sceno"
  license "MIT"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.4/sceno_darwin_arm64.tar.gz"
      sha256 "59f0a997043c9c19292fde694eee939c138aa7cc684b9965a62613712f223e99"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.4/sceno_darwin_amd64.tar.gz"
      sha256 "00c7f3d4028538e0eecbd759432f2ffa5a8a73654522a24775edb830f9adaa2d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.4/sceno_linux_arm64.tar.gz"
      sha256 "66513658777e2a676306fe7a562f204e2be38ca8e34ebcc84c1b7df36834c986"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.4/sceno_linux_amd64.tar.gz"
      sha256 "410a9747e4f354bb0c1398736136e95929927d498415317d885f26f87fd2b91f"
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
