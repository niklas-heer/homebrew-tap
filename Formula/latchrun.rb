class Latchrun < Formula
  desc "Local command sessions with scoped credentials"
  homepage "https://github.com/niklas-heer/latchrun"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.0/latchrun-v0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "6d851705d5b0524d2e2d9e3815c4b1791db0e2ff80d812a993060b4aa0e48d73"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.0/latchrun-v0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "c0ce57e21f6b792b7d0f982dfa11facd60fdc5dea82b6b4488fa38124da94f65"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.0/latchrun-v0.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "59ca77afba917e028b4935308bf5b3fb99a2f6adc3e4a665a605a5e4c892c697"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.0/latchrun-v0.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "dc648821e939e2239e1bc00cfce8104adeebc404ed16a7a074a4bc1a0b55f55b"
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
      After upgrading, run `latchrun service start` (or `latchrun service restart`
      when ready to replace a daemon that still holds active sessions or cached
      secrets).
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
