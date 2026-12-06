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
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.3/repot-0.4.3-aarch64-apple-darwin.tar.gz"
      sha256 "4aee60b625f217f3fe29c724063d8664c7206f0d3f1f06dbf0be246b4b147b95"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.3/repot-0.4.3-x86_64-apple-darwin.tar.gz"
      sha256 "33dcc396e8ce2ade5ef6d15a1118dd753e1e37b0c0c1ddd4212b154fcd031e7f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.3/repot-0.4.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "05c89bf31649f09fb530c2b41d421150c1996fd09823415d2d094be4a7e69d76"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.3/repot-0.4.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fba4d211039ff7b32728aa5fad06688f4000f9df906fc7c7a72929dfb29f6eb5"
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
