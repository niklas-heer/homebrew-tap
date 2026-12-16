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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.7/sideporch-0.7.7-aarch64-apple-darwin.tar.gz"
      sha256 "3995a622dc3ba86e548f0545064c6e21b6c9ed1d214e546fd295b5fe2783be5e"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.7/sideporch-0.7.7-x86_64-apple-darwin.tar.gz"
      sha256 "a0b0fc0de9c2f63a73faf05ec2e77279e0529d3635bd773ee54be133bcccddf7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.7/sideporch-0.7.7-aarch64-unknown-linux-musl.tar.gz"
      sha256 "ce9f0cb211d89d59a0211317c0a67843063839611bd226a6549f3bdbcfb7b827"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.7/sideporch-0.7.7-x86_64-unknown-linux-musl.tar.gz"
      sha256 "7fd7d691d1e6c1517938d69d3bc626552ce6a67f48eabdcc10055b1b3ba125a3"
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
