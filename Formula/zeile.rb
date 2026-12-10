class Zeile < Formula
  desc "GPU-rendered modal code editor in Rust powered by Rune and Morrow"
  homepage "https://github.com/niklas-heer/zeile"
  license "MIT"

  head do
    url "https://github.com/niklas-heer/zeile.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/niklas-heer/zeile/releases/download/v0.5.1/zeile-v0.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "6082a8b623fa556c20bfc3323b1c727a717758ded9820cf9c7fdd096cb89d673"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/niklas-heer/zeile/releases/download/v0.5.1/zeile-v0.5.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "52575255a59204e05e1a84c5232ed7c355a8e57db5e378808f6304ae81c76613"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/zeile-app")
    else
      bin.install "zeile"
    end
  end

  def caveats
    return unless OS.linux?

    <<~EOS
      The Linux release binary requires host glibc 2.39 or newer.
    EOS
  end

  test do
    expected = build.head? ? "zeile " : "zeile #{version}"
    assert_match expected, shell_output("#{bin}/zeile --version")

    doctor = JSON.parse(shell_output("#{bin}/zeile doctor --json"))
    assert doctor.fetch("ok")

    themes = JSON.parse(shell_output("#{bin}/zeile theme list --json"))
    assert_operator themes.fetch("builtin"), :>=, 40
  end
end
