class Sceno < Formula
  desc "Declarative architecture diagrams and slide decks from KDL"
  homepage "https://github.com/niklas-heer/sceno"
  license "MIT"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.1/sceno_darwin_arm64.tar.gz"
      sha256 "ce77ac314b969c8705c18eeaf8580bc3d6d728b0de0d69d60f352667ed0b2602"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.1/sceno_darwin_amd64.tar.gz"
      sha256 "cd1471f1f6b59ea89a1cbbad25f95880fa1e06fcba610bef4998abb62e4ccf01"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.1/sceno_linux_arm64.tar.gz"
      sha256 "a46ffbc9cb1b62eb711f2b4017523045a8485d6d094a00737f2c0a9d8a617764"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.1/sceno_linux_amd64.tar.gz"
      sha256 "d55d7a75139eef103b5ab7c89d392d48ad31659dcb9c5de86da8ad077d5d8a85"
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
