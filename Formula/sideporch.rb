class Sideporch < Formula
  desc "Small, self-hosted team chat that ships as one binary"
  homepage "https://github.com/niklas-heer/sideporch"
  license "MIT"

  head do
    url "https://github.com/niklas-heer/sideporch.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.2/sideporch-0.8.2-aarch64-apple-darwin.tar.gz"
      sha256 "5c3296837f3b6a5d6932152a18733efa2d8793806f8e7bd5dc2bf62cbc4aac2b"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.2/sideporch-0.8.2-x86_64-apple-darwin.tar.gz"
      sha256 "a84e57310ae00d17622d700734bead4079e58643c6f3a7ab4903fae3a09a62af"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.2/sideporch-0.8.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "03663c4dcf1de1cc9a3016426f0c133de950e7fe360b867565abe650d8e78d2b"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.2/sideporch-0.8.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "63fbd3fefa9a824dc51ae76249d53050985b72fdf820496d999e7061b135a1ab"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "sideporch"
    end
  end

  service do
    run [opt_bin/"sideporch", "--data", var/"sideporch"]
    keep_alive true
    log_path var/"log/sideporch.log"
    error_log_path var/"log/sideporch.log"
  end

  test do
    expected = build.head? ? "sideporch " : "sideporch #{version}"
    assert_match expected, shell_output("#{bin}/sideporch --version")
    port = free_port
    pid = spawn bin/"sideporch", "--data", testpath/"data", "--listen", "127.0.0.1:#{port}"
    begin
      healthy = 20.times.any? do
        sleep 0.5
        quiet_system "curl", "-fsS", "http://127.0.0.1:#{port}/healthz"
      end
      assert healthy, "sideporch did not answer on its health endpoint"
      assert_path_exists testpath/"data/sideporch.db"
      assert_match "/setup", shell_output("#{bin}/sideporch setup-link --data #{testpath}/data")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
