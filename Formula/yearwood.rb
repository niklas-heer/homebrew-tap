class Yearwood < Formula
  desc "Embedded database with writable branches and replayable history"
  homepage "https://github.com/niklas-heer/yearwood"
  version "0.2.0"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/yearwood/releases/download/v0.2.0/yearwood-v0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "b9285484dcc0c010b70f34ab089c09ff08c2f72f0963e42f6331b1ac80e0cf88"
    end

    on_intel do
      url "https://github.com/niklas-heer/yearwood/releases/download/v0.2.0/yearwood-v0.2.0-x86_64-apple-darwin.tar.gz"
      sha256 "370b55233da42c0a89183c552f96c9f56e4788c9536e41eb2b7c2854260f1d89"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/yearwood/releases/download/v0.2.0/yearwood-v0.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "105819c68b91e68ade856c09789a755e9262959ab8f0a8a2a9bece0ce0c055f0"
    end

    on_intel do
      url "https://github.com/niklas-heer/yearwood/releases/download/v0.2.0/yearwood-v0.2.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "6617fab881ff129c9e3e324d17606f57d941c69eab002ef412fc270fb09b5a0a"
    end
  end

  def install
    bin.install "yearwood"
    doc.install "README.md", "docs", "licenses"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yearwood --version")
    system bin/"yearwood", "pricing", "shop.db", "refunds.html"
    assert_path_exists testpath/"refunds.html"
    system bin/"yearwood", "verify", "shop.db"
  end
end
