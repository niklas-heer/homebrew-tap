class Zdeck < Formula
  desc "Interactive Bash and Zsh prompt with completions and task discovery"
  homepage "https://zdeck.nheer.io"
  license "MIT"

  head do
    url "https://github.com/niklas-heer/zdeck.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.1/zdeck-v1.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "331984bcc9203793d98e8d98b7efc2db02ed9cc3b2c88cafbfb96400c96c2a55"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.1/zdeck-v1.2.1-x86_64-apple-darwin.tar.gz"
      sha256 "fd3a7054b55a690ff165b21a606b154f4190b8535d6619fb451aff6d6ee14da0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.1/zdeck-v1.2.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ce0b37b3f5df1878e8ed9f2617ce6a0d6a0bcc9145a349d37ad0e849eede4f84"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.1/zdeck-v1.2.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ffc60edcc0e80f25bb113c8a4a9ec1745bd04c0ab24f39e0fc0f15fa28b454b3"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/zdeck-cli")
    else
      bin.install "zdeck"
    end
    generate_completions_from_executable(bin/"zdeck", "completions")
  end

  def caveats
    text = <<~EOS
      Run `zdeck` to start your shell. Choose Bash or Zsh explicitly with
      `zdeck --shell bash` or `zdeck --shell zsh`.
    EOS
    text += "The Linux release binaries require host glibc 2.28 or newer.\n" if OS.linux? && !build.head?
    text
  end

  test do
    expected = build.head? ? "zdeck " : "zdeck #{version}"
    assert_match expected, shell_output("#{bin}/zdeck --version")
    assert_match "tokyo-night", shell_output("#{bin}/zdeck themes")
    assert_path_exists bash_completion/"zdeck"
    assert_path_exists zsh_completion/"_zdeck"
    assert_path_exists fish_completion/"zdeck.fish"

    shells = ["bash"]
    shells << "zsh" if OS.mac?
    shells.each do |shell|
      report = JSON.parse(shell_output("#{bin}/zdeck doctor --shell #{shell} --json"))
      assert report.fetch("healthy")
    end

    # The starter plugin runs its own tests in the embedded Morrow runtime.
    system bin/"zdeck", "plugins", "new", "demo", "--dir", testpath
    plugin_report = JSON.parse(shell_output("#{bin}/zdeck plugins test #{testpath}/demo.mr --json"))
    assert plugin_report.fetch("ok")
    assert_operator plugin_report.fetch("passed"), :>, 0
  end
end
