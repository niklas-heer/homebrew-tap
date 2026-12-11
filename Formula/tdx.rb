class Tdx < Formula
  desc "Your todos, in markdown, at terminal speed"
  homepage "https://github.com/niklas-heer/tdx"
  version "0.15.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-arm64"
      sha256 "bc8961ad619ca8b8cf756521dd796fbdc2afb9a4d6833860cf4fbf2508d98a8a"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-darwin-amd64"
      sha256 "84fc731a433694b5e502206761997ede88faebcdc5d10acd418de0bce1cf0ef5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-arm64"
      sha256 "c02ffe9137a1d6a5070fed94c89898f48ae5042075686c3a1a5de97244acaf8a"
    end

    on_intel do
      url "https://github.com/niklas-heer/tdx/releases/download/v#{version}/tdx-linux-amd64"
      sha256 "6b6a625b92ec71d08bfc5ae609d44ca1afabd60d7eeaf0ef574f670339a9c46f"
    end
  end

  def install
    bin.install Dir["tdx-*"].first => "tdx"
  end

  test do
    system bin/"tdx", "--help"
  end
end
