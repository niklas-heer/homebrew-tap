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
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.5/repot-0.4.5-aarch64-apple-darwin.tar.gz"
      sha256 "01349f0ef5b4ad9ac03e6e48395ab07cc4794ec64018b18fa0948ac0e0da2110"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.5/repot-0.4.5-x86_64-apple-darwin.tar.gz"
      sha256 "88f97653d61e2893f93dc3d470cd5ea8d6b2652b17eff7ec27ed21310ab162ad"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.5/repot-0.4.5-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9885cd39a21e5a9fe1369720be105801bdacc7f91c6ff9f07375218ad3a6280b"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.5/repot-0.4.5-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "34a7fd9f0ab6258dede954088251458165ca48c316f0053b0a07970d4def80d4"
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
