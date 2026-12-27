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
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.3.0/zdeck-v1.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "6d4e10b4312d6f80217f69eb122abe7e88d7f2f194df801b3adc41cfd002b304"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.3.0/zdeck-v1.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "28ad6786eea6606afb4cbbc4b9cbe53fdfb8de21198626e8468ba6a24269a524"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.3.0/zdeck-v1.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b085c3fab2045956b9987047893305e10a5ac05223b26af53d18a64ecbb8c3d2"
    end

    on_intel do
      url "https://github.com/niklas-heer/zdeck/releases/download/v1.3.0/zdeck-v1.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "be62f2643b1b6477b71b2953938a5bf8dd640a921c25f189468c397cbef26ec2"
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
