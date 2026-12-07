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
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.4/repot-0.4.4-aarch64-apple-darwin.tar.gz"
      sha256 "0de27bd3805674b68bcc218bd25ebbf6edbfe437d97b9f9716ca24e2bebf2888"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.4/repot-0.4.4-x86_64-apple-darwin.tar.gz"
      sha256 "b6be87f5d4f5008dc6f542b610fc39cd4642562a539bd35fdea8950d7de528cc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.4/repot-0.4.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "1e67635910841e937ef254f3c066b2d5f9634b9ae68e95253280ac7a5b2bf7c1"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.4/repot-0.4.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "767e8f628243a78b55eb50e02f3e394f9cc6d71a3334eda345882f603d806cc9"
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
