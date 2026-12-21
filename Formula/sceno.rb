class Sceno < Formula
  desc "Declarative architecture diagrams and slide decks from KDL"
  homepage "https://github.com/niklas-heer/sceno"
  license "MIT"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.0/sceno_darwin_arm64.tar.gz"
      sha256 "7dde9331c16db229fef32a87822e178f9d2335bd5e7f6df675af21094f88a377"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.0/sceno_darwin_amd64.tar.gz"
      sha256 "156ade0bc28ed48b98c9a377964c25a2c8d9d058aec2b4b069965dac87352bf8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.0/sceno_linux_arm64.tar.gz"
      sha256 "e52e03b03b90a56abe8222fdc729738be6ad2d87e630ef34396729bb3d3b62aa"
    end

    on_intel do
      url "https://github.com/niklas-heer/sceno/releases/download/v0.6.0/sceno_linux_amd64.tar.gz"
      sha256 "b39d6582f0195015c995748dad31d15fc7d162cab586ffe808b1b0e21c24416e"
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
