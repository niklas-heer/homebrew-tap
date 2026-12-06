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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.3/sideporch-0.7.3-aarch64-apple-darwin.tar.gz"
      sha256 "8d8cdd2ffd97f62c0d2bc22d489a94486d27018813b058d33db91cfeab75b75a"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.3/sideporch-0.7.3-x86_64-apple-darwin.tar.gz"
      sha256 "1635d1b5a385aea937e49608a5756c54085ee144bc322974c6c7ad79a166ba6d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.3/sideporch-0.7.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e39800c722e337b5b6d01dd4b01734d12f5687e13e8d2a53926a27f9177aca65"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.3/sideporch-0.7.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "42afceb5e22a9df31f4449a00f804516d5864a689fc6ad96579d2c5931aeaa1e"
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
