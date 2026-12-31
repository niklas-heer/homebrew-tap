class Besuch < Formula
  desc "Run small scripts from GitHub and choose what they may do"
  homepage "https://besuch.nheer.io"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.4.0/besuch-0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "8d06df75ccba408abd3b8cbe28091ff1f96539e2b48410e31646923fb31edb76"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.4.0/besuch-0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "66d2628e8eda7d3c4b48b1cf4ddcedb837209b4a9162adc8518214e786b701db"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.4.0/besuch-0.4.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2c9f4908e0d0de0739bfce65c38f66ee68046c299700d43407348791d56647f9"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.4.0/besuch-0.4.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "cbdd818d4c2375c11dee25c695e02204dde8c4971a71e5613f903d650977af33"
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
