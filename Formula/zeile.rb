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
      url "https://github.com/niklas-heer/zeile/releases/download/v0.4.0/zeile-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "aa564f038497445f40bb2acbbe74fd28c092a9d7e745c3c7490a4cd968a639d8"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/niklas-heer/zeile/releases/download/v0.4.0/zeile-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "61fe8aa080217dbd28766781f061f772d9988f00741f6f7b52c35c36cad50d31"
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
