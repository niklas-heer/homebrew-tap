class Morrow < Formula
  desc "Tiny, statically typed, deterministic, sandboxed embeddable language"
  homepage "https://morrow-lang.org"
  license "MIT"

  head do
    url "https://github.com/morrow-lang/morrow.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.8.0/morrow-0.8.0-aarch64-apple-darwin.tar.gz"
      sha256 "dbe538f195697671773cf6165913e15ef43ab41855c51e3820d9b9beee2d4e8e"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.8.0/morrow-0.8.0-x86_64-apple-darwin.tar.gz"
      sha256 "f58ad99fa7fbd0a199e1b6fd2e970f2b096a34d551c49db059d1a5e49ea4224a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.8.0/morrow-0.8.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "04b5a4bc9205f77a116886a2640942cbb6692f9ad1fae3fb083eb1ee617908e7"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.8.0/morrow-0.8.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "31ada237f02e6419a8bec43465e19a17de4ab1585312c9f02b2f39850a5deb0c"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/morrow-cli")
      system "cargo", "rustc", "--release", "--locked", "-p", "morrow-ffi", "--lib"
      include.install "c/include/morrow.h", "cpp/include/morrow.hpp"
      lib.install "target/release/libmorrow_ffi.a"
      lib.install "target/release/#{shared_library("libmorrow_ffi")}"
      (pkgshare/"std").install Dir["crates/morrow-std/std/*.mr"]
    else
      bin.install "bin/morrow"
      include.install Dir["include/*"]
      lib.install Dir["lib/*"]
      (pkgshare/"std").install Dir["std/*.mr"]
    end
  end

  def caveats
    return unless OS.linux?

    <<~EOS
      The Linux release binaries require host glibc 2.39 or newer.
    EOS
  end

  test do
    expected = build.head? ? "morrow " : "morrow #{version}"
    assert_match expected, shell_output("#{bin}/morrow --version")
    assert_equal "3", shell_output("#{bin}/morrow run -e '1 + 2'").strip
    assert_path_exists include/"morrow.h"
    assert_path_exists pkgshare/"std/math.mr"
  end
end
