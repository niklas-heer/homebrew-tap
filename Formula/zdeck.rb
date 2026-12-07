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
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.3.1/zdeck-v0.3.1-aarch64-apple-darwin.tar.gz"
      sha256 "b923cd52e6bd36cf9a35896d1f980dff9cbf77dcf55d5b9a72485747abe82b35"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.3.1/zdeck-v0.3.1-x86_64-apple-darwin.tar.gz"
      sha256 "eb8bc365e0ad77b46a24c5285485661dc817f036f7a6b9cd13cf6620d9084817"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.3.1/zdeck-v0.3.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "8d7e65ca7c7e117da13939e31f8a23967adf21c7d425098d17d62e9cf7d1d541"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.3.1/zdeck-v0.3.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "68ffc04129a8c80d0e1475297682655e1e5c2f83f57cb43c100f2f5d44a6f54e"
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
