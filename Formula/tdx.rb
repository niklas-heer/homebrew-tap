class Tdx < Formula
  desc "Your todos, in markdown, at terminal speed"
  homepage "https://github.com/niklas-heer/tdx"
  version "0.15.4"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-arm64"
      sha256 "b3e3a0298b1817299dfad9eb12e0ef87558c5c302d5b47f796958a0bbc5463c5"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-amd64"
      sha256 "1620f5c993d59599ee6cfa38834b3737b69e1bc7cef59c9ce769cc8b3029ef3e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-arm64"
      sha256 "849f15a3ad972869822daa9c693ec16d57879ef1dc9666dbf4a8622940492586"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-amd64"
      sha256 "c7fba68a5f060467b2bb5c9c61c2477b5ea591bc81137cd5aa15f315efad97d7"
    end
  end

  def install
    bin.install Dir["tdx-*"].first => "tdx"
  end

  test do
    system bin/"tdx", "--help"
  end
end
