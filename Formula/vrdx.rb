class Vrdx < Formula
  desc "Engineering decisions in portable Markdown"
  homepage "https://github.com/niklas-heer/vrdx"
  version "0.4.4"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.4/vrdx-v0.4.4-aarch64-apple-darwin.tar.gz"
      sha256 "b4ab9462b47f81a9033ec2581fde1a900e84cbd5699e25dba05ec08bfeaa044c"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.4/vrdx-v0.4.4-x86_64-apple-darwin.tar.gz"
      sha256 "74dfcd0461a7046cc70297dd57ee01c7f93d9f5a154f5009a877c5b705e262c9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.4/vrdx-v0.4.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6157b9e3017b11688844b8302a95fb7331ea8bc57b3591ee0c4121ffcabb5fc9"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.4/vrdx-v0.4.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6877b8c38b3fe0411f703d94ef54e9f74e0ff9e5f93231e0939f987d28203453"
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
