class Vrdx < Formula
  desc "Engineering decisions in portable Markdown"
  homepage "https://github.com/niklas-heer/vrdx"
  version "0.5.0"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.5.0/vrdx-v0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "35d4d2fc986a362742348ad54025aae51e30d0ad44995baca6c0db3e3298cc24"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.5.0/vrdx-v0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "38e99bed5ec403254583619ae9ee063bcae015bd69c907dd6255992b6151cdf8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.5.0/vrdx-v0.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7f286e2528787285a48df0cf4354b9d2d3234b34cdf6f304be83263a50cb41c7"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.5.0/vrdx-v0.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3261ae0bb9c50b8d9217e597d54159beba600b047edda22d1215636845a3ca20"
    end
  end

  def install
    bin.install "vrdx"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vrdx --version")
    guide = JSON.parse(shell_output("#{bin}/vrdx guide --json"))
    assert guide.fetch("ok")
    (testpath/"decision.json").write guide.fetch("data").fetch("new_input").fetch("example").to_json
    system bin/"vrdx", "new", "--from-json", "decision.json", "--json"
    system bin/"vrdx", "validate"
    system bin/"vrdx", "fmt", "--check"
  end
end
