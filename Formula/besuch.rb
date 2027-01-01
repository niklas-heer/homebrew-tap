class Besuch < Formula
  desc "Run small scripts from GitHub and choose what they may do"
  homepage "https://besuch.nheer.io"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.6.0/besuch-0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "e772f4d49596dffb81095c1ecf8285573d6f92e4417387d6400f28a2d56dc233"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.6.0/besuch-0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "76bf086e6a35f24613f756498232cb2986bbfc8c2782a66d16dcb4ab7b54ef42"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.6.0/besuch-0.6.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "d1b556294aabcf6fd0829479000b485cebc8c21779372abb5498833e8ada72d3"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.6.0/besuch-0.6.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "aea34ea487a29dbb6634676a23ccba04726762317e76949d56e64b9f133ab721"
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
