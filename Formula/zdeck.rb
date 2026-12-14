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
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.0/zdeck-v1.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "61317c72f4bb88d00d090d935a01b06b5d179b95f277cf7d9b048a15c828508d"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.0/zdeck-v1.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "54e397ddff63ae68a61271ebdd2de2b35fb51a55e928a6769726bf595921dcce"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.0/zdeck-v1.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "432bede048fc6c10c2aea8609fc5264352d4ecd9cdeef4ba8be31878f305ea58"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.0/zdeck-v1.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1599a99c4309f3d8a49563c5da2167da6c3e282f2a654262b73ee68992733800"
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
