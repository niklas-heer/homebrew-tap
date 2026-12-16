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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.6/sideporch-0.7.6-aarch64-apple-darwin.tar.gz"
      sha256 "06db4005feda620949de42ec2cd8b2c8a824e8552c61c8c28cccf35db914eb92"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.6/sideporch-0.7.6-x86_64-apple-darwin.tar.gz"
      sha256 "f2ae9fde8326d2b589bb3a424f2d987684ef1c043bbdce66834b793ee31f3c42"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.6/sideporch-0.7.6-aarch64-unknown-linux-musl.tar.gz"
      sha256 "79034aa669684662b50d36e7579c98274c6dc32c902429c6248b0abd7f63327f"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.6/sideporch-0.7.6-x86_64-unknown-linux-musl.tar.gz"
      sha256 "b512062e9394cc8f36ca8756057943f59713514805e9c6e90945395194044bc4"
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
