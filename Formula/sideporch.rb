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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.4/sideporch-0.7.4-aarch64-apple-darwin.tar.gz"
      sha256 "63eac9f73afcbbf918cd1d2ef1da306ed774ce8502df7a322c0b81658c20699e"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.4/sideporch-0.7.4-x86_64-apple-darwin.tar.gz"
      sha256 "8ddf1768f02ccef984fd81493ff64804eb40d4e791444c4ddddb3955bf046faf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.4/sideporch-0.7.4-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8b03faf8784f3baf746e888cf041da6334f6ae43eacbf6e4035d9dd7e835db39"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.4/sideporch-0.7.4-x86_64-unknown-linux-musl.tar.gz"
      sha256 "42690e15d0484f58510619068dabdc7cac49744402245ee8853ad8dcfbc460f5"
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
