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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.3.0/morrow-1.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "6e432b1a75b01e77a6b3e5384877fe2aa094291fcf5a97cd7f4ef3cebdc8bcb0"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.3.0/morrow-1.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "f368abdcdca74641692c2cc6e39eedc0b006fbcd024ba77bcd01372c366f9ad8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.3.0/morrow-1.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a4ecd2eceb9a810fdf4786c322bd5430f8bee3108b1c0c2fd8a7786431855815"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.3.0/morrow-1.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "61f8a1c1f2df5804a0eadf15f32c736d69e2de698eab1b5851989cf3efd127a5"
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
