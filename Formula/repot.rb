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
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.7/repot-0.4.7-aarch64-apple-darwin.tar.gz"
      sha256 "5a8d9686be82a57e1e6c2c3d05444de5de34a7b3c66644abcf2e8766cac87a45"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.7/repot-0.4.7-x86_64-apple-darwin.tar.gz"
      sha256 "e9b33f5d270456e04c48f39802d0112664eee946f2f5a915dfd9c4652e8c96a7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.7/repot-0.4.7-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "309796f969a7d9a9ed0b99bb5fdc795c2a2bc24e43020dd5cae5ea55b9dd56b4"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.7/repot-0.4.7-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2ef60eabc3c45de0413042decd711a976d645800f74edf25075ce09acf4c248c"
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
