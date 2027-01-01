class Besuch < Formula
  desc "Run small scripts from GitHub and choose what they may do"
  homepage "https://besuch.nheer.io"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.7.0/besuch-0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "8e785780fb78c96b8a427cee8f1b853dd37f9c56281334bc0feacaf77a067bd7"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.7.0/besuch-0.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "6305462b146e141cc54e8c944d796dcfacc7736e5e8624912d00f86104d230c5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.7.0/besuch-0.7.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b4e6289cc238c759943016ba6effd8e4a14ec65764ef55042a9df2f06982ebed"
    end

    on_intel do
      url "https://github.com/morrow-lang/besuch/releases/download/v0.7.0/besuch-0.7.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "288204dfbaa44cb43d2d37239595ac87123fa32454e0b2038798ecbcee2052f4"
    end
  end

  def install
    bin.install "besuch", "besuch-window"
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
    # Besuch starts this program for its windows. Without a question it closes at once.
    # On Linux it needs glibc 2.35. On older systems, Besuch asks in the terminal.
    window_runs = OS.mac? || OS::Linux::Glibc.system_version >= "2.35"
    pipe_output("#{bin}/besuch-window ask", "", 0) if window_runs
  end
end
