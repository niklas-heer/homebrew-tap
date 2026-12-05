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
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.2/sideporch-0.7.2-aarch64-apple-darwin.tar.gz"
      sha256 "c12b3f60bc5040fe12349cd50566ee00c222e40d2ac76a6a491a8b629effdbae"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.2/sideporch-0.7.2-x86_64-apple-darwin.tar.gz"
      sha256 "4f68b70ddf64ba914bc5ef91597771d399c8ad68a2dd80eeaf163436112b1908"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.2/sideporch-0.7.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "ba3986b4619692e70700008cbca737aa0e287f661c76900f1be37a16eaa34cd8"
    end

    on_intel do
      url "https://github.com/niklas-heer/sideporch/releases/download/v0.7.2/sideporch-0.7.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "c721c919ecb0c987013f3174a17d653422deda9f8332b974a7cf7d3fade779c1"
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
