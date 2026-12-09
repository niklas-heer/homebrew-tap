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
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.2/repot-0.4.2-aarch64-apple-darwin.tar.gz"
      sha256 "db88b626f302e7ad301fdfea1d92f9188d4f8fbbbe22d3b70bd428a332762c96"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.2/repot-0.4.2-x86_64-apple-darwin.tar.gz"
      sha256 "430580b4a67fcb4d24b01d1da1d0551a8119b9aa6c0fdb9db707999c5c63b175"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.2/repot-0.4.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e206a2e4bfe74137081e78324466720962c24e8685cecd11117630035921df1a"
    end

    on_intel do
      url "https://github.com/niklas-heer/repot/releases/download/v0.4.2/repot-0.4.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b68522dca078ba2f41cbcc4c8ce5f69012626d5651a59ed9d7fa80f895eff901"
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
