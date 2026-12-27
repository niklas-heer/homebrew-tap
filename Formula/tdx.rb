class Tdx < Formula
  desc "Your todos, in markdown, at terminal speed"
  homepage "https://github.com/niklas-heer/tdx"
  version "1.0.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-arm64"
      sha256 "8f410137561e8c124d547867a36b37ca2fbb20692a933b16f34f41d87577da56"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-amd64"
      sha256 "db48af1813faf7ec103a4a58f2b90df9773ba9f5d11a7dba9cec9eae7cca99a8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-arm64"
      sha256 "7ca6df93271433343560b3da418ccf1cb526e2760080487d8bcff90e4f473b79"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-amd64"
      sha256 "ea1bd3293dde81d303e5f7c201e0dfc0d6760c90c8ccd29eff13a119d0781f13"
    end
  end

  def install
    bin.install Dir["tdx-*"].first => "tdx"
  end

  test do
    system bin/"tdx", "--help"
  end
end
