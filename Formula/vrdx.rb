class Vrdx < Formula
  desc "Engineering decisions in portable Markdown"
  homepage "https://github.com/niklas-heer/vrdx"
  version "0.4.1"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.1/vrdx-v0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "673ef6b031595ddac517c809323f20d3a164d9edac4246262ddba95471bfb552"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.1/vrdx-v0.4.1-x86_64-apple-darwin.tar.gz"
      sha256 "4d76646310e4e7d2483ef0cf1b49d1bd87e0d9802a06adbf4c4a9cfb574fc8a2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.1/vrdx-v0.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "f23ae57760eba1a5d101f0718338a40ebc3d3abafc704d78bf3dad74c7573d96"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.1/vrdx-v0.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6cfad82a97b0b2e3c23343f405ee092a1628390a65bd6785ec25253aaae1c0ec"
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
