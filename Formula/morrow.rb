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
      url "https://github.com/morrow-lang/morrow/releases/download/v0.7.0/morrow-0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "9831fed3cf1de417a847d3851cca9cbc698bd1cb62e8f718a8a2d16a17722e8c"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.7.0/morrow-0.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "8ed6ecaf95d59d9f31aff2075fcf6c2b4c1f947abcf335c4f2feccef0770dd1f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.7.0/morrow-0.7.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "30480dd9a4cdc223e8761828cf1e8639dda1c1b6ae118f38ce1f7092b4b3b290"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.7.0/morrow-0.7.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d4794deb1096286b9d79a0f9c7bb98081efed6ed34fc3b564bc2becfb1d8e95e"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/morrow-cli")
      system "cargo", "build", "--release", "--locked", "-p", "morrow-ffi"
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
