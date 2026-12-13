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
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.5.0/zdeck-v0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "84e089d3d9abc4d60d0d741457a7c43589361a9fbf29067f46ba513f7d17116f"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.5.0/zdeck-v0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "d2a8a31caf809532a41ffad927e11caf63894435983a36fb5539ce149197f40c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.5.0/zdeck-v0.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "45ead93990c42cbec54fc901f4ebb66a9a9ebba2b70f5165d6c2c7147cb11a59"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v0.5.0/zdeck-v0.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5eb832b67b0479b24c7a27d449888242eaa80138196c28a3fbaa0c459c1922ad"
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
