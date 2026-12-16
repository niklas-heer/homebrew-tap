class Sceno < Formula
  desc "Declarative architecture diagrams and slide decks from KDL"
  homepage "https://github.com/niklas-heer/sceno"
  license "MIT"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.3/sceno_darwin_arm64.tar.gz"
      sha256 "9f76264dcc8ae79ea8d306703d2234adfb42aafc0b2f3b45af15232612f24269"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.3/sceno_darwin_amd64.tar.gz"
      sha256 "63f6a6e7c324bd6751c1957bc8fe1b8e6397795c9f2ca68c39a52d7915d92b89"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.3/sceno_linux_arm64.tar.gz"
      sha256 "89fffcaa7543d71eb38d9ad9bcae82357ebe235b6c2c6cc0710e01d1c9effdc7"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.5.3/sceno_linux_amd64.tar.gz"
      sha256 "2fa51b23103a333a235e6a03e49c6f19ee94d4dbc47e5500415f0211a30837dc"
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
