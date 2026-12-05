class Sceno < Formula
  desc "Declarative architecture diagrams and slide decks from KDL"
  homepage "https://github.com/niklas-heer/sceno"
  license "MIT"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.1/sceno_darwin_arm64.tar.gz"
      sha256 "708e936b530e169b45d8e5052efac0c1957b1330ea51c30bb3a511c1ff28dad6"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.1/sceno_darwin_amd64.tar.gz"
      sha256 "f40a13f628923e17929b1168f19c978507bff97785e3ec9ec47cedf870103ff6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.1/sceno_linux_arm64.tar.gz"
      sha256 "275e65991c95856d4b1b6a7fa5d77e25cb4819bbe27355d71bcddfdc5280e79e"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.1/sceno_linux_amd64.tar.gz"
      sha256 "a39e063d4f962b64091a5bd283311eeac486f7075c99bdeb8eeb3e9e54dcbc8e"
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
