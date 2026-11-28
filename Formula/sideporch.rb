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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.1/sideporch-0.7.1-aarch64-apple-darwin.tar.gz"
      sha256 "a20a63d40cc5060a992607c8b34166c63143d2f82ec0c1de4883f45906ea401b"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.1/sideporch-0.7.1-x86_64-apple-darwin.tar.gz"
      sha256 "b227057afb84c9d3c937f7b2274e83e9aab72af79d0470c457c09b3e4875dd77"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.1/sideporch-0.7.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "87c6ef0af5d68bf1ceced157bc1670f9f2917516dd1c5ae6a2f67bdd344e3b08"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.1/sideporch-0.7.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ee5d872cf636f4c74e5c2ec73fdf12fe02f2ac04efe1eb6d4b5c9d8b6d3f9e12"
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
