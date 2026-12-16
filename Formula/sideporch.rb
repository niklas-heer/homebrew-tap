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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.5/sideporch-0.7.5-aarch64-apple-darwin.tar.gz"
      sha256 "e821c74c9e6b992fc573ace66318cb24cde57de3b2a3a2dd0727d6184c54eb18"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.5/sideporch-0.7.5-x86_64-apple-darwin.tar.gz"
      sha256 "73e01b1f347380b2c01b075d947449ea3d4516a9e35dc050dd60fe1d1744dc21"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.5/sideporch-0.7.5-aarch64-unknown-linux-musl.tar.gz"
      sha256 "bc108b16f6548989151eeb9b5e34851a48763c1d937da81048c909ba9b2bcf4d"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.5/sideporch-0.7.5-x86_64-unknown-linux-musl.tar.gz"
      sha256 "34caeb64196e4eab2fc68163eb1a040e913670caa19239b18068ba02d89dc93c"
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
