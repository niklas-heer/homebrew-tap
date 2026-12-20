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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.8/sideporch-0.7.8-aarch64-apple-darwin.tar.gz"
      sha256 "4e755bf38e19aec477c6a8672569bec341874bc0b3708d7d51c95dade9389b3f"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.8/sideporch-0.7.8-x86_64-apple-darwin.tar.gz"
      sha256 "0af9c8a9d3dfa580fa8fbb488ab6116d3cde3dea370979265fb917518b787dce"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.8/sideporch-0.7.8-aarch64-unknown-linux-musl.tar.gz"
      sha256 "199bc45d7c53979d4359d0d688189ed5fddd79037d3335ef885ccce2cb28da62"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.8/sideporch-0.7.8-x86_64-unknown-linux-musl.tar.gz"
      sha256 "338d613dc1fe047faf6e20dcdcbc7dbaf91328f6313a76bfdf595e94f4f9360e"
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
