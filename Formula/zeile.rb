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
    depends_on macos: :sonoma

    on_arm do
      url "https://github.com/niklas-heer/zeile/releases/download/v1.5.0/zeile-v1.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "613bc1d42182174171793be5d64069d2c3b7800c9dd15a33d973799d03801ab3"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/niklas-heer/zeile/releases/download/v1.5.0/zeile-v1.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "f372df7f0813449c6f02b0f47df83b28b691e13c598c17657431a6a29ef555af"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/zeile-app")
    else
      bin.install "zeile"
      pkgshare.install "plugins", "examples", "presets", "docs", "crates", "site"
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

    unless build.head?
      assert_path_exists pkgshare/"plugins/editor.mr"
      assert_path_exists pkgshare/"docs/programming.md"
      catalog = JSON.parse(shell_output("#{bin}/zeile plugin catalog --json"))
      assert_operator catalog.fetch("count"), :>=, 12
    end

    doctor = JSON.parse(shell_output("#{bin}/zeile doctor --json"))
    assert doctor.fetch("ok")

    themes = JSON.parse(shell_output("#{bin}/zeile theme list --json"))
    assert_operator themes.fetch("builtin"), :>=, 40
  end
end
