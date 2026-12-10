class Zdeck < Formula
  desc "Inline IDE interface over a persistent Zsh or Bash session"
  homepage "https://github.com/niklas-heer/zdeck"
  license "MIT"

  head do
    url "https://github.com/niklas-heer/zdeck.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.4.3/zdeck-v0.4.3-aarch64-apple-darwin.tar.gz"
      sha256 "bda6bc26db43a91386972b153bbce0b7bfc504576f9e20e1e236a24c11b4e33d"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.4.3/zdeck-v0.4.3-x86_64-apple-darwin.tar.gz"
      sha256 "092ca07c833e186002786db93cf3d042a2aeee41f746f92f18c9fb8c411bb7ae"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.4.3/zdeck-v0.4.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0242aa38625cb04464c9910fa3781bfc511a89fdc07f06523a8b71a16745c888"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.4.3/zdeck-v0.4.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "23bf50df3e9c890e0f58713167dbe4853866600a68888ab2462062b2247fcfa0"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/zdeck-cli")
    else
      bin.install "zdeck"
    end
  end

  def caveats
    return unless OS.linux?

    <<~EOS
      zdeck wraps Zsh by default. Install zsh with your system package
      manager, or run `zdeck --shell bash`.
      The Linux release binaries require host glibc 2.39 or newer.
    EOS
  end

  test do
    expected = build.head? ? "zdeck " : "zdeck #{version}"
    assert_match expected, shell_output("#{bin}/zdeck --version")
    assert_match "tokyo-night", shell_output("#{bin}/zdeck themes")

    bash_report = JSON.parse(shell_output("#{bin}/zdeck doctor --shell bash --json"))
    assert bash_report.fetch("healthy")
    bash_check = bash_report.fetch("checks").find { |check| check.fetch("name") == "bash" }
    assert_equal "ok", bash_check.fetch("status")

    if OS.mac?
      zsh_report = JSON.parse(shell_output("#{bin}/zdeck doctor --shell zsh --json"))
      assert zsh_report.fetch("healthy")
      zsh_check = zsh_report.fetch("checks").find { |check| check.fetch("name") == "zsh" }
      assert_equal "ok", zsh_check.fetch("status")
    end
  end
end
