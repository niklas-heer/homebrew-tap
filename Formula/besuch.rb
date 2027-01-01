class Besuch < Formula
  desc "Run small scripts from GitHub and choose what they may do"
  homepage "https://besuch.nheer.io"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.5.0/besuch-0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "6cba39fc6820219f0f6bbdf23bb09dcecda926a007ce2baf932c48ef5d8a394e"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.5.0/besuch-0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "e842f9cb8b52156060e18b035808974290e3895173ea65dd75064ed997753af8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.5.0/besuch-0.5.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e78d15dc029d8dfe4d5a368e41a2acb7b433909d3474eafb0306ed2d23d3b8f1"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.5.0/besuch-0.5.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "2ed6b14de5b6417349c739411a2a4bc65f702a9c90aa3a60451090112f264584"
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
