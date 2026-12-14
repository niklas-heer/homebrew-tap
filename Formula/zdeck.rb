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
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.9.0/zdeck-v0.9.0-aarch64-apple-darwin.tar.gz"
      sha256 "5b73ffd84c7d770dd7082cdb44658c15e25208a6df671f8595a2c9c316b9de2e"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.9.0/zdeck-v0.9.0-x86_64-apple-darwin.tar.gz"
      sha256 "72927da77900f86b8c9163003692987eb4a70bc5811b1e8f7894fca3a46bee03"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.9.0/zdeck-v0.9.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "65bdb698770eb3cbe3ca134ef6d574599f35c795b35d83df7f6958cc74468ddc"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.9.0/zdeck-v0.9.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b1297861355df82936a8376cbd5c0b978185e4b713e6f99862ef58bdeaae7633"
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
