class Sceno < Formula
  desc "Declarative architecture diagrams and slide decks from KDL"
  homepage "https://github.com/niklas-heer/sceno"
  license "MIT"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.3/sceno_darwin_arm64.tar.gz"
      sha256 "2086983ca3ade604ad40e2efc273b3a77c298386309e2a61d5563a93470dcf76"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.3/sceno_darwin_amd64.tar.gz"
      sha256 "ecc787bb708b905d046b93c283dba3bb479431b73f2fcb3ede531d400434619d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.3/sceno_linux_arm64.tar.gz"
      sha256 "b3ef9c7a0ee630e450b9c943dde50132c3cf51eac46910f53664949225137c69"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.3/sceno_linux_amd64.tar.gz"
      sha256 "3ab2e36c565e83aee524e72fd3e7037ba91c29ffb3b7c15d80cb84dfb13a2386"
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
