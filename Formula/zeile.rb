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
      url "https://github.com/niklas-heer/zeile/releases/download/v1.8.0/zeile-v1.8.0-aarch64-apple-darwin.tar.gz"
      sha256 "429081240e0e49bf9355ea07685f8bd786b9ba05631ca59e054662b11fdcaeb4"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/niklas-heer/zeile/releases/download/v1.8.0/zeile-v1.8.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d58c80a43f50e3d8bfc7ba2ed16e32106048f46e7bd43e0c6350074d44aa16b0"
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
