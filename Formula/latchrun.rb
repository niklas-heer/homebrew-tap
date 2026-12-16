class Latchrun < Formula
  desc "Local command sessions with scoped credentials"
  homepage "https://github.com/niklas-heer/latchrun"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.3/latchrun-v0.4.3-aarch64-apple-darwin.tar.gz"
      sha256 "678d3573d084cc10a587254f2122ac79d00354d125629baa221e787066e15643"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.3/latchrun-v0.4.3-x86_64-apple-darwin.tar.gz"
      sha256 "9868db311ad8890320a66caf47ae6601bd820fe19224f6c313d457eca3df3d72"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.3/latchrun-v0.4.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ad2cb5f990ef083d6a699a665201103de3446d896d2ce27d82c380af66839e9f"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.4.3/latchrun-v0.4.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6e9e8f5643aa7937a29c9d827207262f0582255a4e2eab8e46f76b034998085b"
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
