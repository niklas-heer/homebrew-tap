class Latchrun < Formula
  desc "Local command sessions with scoped credentials"
  homepage "https://github.com/niklas-heer/latchrun"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.1/latchrun-v0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "9c969efc7e9895d7f8f658a1256f5b02a50f127016c6a3ec3498249116300a34"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.1/latchrun-v0.4.1-x86_64-apple-darwin.tar.gz"
      sha256 "9f5e17a51233d5a21c472c2285e1edc2434a5b8c2318ac07e5850f5df3684da0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.1/latchrun-v0.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5dbe30750a3770c10b0b59b227cdd34bb8a7b62473f13567fa073ac63f498a05"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.1/latchrun-v0.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4916f55874a36ea533610269fec6bfcd13fb903e9b4316123dbfb077f4cc5c5f"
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
