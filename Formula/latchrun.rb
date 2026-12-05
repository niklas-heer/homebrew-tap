class Latchrun < Formula
  desc "Local command sessions with scoped credentials"
  homepage "https://github.com/niklas-heer/latchrun"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.3.2/latchrun-v0.3.2-aarch64-apple-darwin.tar.gz"
      sha256 "7ae7f8d84330dc73eebed27ea72509298a1eaca262fdff2f49f33f7a178cf5c9"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.3.2/latchrun-v0.3.2-x86_64-apple-darwin.tar.gz"
      sha256 "10e12254917662c26e6494ab2a1cadd0fb7c96747485bd7e178c2fea48902da2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.3.2/latchrun-v0.3.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b5a5cbd3a6d4f92642314be978724673afa9abf17c252d87a8efb315dcc36f5e"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.3.2/latchrun-v0.3.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "851937e4d7f7abd2e720982021d3e18ff888cedcd98aaf972f8449ae046ff598"
    end
  end

  def install
    bin.install "latchrun"
    pkgshare.install "LICENSE", "THIRD_PARTY_LICENSES.txt"
    pkgshare.install "examples"
    doc.install "README.md", "CHANGELOG.md", "BUILD_BRIEF.md", "AGENTS.md", "docs"
    doc.install_symlink pkgshare/"LICENSE", pkgshare/"THIRD_PARTY_LICENSES.txt", pkgshare/"examples"
  end

  def caveats
    upgrade = <<~EOS
      After upgrading, run `latchrun service start`. It replaces an older running
      service, which ends that service's active sessions.
    EOS
    return upgrade unless OS.linux?

    upgrade + <<~EOS
      Linux release binaries require host glibc 2.39 or newer.
      Optional sandboxing also requires /usr/bin/bwrap and permitted user namespaces.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/latchrun --version")
    assert_path_exists doc/"docs/shells.md"
    assert_path_exists doc/"examples/fake.json"
    assert_path_exists doc/"LICENSE"
    runtime = testpath/"runtime"
    (testpath/"profile.json").write <<~JSON
      {
        "project": "#{testpath}",
        "purpose": "Homebrew fake credential smoke",
        "provider": "fake",
        "credentials": {"TEST_SECRET": "fake://homebrew"},
        "commands": [{"executable": "/usr/bin/printenv", "args": ["TEST_SECRET"]}],
        "ttl_seconds": 60,
        "timeout_seconds": 10
      }
    JSON
    system bin/"latchrun", "--runtime-dir", runtime, "service", "start"
    begin
      system bin/"latchrun", "--runtime-dir", runtime, "session", "start", "test",
             "--profile", testpath/"profile.json"
      output = shell_output("#{bin}/latchrun --runtime-dir #{runtime} run test " \
                            "--operation brew-test -- /usr/bin/printenv TEST_SECRET")
      assert_equal "[REDACTED]\n", output
    ensure
      system bin/"latchrun", "--runtime-dir", runtime, "service", "stop"
    end
  end
end
