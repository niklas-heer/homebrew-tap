class Besuch < Formula
  desc "Run small scripts from GitHub and choose what they may do"
  homepage "https://besuch.nheer.io"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.1.0/besuch-0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "d2a57aba1fe968f77c58d1df221b8c7914831a7de2b800d215c86b0f4c0d02ae"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.1.0/besuch-0.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "aa1b327b81c4c8a1f49e275d63a5be5fa17e8ecf5e0b94abc20d103fc512dd25"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.1.0/besuch-0.1.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "72229219dd6c801af7e20d8b5bed2d9fae953260d93900c03fd1f8a58d96ec52"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.1.0/besuch-0.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "cee9b7bb584164aafe61c38b4736c0d7649cd5c573cf7247a3239ea6eb3d3213"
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
