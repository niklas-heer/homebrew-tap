class Besuch < Formula
  desc "Run small scripts from GitHub and choose what they may do"
  homepage "https://besuch.nheer.io"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.3.0/besuch-0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "dcecc92fd29934832cc1de3bf3370c6ba798f719c4642493f61d13f8ab737f52"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.3.0/besuch-0.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "baf6dbf07919124f54560167f5f6e7daf188f31f6488581da75a26431ceef852"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.3.0/besuch-0.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "ea3c7b5981d308ba98b8044851b7a4803d3a6ebaefbc3edc0a63d7d23281a483"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.3.0/besuch-0.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4ca500653d7e2b84362040d5e035f1b121a53168f6b05bc0feee7652507db9e1"
    end
  end

  def install
    bin.install "besuch"
    pkgshare.install "examples"
    prefix.install "THIRD_PARTY_LICENSES.txt"
  end

  test do
    assert_match "besuch #{version}", shell_output("#{bin}/besuch --version")
    (testpath/"notes.txt").write "one\ntwo\n"
    script = pkgshare/"examples/report.mr"
    # Besuch 0.1.0 counts /var/tmp, where Homebrew tests on Linux, as a system folder.
    run = "#{bin}/besuch run --accept medium --block 'exec git'"
    assert_match "2 lines", shell_output("#{run} #{script} notes.txt")
    # A built app runs without the command that made it.
    system bin/"besuch", "build", "-o", "report", script
    assert_match "2 lines", shell_output("./report notes.txt")
  end
end
