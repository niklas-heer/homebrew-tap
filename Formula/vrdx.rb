class Vrdx < Formula
  desc "Engineering decisions in portable Markdown"
  homepage "https://github.com/niklas-heer/vrdx"
  version "0.4.3"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.3/vrdx-v0.4.3-aarch64-apple-darwin.tar.gz"
      sha256 "7695a0b479119c8b665b99f399d31b317b562d7c17e351afd8439365bcaf33b3"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.3/vrdx-v0.4.3-x86_64-apple-darwin.tar.gz"
      sha256 "9f3592f145d0e320a3137ffff99d080e9847c3e8dcddfee3507e8f4dae8e89d9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.3/vrdx-v0.4.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "09c3bfe5332c664583198c875609485032a3154033575619b4a83504b234b948"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.3/vrdx-v0.4.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8de7a08717711e53db44383815a87923ecb49115bd94065d1b73be4d9dac299a"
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
