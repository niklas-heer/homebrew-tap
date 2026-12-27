class Latchrun < Formula
  desc "Local command sessions with scoped credentials"
  homepage "https://github.com/niklas-heer/latchrun"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.1/latchrun-v0.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "00037cff36406ff5caff2bbd1686881212fe053be66b98d0dc4fc5d8a88e83d1"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.1/latchrun-v0.5.1-x86_64-apple-darwin.tar.gz"
      sha256 "6635c947d587d3cf3693088bbce6227fc03618111085ec8ed9f1abbd9a061ca7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.1/latchrun-v0.5.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "255188fc9f0532509dd950f567963237f35c5c565f6fa7202083aca859a411ec"
    end

    on_intel do
      url "https://github.com/niklas-heer/latchrun/releases/download/v0.5.1/latchrun-v0.5.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d65ee498d0d0f2833727e3aba45de7cc33604374ddee0513605bc0391d0c83ce"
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
      Linux release binaries require host glibc 2.28 or newer.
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
