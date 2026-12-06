class Vrdx < Formula
  desc "Engineering decisions in portable Markdown"
  homepage "https://github.com/niklas-heer/vrdx"
  version "0.4.2"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.2/vrdx-v0.4.2-aarch64-apple-darwin.tar.gz"
      sha256 "00abe44aff683acf629c0356cf65f80111cb8107d7da91370aecd08a9c6aa26a"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.2/vrdx-v0.4.2-x86_64-apple-darwin.tar.gz"
      sha256 "ef868feaf98a17824c918b947db7198c363bc34207bb715ecba1db9dbe0eebd5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.2/vrdx-v0.4.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e94e5cf70b8076583084f78524e2c3c4422f2ede2cb34795f3569dade1edd3f2"
    end

    on_intel do
      url "https://github.com/niklas-heer/vrdx/releases/download/v0.4.2/vrdx-v0.4.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5a553102af49ac7748470cbdd323eb1fb79b683e375d07c99168507d3ac4b855"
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
