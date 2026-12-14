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
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.0.0/zdeck-v1.0.0-aarch64-apple-darwin.tar.gz"
      sha256 "f497413eb8d8d855d28a777fa1d4644ed29425b32c22d1381007758ded14dba5"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.0.0/zdeck-v1.0.0-x86_64-apple-darwin.tar.gz"
      sha256 "90b8e236cd55ffb674014f35f31d215b1e0eaf8819b5ff34615e3dcdb8034f10"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.0.0/zdeck-v1.0.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b1467f594f358b5feee57563d41217764d56a98f3673c727ccb013d909790a37"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.0.0/zdeck-v1.0.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2663258ea0ee49373ae6eaf211d7e316d8de5d60ca01581be2d5849c7c321588"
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
      Run `zdeck` to start your shell. Choose Bash or Zsh explicitly with
      `zdeck --shell bash` or `zdeck --shell zsh`.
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
