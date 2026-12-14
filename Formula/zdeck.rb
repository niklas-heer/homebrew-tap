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
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.6.0/zdeck-v0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "e1dc5c2e044dcbba4f052319abe9bcc864868ca374350a9c45af004d797898f2"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.6.0/zdeck-v0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "37854229083000e9c7f76e5301b9195497cee0d9ff09b5c7553a68c8f43de5e7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.6.0/zdeck-v0.6.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5efaa9fd69511ee1e93333b6068b7e4c46f85bb83bc5ff5386cd3174b6e7f93a"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.6.0/zdeck-v0.6.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fce2dd06e9b7031bec7cb40ba52e08c84448d954d8f17377f10d425965992a35"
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
