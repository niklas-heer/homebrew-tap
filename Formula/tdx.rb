class Tdx < Formula
  desc "Your todos, in markdown, at terminal speed"
  homepage "https://github.com/niklas-heer/tdx"
  version "0.15.6"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-arm64"
      sha256 "4354f0830413e6d6b500df98b17ca92839477c5a41a8d5416a10de0cd471b56f"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-amd64"
      sha256 "2e37265ea55bf7aa37ced1c22fe9eb518adf0f516bf1ecdf3bf4bd8de2e8ad08"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-arm64"
      sha256 "19ce38df7184ecc75d53aefc3f1f0a6da4a21fb7e9aa311488845dedecf89783"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-amd64"
      sha256 "c4e6fdc3d5364c0b5046bb52beccb8beda4e8bf53080812ae44dedc4b6dd2b8b"
    end
  end

  def install
    bin.install Dir["tdx-*"].first => "tdx"
  end

  test do
    system bin/"tdx", "--help"
  end
end
