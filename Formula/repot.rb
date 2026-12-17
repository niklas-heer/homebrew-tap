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
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.6/repot-0.4.6-aarch64-apple-darwin.tar.gz"
      sha256 "612071909479b4965d49ab9f89ec7da84fe5c1a6f62e2323e5d14eefe917df79"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.6/repot-0.4.6-x86_64-apple-darwin.tar.gz"
      sha256 "a9cd1d51a47d97ca4f44eeee0dcfb4859473f045c9ca828d62cb29d1ea1fce7a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.6/repot-0.4.6-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "23a0ba2bd56da84775febc3a298dfd12ec2a2f750312bb070ab9df1a407ee236"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.6/repot-0.4.6-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "cebc77993430d8d1b7f8ef39fb3b6938dd2637d46725c7286ee46503cd04fb47"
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
