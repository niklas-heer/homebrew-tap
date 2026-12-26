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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.1/sideporch-0.8.1-aarch64-apple-darwin.tar.gz"
      sha256 "24ceafa16a11fce9dfbdd59013fd4e644e42d2f321c6286ccab760911c6f6609"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.1/sideporch-0.8.1-x86_64-apple-darwin.tar.gz"
      sha256 "af953c61a0f484db5ca21a257ebbce3552eab45f4a58a6c256cb4b7d971bf55d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.1/sideporch-0.8.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "54d184ee072eb4951c8f0e7b10cea2b7defa7e98469f38af3f60ba106e6c9fee"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.8.1/sideporch-0.8.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "83a2e01f2a3a45a4a8738ddc0dc6550382e9c5220ad302558b59562a2f138c78"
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
