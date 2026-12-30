class Besuch < Formula
  desc "Run small scripts from GitHub and choose what they may do"
  homepage "https://besuch.nheer.io"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.2.0/besuch-0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "5ee930e897477a3e85c49ee675dabb271637a2a38439d4f64e1b3183e31fdd6e"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.2.0/besuch-0.2.0-x86_64-apple-darwin.tar.gz"
      sha256 "ded96d404c65cb439b27cc5a06b7f9df0d62ce032b60b32cae523340580ec468"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.2.0/besuch-0.2.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "7cdc28155562884696e518ea1988d403616ac36c0bd5bbf481e4e740e4ee0149"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.2.0/besuch-0.2.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "338499207f4b093e87247d7cfed0e327c6ed0a0e66ecdc1981093cd763a5a3fc"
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
