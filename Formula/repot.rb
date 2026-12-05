class Repot < Formula
  desc "Keep Git repositories organised, current and portable"
  homepage "https://github.com/niklas-heer/repot"
  license "MIT"

  head do
    url "https://github.com/niklas-heer/repot.git", branch: "main"

    depends_on "rust" => :build
  end

  depends_on "git"

  on_macos do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.1/repot-0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "cc528dd89273bbac5f38c295c25490bee275cf50496a4e39959c101277684568"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.1/repot-0.4.1-x86_64-apple-darwin.tar.gz"
      sha256 "38dcd2ef93dae24acebfc8aa849b7e3eec12fd7f683d1de9d67ca031c057a9c9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.1/repot-0.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "04e1ee594c25e0a72874ea1530b77d3cb4bdaf294e6c2be113450044ce003157"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.1/repot-0.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "30778819690759c444c7c64edfd8712fd3d10ccf06f573ce5c22571245856835"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "repot"
    end
    generate_completions_from_executable(bin/"repot", "completions")
  end

  test do
    expected = build.head? ? "repot " : "repot #{version}"
    assert_match expected, shell_output("#{bin}/repot --version")
    ENV["HOME"] = testpath
    ENV["GHQ_ROOT"] = testpath/"repos"
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    mkdir "repos"
    system "git", "init", "--quiet", testpath/"repos/example.test/team/project"
    listed = JSON.parse(shell_output("#{bin}/repot list --json"))
    assert_equal [(testpath/"repos/example.test/team/project").realpath.to_s], listed.map { |entry| entry["path"] }
    assert_match "Usage:", shell_output("#{bin}/repot --help")
  end
end
