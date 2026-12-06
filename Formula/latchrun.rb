class Latchrun < Formula
  desc "Local command sessions with scoped credentials"
  homepage "https://github.com/niklas-heer/latchrun"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.0/latchrun-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "3ce80a07abd12e158657553d73257f8061266382668422a1a9a8d988985b14ea"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.0/latchrun-v0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "d06f885742f96a907879de869da2ae0e91e45cfa4c176f46a3fa2ed522e453a5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.0/latchrun-v0.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2b40823b60c75404d2783b3b0886768404c2fd6bfb039c276d2e8b4085838831"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.0/latchrun-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "7c8083c1e14bb1539346c0758690f461927d79e805d6ece5f43cb5c8102f5eaa"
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
