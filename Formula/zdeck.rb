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
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.1/zdeck-v1.1.1-aarch64-apple-darwin.tar.gz"
      sha256 "21eee7481ed324e5572b90a2c46ee8f982bc62c0b82d5b959f57e63e9d7fe56b"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.1/zdeck-v1.1.1-x86_64-apple-darwin.tar.gz"
      sha256 "645409669cd17ebed321860dd5990f59ee6c076d94ffccfc9d68646fafc29bd1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.1/zdeck-v1.1.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9dbd80fb393780940d70c35fdf9db69bbc1851251358cae9b6fcfd538261b65d"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.1.1/zdeck-v1.1.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "bea95f72a7f520e7b969c56882533e5401be524e742a80fdff63e27749cb0971"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/zdeck-cli")
      generate_completions_from_executable(bin/"zdeck", "completions")
    else
      bin.install "zdeck"
    end
  end

  def caveats
    text = <<~EOS
      Run `zdeck` to start your shell. Choose Bash or Zsh explicitly with
      `zdeck --shell bash` or `zdeck --shell zsh`.
    EOS
    text += "The Linux release binaries require host glibc 2.39 or newer.\n" if OS.linux? && !build.head?
    text
  end

  test do
    expected = build.head? ? "zdeck " : "zdeck #{version}"
    assert_match expected, shell_output("#{bin}/zdeck --version")
    assert_match "tokyo-night", shell_output("#{bin}/zdeck themes")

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
