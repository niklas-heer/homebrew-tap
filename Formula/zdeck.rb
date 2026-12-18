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
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.0/zdeck-v1.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "1a3992693bb61f4eb701d088d42d353af974d648a5b5c7f203c675d2cb4dc302"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.0/zdeck-v1.2.0-x86_64-apple-darwin.tar.gz"
      sha256 "1173ca892e18612457571762e980a24edfeefcadd94bf4639da4c9bd4d35e59f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.0/zdeck-v1.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "09b6480317f7d1983e2762ac373771e5b5c09493f72c2f4553867361e047b0e0"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.2.0/zdeck-v1.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fc416e01163dabd2030bbf6470f6ac7094db482edba28d522aed4f31e4e9df78"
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
    text += "The Linux release binaries require host glibc 2.39 or newer.\n" if OS.linux? && !build.head?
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
