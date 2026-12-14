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
      url "https://github.com/niklas-heer/zeile/releases/download/v1.3.0/zeile-v1.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "a3984aad9a1401319c4b9a0d20a9fc5ebe35af844bbaa10c7af7325254ff3fd0"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/niklas-heer/zeile/releases/download/v1.3.0/zeile-v1.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ab74404250e5c7455e972ccbacdcee71bc0271f76d12c040970c458fbaf3d9d4"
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
